/// Vuelca un sitio suelto, sin mundo: (x, y, z, r, g, b, clase, sprite)
pub fn graba_sitio(site: &crate::site::Site, index: IndexRef, sim: &WorldSim, radio: i32) -> Vec<[i32; 8]> {
    use common::terrain::{Block, BlockKind, TerrainChunkMeta};
    use common::vol::{BaseVol, ReadVol};
    use rand::SeedableRng;
    let mut out = Vec::new();
    let o = site.origin;
    let c0 = (o - radio).map(|e| e.div_euclid(32));
    let c1 = (o + radio).map(|e| e.div_euclid(32));
    CanvasInfo::with_mock_canvas_info(index, sim, |base| {
        for cx in c0.x..=c1.x {
            for cy in c0.y..=c1.y {
                let mut chunk = TerrainChunk::new(-200, Block::new(BlockKind::Rock, Rgb::new(1, 2, 3)), Block::empty(), TerrainChunkMeta::void());
                let mut info = *base;
                info.chunk_pos = Vec2::new(cx, cy);
                info.wpos = Vec2::new(cx * 32, cy * 32);
                let mut canvas = Canvas { info, chunk: &mut chunk, entity_spawns: Vec::new(), rtsim_resource_blocks: Vec::new() };
                let mut rng = rand_chacha::ChaCha8Rng::from_seed([7; 32]);
                site.render(&mut canvas, &mut rng);
                let (z0, z1) = (chunk.get_min_z(), chunk.get_max_z());
                for z in z0..z1 { for y in 0..32 { for x in 0..32 {
                    if let Ok(b) = chunk.get(Vec3::new(x, y, z)) {
                        if b.kind() == BlockKind::Air && b.get_sprite().is_none() { continue; }
                        let c = b.get_color().unwrap_or(Rgb::new(255, 0, 255));
                        if c == Rgb::new(1, 2, 3) { continue; }
                        out.push([cx * 32 + x - o.x, cy * 32 + y - o.y, z, c.r as i32, c.g as i32, c.b as i32, b.kind() as i32, b.get_sprite().map_or(-1, |s| s as i32)]);
                    }
                }}}
            }
        }
    });
    out
}
