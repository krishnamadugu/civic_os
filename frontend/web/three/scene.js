import * as THREE from 'three';
import { HDRLoader } from './vendor/HDRLoader.js';
import { OrbitControls } from './vendor/OrbitControls.js';
import { createHouse } from './house.js';
import { createPlot } from './plot.js';
import { createDetails } from './details.js';

export const views = {
  best: [12, 8, 17], front: [0, 5, 22], back: [0, 6, -20],
  left: [-20, 5, 1], right: [20, 5, 1], top: [0, 23, 0.01],
};

export async function mountScene(host, view = 'best', orbit = false) {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0xb1c0b5);
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(160,160), new THREE.MeshStandardMaterial({color:0x8b846c,roughness:1}));
  ground.rotation.x = -Math.PI/2; ground.position.y = -0.34; ground.receiveShadow = true; scene.add(ground);
  const plot = createPlot(THREE);
  const house = createHouse(THREE);
  house.position.z = -1.25;
  const details = createDetails(THREE);
  scene.add(plot, house, details);
  const camera = new THREE.PerspectiveCamera(42, 1, 0.1, 100);
  camera.position.set(...views[view]);
  camera.lookAt(0, 1, 1.6);
  const renderer = new THREE.WebGLRenderer({antialias: true, preserveDrawingBuffer: true});
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.15;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  host.appendChild(renderer.domElement);
  const controls = orbit ? new OrbitControls(camera, renderer.domElement) : null;
  if (controls) {
    controls.target.set(0, 1, 1.6);
    controls.enableDamping = true;
    controls.minDistance = 10;
    controls.maxDistance = 38;
    controls.update();
  }
  const resize = () => {
    const w = host.clientWidth, h = host.clientHeight;
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h, false);
    renderer.render(scene, camera);
  };
  const observer = new ResizeObserver(resize);
  observer.observe(host);
  const hdr = await new HDRLoader().loadAsync('./three/assets/rural_asphalt_road_1k.hdr');
  hdr.mapping = THREE.EquirectangularReflectionMapping;
  scene.environment = hdr;
  scene.background = hdr;
  scene.environmentRotation.y = 1.55;
  scene.backgroundRotation.y = 1.55;
  scene.backgroundIntensity = 0.7;
  scene.environmentIntensity = 0.95;
  // Find the brightest HDRI patch, then place the shadow source in that direction.
  const {data, width, height} = hdr.image;
  let peak = -Infinity, px = 0, py = 0;
  for (let y = 1; y < height * 0.49; y++) for (let x = 0; x < width; x++) {
    const i = (y * width + x) * 4;
    const value = data[i] * .2126 + data[i+1] * .7152 + data[i+2] * .0722;
    if (value > peak) { peak = value; px = x; py = y; }
  }
  const theta = py / height * Math.PI;
  const phi = px / width * Math.PI * 2;
  const sun = new THREE.DirectionalLight(0xfff2d8, 2.0);
  sun.position.set(-Math.sin(phi) * Math.sin(theta) * 20,
    Math.cos(theta) * 20, -Math.cos(phi) * Math.sin(theta) * 20);
  sun.position.applyAxisAngle(new THREE.Vector3(0,1,0), 1.55);
  sun.target.position.set(0, 0, 0);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  Object.assign(sun.shadow.camera, {left:-13,right:13,top:13,bottom:-13,near:1,far:50});
  sun.shadow.radius = 3;
  sun.shadow.bias = -0.0003;
  scene.add(sun, sun.target);
  host.dataset.sun = `${px},${py} of ${width}x${height}`;
  resize();
  if (!orbit) {
    const still = new Image();
    still.alt = `${view} view of the Riverstone plot`;
    still.style.cssText = 'width:100%;height:100%;object-fit:cover;display:block';
    still.src = renderer.domElement.toDataURL('image/png');
    observer.disconnect();
    renderer.dispose();
    renderer.forceContextLoss();
    host.replaceChildren(still);
  }
  if (orbit) renderer.setAnimationLoop(() => { controls.update(); renderer.render(scene,camera); });
  return {scene,camera,renderer,plot,house,details,sun};
}
