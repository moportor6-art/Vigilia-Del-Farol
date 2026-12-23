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
  k=>{ let ab:&str=q[4]; let act:u32=q.get(5).map_or(0,|x|x.parse().unwrap()); let mx:u32=q.get(6).map_or(1,|x|x.parse().unwrap());
   writeln!(o,"# {} {}",q[0],N*3+1).unwrap();
   for i in 0..=N*3{ let (st,t)=if i<N{(StageSection::Buildup,i as f32/N as f32)}else if i<2*N{(StageSection::Action,(i-N) as f32/N as f32)}else{(StageSection::Recover,(i-2*N) as f32/N as f32)};
    let s=if k=="multi"{MultiAction::update_skeleton(&base,MultiActionDependency{ability_id:Some(ab),stage_section:Some(st),ability_info:ai,current_action:act,max_actions:Some(mx),move_dir:Vec2::zero(),orientation:fr,look_dir:dir,velocity:v0,is_riding:false,last_ori:fr},t,&mut r,&at)}
     else{BasicAction::update_skeleton(&base,BasicActionDependency{ability_id:Some(ab),hands:hd,stage_section:Some(st),ability_info:ai,velocity:v0,last_ori:fr,orientation:fr,look_dir:dir,look_dir_override:None,is_riding:false},t,&mut r,&at)};
    linea(&mut o,&mats(&s)); } } } } }
