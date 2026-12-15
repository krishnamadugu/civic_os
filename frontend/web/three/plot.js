// Fictional 12 m × 9 m residential plot. The street is at positive Z.
export function createPlot(THREE) {
  const root = new THREE.Group();
  root.name = 'Riverstone plot and street';
  const mat = (color, roughness = 0.9, metalness = 0) =>
    new THREE.MeshStandardMaterial({ color, roughness, metalness });
  const soil = mat(0x8a755e);
  const grass = mat(0x71815a);
  const concrete = mat(0xb6afa0);
  const plaster = mat(0xd9cdb8);
  const darkStone = mat(0x69665d);
  const asphalt = mat(0x555a57);
  const iron = mat(0x333b38, 0.5, 0.35);
  const line = mat(0xc7bba5);

  function box(name, w, h, d, x, y, z, material) {
    const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), material);
    mesh.name = name;
    mesh.position.set(x, y, z);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    root.add(mesh);
    return mesh;
  }

  // A shallow excavated soil slab gives the parcel real thickness at every angle.
  box('compacted plot earth', 12, 0.3, 9, 0, -0.18, 0, soil);
  box('lawn', 11.65, 0.035, 8.65, 0, -0.008, 0, grass);
  box('front sandy verge', 12.8, 0.09, 1.05, 0, -0.17, 5.07, soil);
  box('asphalt roadway', 18, 0.18, 4.6, 0, -0.23, 7.85, asphalt);
  box('concrete street curb', 12.8, 0.22, 0.28, 0, -0.06, 5.65, concrete);
  box('driveway curb ramp', 3.1, 0.075, 0.48, 0, -0.1, 5.62, concrete);
  box('road edge paint', 13.5, 0.004, 0.055, 0, -0.132, 6.06, line);

  // Two connected paver courses run from the front gate to the front porch.
  box('driveway subbase', 3.2, 0.06, 4.4, 0, 0.025, 2.8, concrete);
  for (let row = 0; row < 11; row++) {
    for (let col = 0; col < 4; col++) {
      const shade = (row * 7 + col * 11) % 5;
      const stone = mat([0xb6ab98, 0xa99d8b, 0xc0b6a4, 0xb1a690, 0xaaa18f][shade]);
      box('weathered driveway paver', 0.77, 0.018, 0.39,
        -1.18 + col * 0.79, 0.065, 0.75 + row * 0.395, stone);
    }
  }

  // The frontage has a wide, genuinely open gate. No wall crosses the driveway.
  const wallHeight = 0.46;
  box('left boundary wall', 0.18, wallHeight, 9, -5.91, wallHeight / 2, 0, plaster);
  box('right boundary wall', 0.18, wallHeight, 9, 5.91, wallHeight / 2, 0, plaster);
  box('rear boundary wall', 12, wallHeight, 0.18, 0, wallHeight / 2, -4.41, plaster);
  box('left front wall', 4.35, wallHeight, 0.18, -3.825, wallHeight / 2, 4.41, plaster);
  box('right front wall', 4.35, wallHeight, 0.18, 3.825, wallHeight / 2, 4.41, plaster);
  box('left gate pier', 0.28, 0.95, 0.3, -1.62, 0.475, 4.41, darkStone);
  box('right gate pier', 0.28, 0.95, 0.3, 1.62, 0.475, 4.41, darkStone);
  for (const x of [-5.91, 5.91]) {
    box('boundary wall cap', 0.23, 0.055, 9, x, 0.49, 0, concrete);
  }
  box('rear wall cap', 12, 0.055, 0.23, 0, 0.49, -4.41, concrete);
  for (const x of [-3.825, 3.825]) {
    box('front wall cap', 4.35, 0.055, 0.23, x, 0.49, 4.41, concrete);
  }

  // Gate leaves are hinged at the piers and swung inward; the entrance stays clear.
  for (const side of [-1, 1]) {
    const leaf = new THREE.Group();
    leaf.position.set(side * 1.48, 0, 4.4);
    leaf.rotation.y = side * 0.75;
    root.add(leaf);
    const frame = (w, h, d, x, y, z) => {
      const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), iron);
      mesh.position.set(x, y, z);
      mesh.castShadow = true;
      leaf.add(mesh);
    };
    frame(0.04, 0.78, 0.04, 0, 0.39, 0);
    frame(0.04, 0.78, 0.04, -side * 1.38, 0.39, 0);
    for (const y of [0.11, 0.66]) frame(1.4, 0.04, 0.04, -side * 0.69, y, 0);
    for (let i = 1; i < 7; i++) frame(0.018, 0.53, 0.02, -side * i * 0.2, 0.39, 0);
  }

  // Low planting is grounded in narrow soil beds, away from the access route.
  for (const side of [-1, 1]) {
    box('side planting bed', 0.7, 0.03, 3.3, side * 5.25, 0.016, 2.1, soil);
    for (let i = 0; i < 7; i++) {
      const shrub = new THREE.Mesh(
        new THREE.IcosahedronGeometry(0.18 + (i % 3) * 0.025, 1),
        mat([0x526c46, 0x607a4f, 0x728453][i % 3]),
      );
      shrub.name = 'small roadside shrub';
      shrub.position.set(side * 5.25, 0.16, 0.7 + i * 0.45);
      shrub.scale.set(1.1, 0.8, 0.85);
      shrub.castShadow = true;
      root.add(shrub);
    }
  }
  return root;
}
