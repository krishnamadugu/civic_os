// Roadside vegetation and a restrained survey marker for the fictional plot.
// All coordinates are in metres; the plot centre is the origin and ground is y=0.
export function createDetails(THREE) {
  const details = new THREE.Group();
  details.name = 'roadside-details';

  const bark = new THREE.MeshStandardMaterial({ color: 0x665343, roughness: 0.96 });
  const barkLight = new THREE.MeshStandardMaterial({ color: 0x8c735b, roughness: 0.98 });
  const foliage = [0x425a2e, 0x52693a, 0x344c2b, 0x607448].map(
    color => new THREE.MeshStandardMaterial({ color, roughness: 0.98, side: THREE.DoubleSide })
  );
  const earth = new THREE.MeshStandardMaterial({ color: 0x665c43, roughness: 1 });
  const stone = new THREE.MeshStandardMaterial({ color: 0xa69a80, roughness: 0.97 });

  function addMesh(parent, geometry, material, x, y, z, name) {
    const mesh = new THREE.Mesh(geometry, material);
    mesh.position.set(x, y, z);
    mesh.name = name;
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    parent.add(mesh);
    return mesh;
  }

  function branch(parent, start, end, radius) {
    const a = new THREE.Vector3(...start);
    const b = new THREE.Vector3(...end);
    const vector = b.clone().sub(a);
    const cylinder = addMesh(parent,
      new THREE.CylinderGeometry(radius * 0.63, radius, vector.length(), 7),
      bark, ...(a.clone().add(b).multiplyScalar(0.5).toArray()), 'branch');
    cylinder.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), vector.normalize());
  }

  // A young roadside neem. Its irregular leaf masses and visible branch joints
  // keep the silhouette grounded without consuming the house frontage.
  const tree = new THREE.Group();
  tree.name = 'young-neem';
  tree.position.set(-5.18, 0, -2.45);
  details.add(tree);
  addMesh(tree, new THREE.CylinderGeometry(0.115, 0.18, 2.44, 9), bark, 0, 1.22, 0, 'trunk');
  addMesh(tree, new THREE.CylinderGeometry(0.12, 0.18, 0.57, 8), barkLight, 0, 0.34, 0, 'trunk-highlight');
  const branchEnds = [
    [[0, 1.85, 0], [-0.63, 2.38, -0.08]],
    [[0, 1.92, 0], [0.62, 2.63, 0.23]],
    [[0, 2.2, 0], [-0.30, 3.04, 0.18]],
    [[0, 2.15, 0], [0.35, 3.14, -0.15]],
  ];
  branchEnds.forEach(([a, b], i) => branch(tree, a, b, i < 2 ? 0.065 : 0.05));
  const clumps = [
    [-0.76, 2.62, -0.08, 0.72, 0.43, 0.60, 0],
    [0.59, 2.78, 0.13, 0.78, 0.49, 0.64, 1],
    [-0.21, 3.16, 0.17, 0.75, 0.50, 0.70, 2],
    [0.20, 3.35, -0.22, 0.70, 0.46, 0.62, 0],
    [-0.48, 3.03, -0.50, 0.63, 0.43, 0.51, 3],
    [0.56, 3.15, -0.47, 0.54, 0.40, 0.55, 2],
  ];
  clumps.forEach(([x,y,z,sx,sy,sz,index], i) => {
    const leaf = addMesh(tree, new THREE.IcosahedronGeometry(1, 2), foliage[index], x,y,z, `leaf-mass-${i}`);
    leaf.scale.set(sx,sy,sz);
    leaf.rotation.set(i*0.17, i*0.37, i*0.11);
  });
  // Soil ring touches the trunk and lies on the plot grade.
  const ring = addMesh(tree, new THREE.CylinderGeometry(0.49, 0.53, 0.055, 24), earth,
    0, 0.025, 0, 'tree-well');
  ring.castShadow = false;
  addMesh(tree, new THREE.TorusGeometry(0.51, 0.045, 7, 32), stone,
    0, 0.052, 0, 'tree-well-edge').rotation.x = Math.PI / 2;

  // A pair of low, sun-hardened shrubs along the open side boundary.
  for (const [x,z,scale] of [[5.05,-2.0,1],[5.10,0.15,0.78]]) {
    const shrub = new THREE.Group();
    shrub.position.set(x,0,z);
    details.add(shrub);
    addMesh(shrub, new THREE.CylinderGeometry(0.065,0.11,0.62,7), bark, 0,0.31,0,'shrub-stem');
    [[0,0.75,0,0.52,0.43,0.50],[-0.24,0.60,0.13,0.32,0.31,0.36],
      [0.23,0.63,-0.08,0.35,0.29,0.33]].forEach(([px,py,pz,sx,sy,sz],i) => {
      const mesh = addMesh(shrub,new THREE.IcosahedronGeometry(1,2),foliage[(i+1)%4],
        px,py,pz,'shrub-foliage');
      mesh.scale.set(sx*scale,sy*scale,sz*scale);
    });
  }

  const markerMaterial = new THREE.MeshStandardMaterial({ color: 0xd4c7a5, roughness: 0.91 });
  const marker = addMesh(details, new THREE.BoxGeometry(0.16, 0.19, 0.16), markerMaterial,
    5.80, 0.095, 3.78, 'survey-corner-stone');
  marker.rotation.y = -0.08;
  return details;
}
