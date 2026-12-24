use vek::*; use veloren_world::{World, Land, site::Site, canvas::graba_sitio}; use rand::SeedableRng; use std::io::Write;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (world, index) = World::empty();
    let land = Land::empty();
    let semilla: u8 = a.get(3).and_then(|s| s.parse().ok()).unwrap_or(1);
    let mut rng = rand_chacha::ChaCha8Rng::from_seed([semilla; 32]);
    let o = Vec2::zero();
    let s = match a[1].as_str() {
        "vampiro" => Site::generate_vampire_castle(&land, &mut rng, o),
        "gnarling" => Site::generate_gnarling(&land, &mut rng, o),
        "haniwa" => Site::generate_haniwa(&land, &mut rng, o),
        "trol" => Site::generate_troll_cave(&land, &mut rng, o),
        "pirata" => Site::generate_pirate_hideout(&land, &mut rng, o),
        "selva" => Site::generate_jungle_ruin(&land, &mut rng, o),
        "culto" => Site::generate_cultist(&land, &mut rng, o),
        "mina" => Site::generate_mine(&land, &mut rng, o),
        "campo" => Site::generate_camp(&land, &mut rng, o),
        "piedras" => Site::generate_rock_circle(&land, &mut rng, o),
        "capilla" => Site::generate_chapel_site(&land, &mut rng, o),
        _ => panic!("?"),
    };
    let v = graba_sitio(&s, index.as_index_ref(), world.sim(), 160);
    let mut f = std::io::BufWriter::new(std::fs::File::create(&a[2]).unwrap());
    for q in &v { for n in q { f.write_all(&n.to_le_bytes()).unwrap(); } }
    println!("{} {} bloques", a[1], v.len());
}
