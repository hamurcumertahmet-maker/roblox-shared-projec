# Roblox Voxel Builder

Build voxel-style stones and animals for Roblox **from code**, no meshes needed.
Made for my Roblox game *Feed the Animals*.

- `VoxelBuilder.Stone(options)`: round voxel stones, with moss, gems or glowing cubes
- `VoxelBuilder.Animal(name, rarity, scale)`: blocky animals; higher rarity adds wings, a crown and a glow
- `VoxelBuilder.Label(model, title, sub, color)`: a small name tag that does not grow with distance

The same name always gives the same model, so you can build hundreds of animals from a list of names.
Only visible cubes are created, to keep the part count low.

## Install
1. Create a ModuleScript `VoxelBuilder` in **ReplicatedStorage** and paste `src/VoxelBuilder.lua`.
2. Create a Script in **ServerScriptService** and paste `src/Example.server.lua`.
3. Press Play.

## License
MIT
