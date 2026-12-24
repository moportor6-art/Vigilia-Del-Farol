// Vuelca las poses de criaturas: cada línea de entrada = tipo especie clip habilidad n [paso]
use graba2::{*,vek::*}; use common::{comp,comp::item::*,comp::body::parts::HeadState,states::utils::*,util::Dir}; use std::io::Write;
type S3=Option<StageSection>;
fn sale<S:Skeleton>(o:&mut impl Write,s:&S,b:S::Body){ let mut buf=[FigureBoneData::default();MAX_BONE_COUNT]; s.compute_matrices(Mat4::identity(),&mut buf,b);
 for i in 0..S::BONE_COUNT{ for c in 0..4{ for r in 0..3{ write!(o,"{:.5} ",buf[i].0[c][r]).unwrap(); } } } writeln!(o).unwrap(); }
fn main(){ let mut o=std::io::BufWriter::new(std::io::stdout());
 for l in std::io::stdin().lines(){ let l=l.unwrap(); let q:Vec<&str>=l.split_whitespace().collect(); if q.len()<5{continue}
  let (tipo,esp,clip,ab)=(q[0],q[1],q[2],q[3]); let n:usize=q[4].parse().unwrap(); let paso:f32=q.get(5).map_or(0.1,|x|x.parse().unwrap()); let sp:f32=q.get(6).map_or(5.0,|x|x.parse().unwrap());
  writeln!(o,"# {} {}",l,n).unwrap();
  let f=Vec3::new(0.0f32,1.0,0.0); let v=Vec3::new(0.0,sp,0.0); let z=Vec3::zero(); let hs=[HeadState::Attached;3]; let mut r=1.0f32;
  let ab_full=format!("common.abilities.{}",ab); let a:Option<&str>=Some(&ab_full);
  let ai=Some(AbilityInfo{hand:Some(HandInfo::MainHand),tool:Some(ToolKind::Natural)}); let tk=Some(ToolKind::Natural); let no=(None,None);
  for i in 0..n{ let k=i as f32; let t=k*paso; let acc=t*sp;
   let (st,x)={ let m=(n-1).max(1) as f32/3.0; let u=k/m; if u<1.0{(StageSection::Buildup,u)}else if u<2.0{(StageSection::Action,u-1.0)}else{(StageSection::Recover,(u-2.0).min(0.999))} }; let ss:S3=Some(st);
   macro_rules! tipo{ ($m:ident,$sk:ident,$idle:expr,{$($c:literal=>$an:ident,$dep:expr,$ti:expr;)*})=>{{ use graba2::$m::*; let b=comp::$m::de(esp).expect(esp); let at=SkeletonAttr::from(&b); let d=$sk::default();
     let ba=IdleAnimation::update_skeleton(&d,$idle,if clip=="idle"{t}else{0.0},&mut r,&at);
     let s=match clip{ "idle"=>ba, $($c=>$an::update_skeleton(&ba,$dep,$ti,&mut r,&at),)* _=>panic!("{}",l)}; sale(&mut o,&s,b); }} }
   if tipo=="biped_small" { use graba2::biped_small::*; let b=comp::biped_small::de(esp).expect(esp); let at=SkeletonAttr::from(&b); let d=BipedSmallSkeleton::default();
     let tk=Some(match ab{"Axe"=>ToolKind::Axe,"Sword"=>ToolKind::Sword,"Dagger"=>ToolKind::Dagger,"Spear"=>ToolKind::Spear,"Bow"=>ToolKind::Bow,"Staff"=>ToolKind::Staff,"Hammer"=>ToolKind::Hammer,"Pick"=>ToolKind::Pick,"Blowgun"=>ToolKind::Blowgun,_=>ToolKind::Natural});
     let co=clip=="run"; let vv=if co{v}else{z}; let ac=if co{acc}else{0.0}; let tt=if co||clip=="idle"{t}else{0.0};
     let ba=if co{RunAnimation::update_skeleton(&d,(vv,f,f,t,vv,ac),tt,&mut r,&at)}else{IdleAnimation::update_skeleton(&d,(z,f,f,t,z),tt,&mut r,&at)};
     let ba=WieldAnimation::update_skeleton(&ba,((tk,None),None,vv,f,f,t,vv,ac),tt,&mut r,&at);
     let s=match clip{ "idle"|"run"=>ba, "ataque"=>AlphaAnimation::update_skeleton(&ba,(None,tk,z,f,f,0.7,z,0.0,ss,0.0),x,&mut r,&at),
      "salto"=>LeapAnimation::update_skeleton(&ba,(tk,None,z,0.7,ss),x,&mut r,&at), "tiro"=>ShootAnimation::update_skeleton(&ba,(tk,z,f,f,0.7,z,0.0,ss,0.0,None),x,&mut r,&at),
      "onda"=>DashAnimation::update_skeleton(&ba,(Some("common.abilities.vampire.bloodmoon_heiress.dash"),z,f,f,0.7,z,0.0,ss,0.0),x,&mut r,&at),
      "aturde"=>StunnedAnimation::update_skeleton(&ba,(tk,z,f,f,0.0,z,0.0,true,Some(StageSection::Recover),0.0),0.35,&mut r,&at), _=>panic!("{}",l)}; sale(&mut o,&s,b); continue }
   match tipo{
    "quadruped_medium"=>tipo!(quadruped_medium,QuadrupedMediumSkeleton,t,{"run"=>RunAnimation,(sp,f,f,t,v,acc),t; "ataque"=>ComboAnimation,(a,st,0,0.0,0.7,0.0),x; "salto"=>LeapMeleeAnimation,(0.0,0.7,ss,0.0),x; "casco"=>HoofAnimation,(0.0,0.7,ss,0.0),x; "aturde"=>StunnedAnimation,(0.0,t,Some(StageSection::Recover),t),(t*0.0+0.35);}),
    "quadruped_small"=>tipo!(quadruped_small,QuadrupedSmallSkeleton,t,{"run"=>RunAnimation,(sp,f,f,t,v,acc),t; "ataque"=>AlphaAnimation,(0.7,st,0.0),x; "aturde"=>StunnedAnimation,(0.0,t,Some(StageSection::Recover),t),0.35;}),
    "quadruped_low"=>tipo!(quadruped_low,QuadrupedLowSkeleton,(t,hs),{"run"=>RunAnimation,(sp,f,f,t,v,acc,hs),t; "ataque"=>ComboAnimation,(a,st,0,0.7,0.0),x; "soplo"=>BreatheAnimation,(0.0,0.7,ss,0.0),x; "cola"=>TailwhipAnimation,(a,0.0,0.7,ss,0.0),x; "onda"=>ShockwaveAnimation,(0.0,0.7,ss,0.0),x; "aturde"=>StunnedAnimation,(0.0,t,Some(StageSection::Recover),t),0.35;}),
    "biped_large"=>tipo!(biped_large,BipedLargeSkeleton,(tk,None,t),{"run"=>RunAnimation,(tk,None,v,f,f,t,v,acc),t; "ataque"=>AlphaAnimation,(tk,no,z,0.7,ss,0.0,0.0,a),x; "onda"=>ShockwaveAnimation,(tk,no,0.7,0.0,ss,a),x; "tiro"=>ShootAnimation,(tk,no,z,f,f,0.7,ss,0.0,a),x; "aturde"=>StunnedAnimation,(no,z,0.0,Some(StageSection::Recover)),(0.3+0.2*(t*3.1416).sin());}),
    "golem"=>tipo!(golem,GolemSkeleton,t,{"run"=>RunAnimation,(v,f,f,t,acc),t; "ataque"=>AlphaAnimation,(ss,0.7,0.0,a),x; "onda"=>ShockwaveAnimation,(ss,0.0,0.7),x; "soplo"=>BeamAnimation,(ss,0.7,0.0,Dir::default(),a),x;}),
    "bird_medium"=>tipo!(bird_medium,BirdMediumSkeleton,t,{"run"=>RunAnimation,(v,f,f,v,acc),t; "fly"=>FlyAnimation,(v,f,f),t; "ataque"=>AlphaAnimation,(ss,0.7,0.0,f,f,ab=="suelo"),x; "aturde"=>StunnedAnimation,(t,Some(StageSection::Recover),t),0.35;}),
    "bird_large"=>tipo!(bird_large,BirdLargeSkeleton,t,{"run"=>RunAnimation,(v,f,f,v,acc),t; "fly"=>FlyAnimation,(v,f,f),t; "ataque"=>AlphaAnimation,(ss,0.7,0.0,f,f,ab=="suelo"),x; "soplo"=>BreatheAnimation,(z,0.7,f,f,ss,0.0,Dir::default(),ab=="suelo",a),x; "aturde"=>StunnedAnimation,(t,Some(StageSection::Recover),t),0.35;}),
    "theropod"=>tipo!(theropod,TheropodSkeleton,t,{"run"=>RunAnimation,(v,f,f,t,v,acc),t; "ataque"=>ComboAnimation,(a,st,0,0.7,0.0),x; "embiste"=>DashAnimation,(0.0,0.7,ss,0.0),x;}),
    "arthropod"=>tipo!(arthropod,ArthropodSkeleton,t,{"run"=>RunAnimation,(v,f,f,t,v,acc),t; "ataque"=>MultiAction,MultiActionDependency{ability_id:a,stage_section:ss,current_action:0,max_actions:Some(1),global_time:0.7,timer:0.0},x; "salto"=>BasicAction,BasicActionDependency{ability_id:a,stage_section:ss,global_time:0.7,timer:0.0},x; "aturde"=>StunnedAnimation,(0.0,t,Some(StageSection::Recover),t),0.35;}),
    "crustacean"=>tipo!(crustacean,CrustaceanSkeleton,t,{"run"=>RunAnimation,(v,f,f,t,v,acc),t; "ataque"=>ComboAnimation,(a,ss,ai,0,0.7,z,0.0),x; "salto"=>LeapMeleeAnimation,(a,0.0,0.7,ss,0.0),x; "aturde"=>StunnedAnimation,(0.0,t,Some(StageSection::Recover),t),0.35;}),
    "dragon"=>tipo!(dragon,DragonSkeleton,t,{"run"=>RunAnimation,(sp,f,f,t,v),t; "fly"=>FlyAnimation,(sp,t),t;}),
    _=>panic!() } } } }
