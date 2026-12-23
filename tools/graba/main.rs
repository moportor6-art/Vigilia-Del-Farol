use graba::{*,vek::*,character::*};
use common::{comp::item::{Hands,ToolKind,AbilitySpec},comp::humanoid,states::utils::*,util::Dir};
use std::io::Write;
const N:usize=10; // cuadros por fase
fn cuerpo()->humanoid::Body{humanoid::Body{species:humanoid::Species::Human,body_type:humanoid::BodyType::Female}}
fn mats(s:&CharacterSkeleton)->[Mat4<f32>;9]{
 let k=25.0/humanoid::Body::BASE_HEIGHT; let mut buf=[FigureBoneData::default();MAX_BONE_COUNT];
 let c=s.compute_matrices(Mat4::scaling_3d(k),&mut buf,cuerpo());
 [c.chest,c.head,c.shorts,c.hand_l,c.hand_r,c.foot_l,c.foot_r,c.main,c.second]}
fn linea(o:&mut impl Write,ms:&[Mat4<f32>;9]){ for m in ms{ let a=m.into_col_array(); for i in [0,1,2,4,5,6,8,9,10,12,13,14]{ write!(o,"{:.4} ",a[i]).unwrap(); } } writeln!(o).unwrap(); }
fn main(){
 let mut o=std::io::BufWriter::new(std::io::stdout());
 let v0=Vec3::zero(); let fr=Vec3::new(0.0,1.0,0.0); let dir=Dir::default(); let b=cuerpo(); let at=SkeletonAttr::from(&b);
 for l in std::io::stdin().lines(){ let l=l.unwrap(); let q:Vec<&str>=l.split_whitespace().collect(); if q.len()<5{continue}
  // nombre herramienta manos(1|2) tipo(wield|basic|multi) habilidad acciones
  let tk=match q[1]{"sword"=>ToolKind::Sword,"axe"=>ToolKind::Axe,"hammer"=>ToolKind::Hammer,"bow"=>ToolKind::Bow,"staff"=>ToolKind::Staff,"sceptre"=>ToolKind::Sceptre,"shield"=>ToolKind::Shield,"dagger"=>ToolKind::Dagger,"spear"=>ToolKind::Spear,_=>ToolKind::Empty};
  let (hd,hi)=if q[2]=="2"{((Some(Hands::Two),None),HandInfo::TwoHanded)}else{((Some(Hands::One),None),HandInfo::MainHand)};
  let mut r=1.0; let mut def=CharacterSkeleton::new(false,0.0,1.0); 
  let base=StandAnimation::update_skeleton(&def,(Some(tk),None,hd,fr,fr,dir,0.0,v0),0.0,&mut r,&at);
  let w=WieldAnimation::update_skeleton(&base,((Some(tk),None),None,hd,fr,fr,dir,v0,false,0.0),0.0,&mut r,&at);
  let ai=Some(AbilityInfo{hand:Some(hi),tool:Some(tk)});
  match q[3]{
  "wield"=>{writeln!(o,"# {} 1",q[0]).unwrap(); linea(&mut o,&mats(&w));}
  "stand"=>{writeln!(o,"# {} 1",q[0]).unwrap(); linea(&mut o,&mats(&base));}
  "gesto"=>{ let g=q[4]; let ez=Vec3::zero(); let vx:f32=q.get(5).map_or(0.0,|x|x.parse().unwrap()); let v=Vec3::new(0.0,vx,0.0); let no=(None,None);
   let desn=CharacterSkeleton::new(false,0.0,1.0); let bs=StandAnimation::update_skeleton(&desn,(None,None,no,fr,fr,dir,0.0,v0),0.0,&mut r,&at);
   let fases=["aturdido","tropieza","recoge","bebe","lanza"].contains(&g); let nf=if fases{31}else{800};
   writeln!(o,"# {} {}",q[0],nf).unwrap();
   for i in 0..nf{ let t=i as f32*0.02;
    let (st,x)=if i<N{(StageSection::Buildup,i as f32/N as f32)}else if i<2*N{(StageSection::Action,(i-N) as f32/N as f32)}else{(StageSection::Recover,(i-2*N) as f32/N as f32)};
    let (s2,x2)=if i<16{(StageSection::Buildup,i as f32/15.0)}else{(StageSection::Recover,(i-15) as f32/15.0)};
    let s=match g{
     "corre"=>{let per=std::f32::consts::TAU*at.scaler.powf(0.75)/(1.6*0.6); RunAnimation::update_skeleton(&bs,(None,None,no,v,fr,fr,fr,0.0,v,per*i as f32/100.0,None),0.0,&mut r,&at)}
     "baila"=>DanceAnimation::update_skeleton(&bs,(None,None,0.0),t,&mut r,&at),
     "sienta"=>SitAnimation::update_skeleton(&bs,(None,None,fr,dir,0.0),t,&mut r,&at),
     "duerme"=>SleepAnimation::update_skeleton(&bs,(None,None,0.0),t,&mut r,&at),
     "habla"=>TalkAnimation::update_skeleton(&bs,(None,None,0.0,0.0,dir),t,&mut r,&at),
     "acaricia"=>PetAnimation::update_skeleton(&bs,(ez,Vec3::new(0.0,1.0,0.0),0.0),t,&mut r,&at),
     "monta"=>MountAnimation::update_skeleton(&bs,(None,None,no,0.0,v,v,fr,fr,fr),t,&mut r,&at),
     "trepa"=>ClimbAnimation::update_skeleton(&bs,(None,None,Vec3::new(0.0,0.0,vx),fr,0.0),t,&mut r,&at),
     "nada"=>SwimAnimation::update_skeleton(&bs,(None,None,no,v,fr,fr,0.0,v),t,&mut r,&at),
     "agacha"=>SneakAnimation::update_skeleton(&bs,(None,v,fr,fr,fr,0.0),t,&mut r,&at),
     "planea"=>GlidingAnimation::update_skeleton(&bs,(v,Quaternion::identity(),Quaternion::identity(),0.0,t*vx),t,&mut r,&at),
     "cae"=>JumpAnimation::update_skeleton(&bs,(None,None,no,Vec3::new(0.0,2.0,vx),fr,fr,dir,0.0),t,&mut r,&at),
     "aturdido"=>StunnedAnimation::update_skeleton(&bs,(None,None,no,0.0,0.7,Some(s2),0.0,false),x2,&mut r,&at),
     "tropieza"=>StaggeredAnimation::update_skeleton(&bs,(None,None,no,0.0,0.7,Some(s2),0.0,false),x2,&mut r,&at),
     "recoge"=>CollectAnimation::update_skeleton(&bs,(ez,0.0,Some(st),Vec3::new(0.0,1.0,0.0),false),if i>=N&&i<2*N{x*1.2}else{x},&mut r,&at),
     "bebe"=>ConsumeAnimation::update_skeleton(&bs,(0.0,Some(st),Some(common::states::use_item::ItemUseKind::Consumable(common::comp::item::ConsumableKind::Drink))),x,&mut r,&at),
     "lanza"=>ThrowAnimation::update_skeleton(&bs,(Some(st),ToolKind::Throwable,HandInfo::MainHand),x,&mut r,&at),
     _=>{let ai2=Some(AbilityInfo{hand:Some(HandInfo::TwoHanded),tool:Some(ToolKind::Instrument)}); let id=format!("common.abilities.music.{}",g); MusicAnimation::update_skeleton(&bs,(no,(ai2,t),v0,Some(&id)),t,&mut r,&at)} };
    linea(&mut o,&mats(&s)); } }
  k=>{ let ab:&str=q[4]; let act:u32=q.get(5).map_or(0,|x|x.parse().unwrap()); let mx:u32=q.get(6).map_or(1,|x|x.parse().unwrap());
   writeln!(o,"# {} {}",q[0],N*3+1).unwrap();
   for i in 0..=N*3{ let (st,t)=if i<N{(StageSection::Buildup,i as f32/N as f32)}else if i<2*N{(StageSection::Action,(i-N) as f32/N as f32)}else{(StageSection::Recover,(i-2*N) as f32/N as f32)};
    let s=if k=="multi"{MultiAction::update_skeleton(&base,MultiActionDependency{ability_id:Some(ab),stage_section:Some(st),ability_info:ai,current_action:act,max_actions:Some(mx),move_dir:Vec2::zero(),orientation:fr,look_dir:dir,velocity:v0,is_riding:false,last_ori:fr},t,&mut r,&at)}
     else{BasicAction::update_skeleton(&base,BasicActionDependency{ability_id:Some(ab),hands:hd,stage_section:Some(st),ability_info:ai,velocity:v0,last_ori:fr,orientation:fr,look_dir:dir,look_dir_override:None,is_riding:false},t,&mut r,&at)};
    linea(&mut o,&mats(&s)); } } } } }
