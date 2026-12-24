Saca edificios del generador de mundos de Veloren (GPL 3.0) sin mundo alrededor.
1. Árbol de Veloren con common, network, world y assets/common. En Cargo.toml dejar solo esos miembros; quitar .cargo/config.toml.
2. Pegar canvas_extra.rs al final de world/src/canvas.rs y graba.rs en world/examples/.
3. cargo build -p veloren-world --example graba --no-default-features
4. VELOREN_ASSETS=.../assets graba vampiro|haniwa|capilla|culto|selva SALIDA.bin SEMILLA  -> (x y z r g b clase sprite) en int32
Funcionan: vampiro, haniwa, capilla, culto y selva. Salen vacíos sin terreno: gnarling, trol, pirata, mina, campo, piedras.
