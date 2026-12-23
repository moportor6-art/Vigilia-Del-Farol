// Sustitutos mínimos de veloren-common para poder ejecutar las animaciones fuera del juego
pub mod util { use vek::Vec3;
 #[derive(Clone,Copy,Debug)] pub struct Dir(pub Vec3<f32>);
 impl std::ops::Deref for Dir { type Target=Vec3<f32>; fn deref(&self)->&Vec3<f32>{&self.0} }
 impl Default for Dir { fn default()->Self{Dir(Vec3::new(0.0,1.0,0.0))} }
 impl Dir { pub fn rotation_between(self,o:Self)->vek::Quaternion<f32>{vek::Quaternion::rotation_from_to_3d(self.0,o.0)} pub fn to_vec(self)->Vec3<f32>{self.0} pub fn from_unnormalized(v:Vec3<f32>)->Option<Self>{ if v.magnitude_squared()>1e-6 {Some(Dir(v.normalized()))} else {None} } pub fn to_horizontal(self)->Option<Self>{ Self::from_unnormalized(Vec3::new(self.0.x,self.0.y,0.0)) } }
 impl From<Dir> for Vec3<f32> { fn from(d:Dir)->Self{d.0} } }
pub mod states { pub mod use_item { #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum ItemUseKind{Consumable(crate::comp::item::ConsumableKind)} }
pub mod utils {
 #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum StageSection{Buildup,Recover,Charge,Movement,Action}
 #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum HandInfo{TwoHanded,MainHand,OffHand}
 #[derive(Clone,Copy,Debug)] pub struct AbilityInfo{pub hand:Option<HandInfo>,pub tool:Option<crate::comp::item::ToolKind>} } }
pub mod comp {
 pub mod tool { pub use super::item::{ToolKind,Hands,AbilitySpec}; }
 pub mod item {
  #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum Hands{One,Two}
  #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum ConsumableKind{Drink,Food,ComplexFood,Charm,Recipe}
  #[derive(Clone,Debug,PartialEq,Eq)] pub enum AbilitySpec{Tool(ToolKind),Custom(String)}
  #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum ToolKind{Sword,Axe,Hammer,Bow,Staff,Sceptre,Dagger,Shield,Spear,Blowgun,Debug,Farming,Pick,Shovel,Instrument,Throwable,Natural,Empty}
 }
 #[derive(Clone,Copy,Debug)] pub enum Body{Humanoid(humanoid::Body),Otro}
 pub mod humanoid {
  #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum Species{Danari,Dwarf,Elf,Human,Orc,Draugr}
  #[derive(Clone,Copy,Debug,PartialEq,Eq)] pub enum BodyType{Female,Male}
  #[derive(Clone,Copy,Debug)] pub struct Body{pub species:Species,pub body_type:BodyType}
  impl Body{ pub const BASE_HEIGHT:f32=20.0/9.0; pub fn scaler(&self)->f32{1.0} pub fn height_scale(&self)->f32{1.0} } } }
