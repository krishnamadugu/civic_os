// A compact, buildable single-storey home. Front faces +Z; slab rests at y=0.
export function createHouse(THREE) {
  const house = new THREE.Group();
  house.name = 'Riverstone residential house';

  const mat = (color, roughness = 0.85, metalness = 0) =>
    new THREE.MeshStandardMaterial({ color, roughness, metalness });
  const plaster = mat(0xd8cbb6, 0.94);
  const cream = mat(0xeee6d8, 0.93);
  const concrete = mat(0xaaa69b, 0.91);
  const warmStone = mat(0x9b856e, 0.88);
  const charcoal = mat(0x343a39, 0.7, 0.18);
  const wood = mat(0x694632, 0.72);
  const glass = new THREE.MeshPhysicalMaterial({
    color: 0x394e50, metalness: 0.02, roughness: 0.22,
    transmission: 0.26, thickness: 0.018, ior: 1.48,
    transparent: true, opacity: 0.92, side: THREE.DoubleSide,
  });
  const curtain = mat(0xb7b3a7, 1);

  function box(name, w, h, d, x, y, z, material) {
    const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), material);
    mesh.name = name;
    mesh.position.set(x, y, z);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    house.add(mesh);
    return mesh;
  }

  // The floor and walls are continuous solid construction; the openings sit in
  // recessed, dark reveals rather than being painted onto the facade.
  box('raised concrete foundation', 7.3, 0.24, 5.35, 0, 0.12, 0, concrete);
  box('main plaster structure', 7, 3.02, 5.1, 0, 1.75, 0, plaster);
  box('flat reinforced roof slab', 7.35, 0.25, 5.45, 0, 3.39, 0, concrete);
  box('roof waterproofing', 7.22, 0.045, 5.31, 0, 3.535, 0, charcoal);

  // Roof parapet makes a plausible flat roof and masks the waterproofing edge.
  box('front parapet', 7.35, 0.42, 0.16, 0, 3.77, 2.645, cream);
  box('back parapet', 7.35, 0.42, 0.16, 0, 3.77, -2.645, cream);
  box('left parapet', 0.16, 0.42, 5.45, -3.595, 3.77, 0, cream);
  box('right parapet', 0.16, 0.42, 5.45, 3.595, 3.77, 0, cream);

  // Front composition: a deep shaded entry and two proportioned openings.
  box('entry recess', 1.25, 2.38, 0.075, 0.88, 1.46, 2.574, charcoal);
  box('solid timber entry door', 1.08, 2.21, 0.08, 0.88, 1.39, 2.633, wood);
  box('door stile', 0.055, 2.12, 0.018, 1.29, 1.4, 2.683, warmStone);
  box('door pull', 0.028, 0.4, 0.055, 1.20, 1.46, 2.735, charcoal);
  box('entry canopy', 2.05, 0.18, 1.18, 1.03, 2.84, 2.91, concrete);
  box('canopy fascia', 2.05, 0.19, 0.07, 1.03, 2.82, 3.485, cream);

  function frontWindow(name, x, width, sill, height) {
    box(`${name} shadow reveal`, width + 0.16, height + 0.16, 0.085,
      x, sill + height / 2, 2.58, charcoal);
    box(`${name} curtain`, width - 0.11, height - 0.1, 0.015,
      x, sill + height / 2, 2.618, curtain);
    box(`${name} glazing`, width, height, 0.025,
      x, sill + height / 2, 2.665, glass);
    box(`${name} central mullion`, 0.045, height, 0.055,
      x, sill + height / 2, 2.697, charcoal);
    box(`${name} top frame`, width + 0.07, 0.055, 0.06,
      x, sill + height, 2.703, charcoal);
    box(`${name} sill`, width + 0.24, 0.065, 0.3,
      x, sill - 0.035, 2.71, concrete);
  }
  frontWindow('living room window', -1.61, 2.45, 1.0, 1.38);
  frontWindow('bedroom window', 2.72, 0.82, 1.23, 1.12);

  // Stone plane has real depth and a terminus. It reads as a material change
  // without a false or unsupported structural projection.
  box('stone accent plane', 0.45, 2.72, 0.08, -3.1, 1.75, 2.61, warmStone);
  for (let y = 0.51; y < 3.02; y += 0.34) {
    box('stone joint', 0.45, 0.012, 0.006, -3.1, y, 2.655, charcoal);
  }

  // Side openings are smaller for shade and privacy.
  for (const side of [-1, 1]) {
    const sx = side * 3.535;
    box('side window reveal', 0.065, 0.95, 1.15, sx, 2.04, -0.82, charcoal);
    box('side window glazing', 0.025, 0.86, 1.05, sx + side * 0.045, 2.04, -0.82, glass);
    box('side window sill', 0.18, 0.06, 1.28, sx, 1.54, -0.82, concrete);
  }

  // A narrow ventilator and rainwater downpipe give the rear a real service face.
  box('rear ventilator reveal', 0.96, 0.55, 0.075, 2.12, 2.52, -2.59, charcoal);
  box('rear ventilator glazing', 0.87, 0.46, 0.025, 2.12, 2.52, -2.64, glass);
  const pipe = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.035, 3.17, 12), charcoal);
  pipe.name = 'continuous rainwater downpipe';
  pipe.position.set(-3.37, 1.77, -2.58);
  pipe.castShadow = true;
  house.add(pipe);

  for (let i = 0; i < 3; i++) {
    box(`entry step ${i + 1}`, 1.66 + i * 0.15, 0.08, 0.42,
      0.88, 0.12 - i * 0.04, 2.87 + i * 0.37, concrete);
  }

  return house;
}
