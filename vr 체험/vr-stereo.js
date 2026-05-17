const ROOMS = {
  living: {
    title: "Living Room",
    src: "assets/panorama.png",
  },
  room1: {
    title: "Room 1",
    src: "assets/room1.png",
  },
};

const canvas = document.querySelector("#stereoCanvas");
const loading = document.querySelector("#loading");
const roomLabel = document.querySelector("#roomLabel");
const livingButton = document.querySelector("#livingButton");
const room1Button = document.querySelector("#room1Button");
const gyroButton = document.querySelector("#gyroButton");

const renderer = new THREE.WebGLRenderer({
  canvas,
  antialias: true,
  alpha: false,
  powerPreference: "high-performance",
});
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
renderer.setScissorTest(true);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(92, 1, 0.01, 100);
const textureLoader = new THREE.TextureLoader();
const geometry = new THREE.SphereGeometry(50, 96, 48);
geometry.scale(-1, 1, 1);

let material = new THREE.MeshBasicMaterial({ color: 0xffffff });
const sphere = new THREE.Mesh(geometry, material);
scene.add(sphere);

let currentRoom = "living";
let yaw = 0;
let pitch = 0;
let isDragging = false;
let lastX = 0;
let lastY = 0;
let useGyro = false;
let gyroYaw = 0;
let gyroPitch = 0;

function resize() {
  const width = window.innerWidth;
  const height = window.innerHeight;
  renderer.setSize(width, height, false);
  camera.aspect = (width / 2) / height;
  camera.updateProjectionMatrix();
}

function loadRoom(roomKey) {
  const room = ROOMS[roomKey];
  if (!room) return;

  currentRoom = roomKey;
  roomLabel.textContent = room.title;
  livingButton.classList.toggle("active", roomKey === "living");
  room1Button.classList.toggle("active", roomKey === "room1");
  loading.classList.remove("hidden");

  textureLoader.load(
    room.src,
    (texture) => {
      texture.colorSpace = THREE.SRGBColorSpace;
      const nextMaterial = new THREE.MeshBasicMaterial({ map: texture });
      const previousMaterial = material;
      material = nextMaterial;
      sphere.material = material;
      if (previousMaterial.map) previousMaterial.map.dispose();
      previousMaterial.dispose();
      window.setTimeout(() => loading.classList.add("hidden"), 180);
    },
    undefined,
    () => {
      loading.classList.add("hidden");
    },
  );
}

function updateCamera() {
  const finalYaw = yaw + (useGyro ? gyroYaw : 0);
  const finalPitch = THREE.MathUtils.clamp(pitch + (useGyro ? gyroPitch : 0), -1.35, 1.35);

  camera.rotation.order = "YXZ";
  camera.rotation.y = finalYaw;
  camera.rotation.x = finalPitch;
}

function renderEye(x, y, width, height) {
  renderer.setViewport(x, y, width, height);
  renderer.setScissor(x, y, width, height);
  camera.aspect = width / height;
  camera.updateProjectionMatrix();
  renderer.render(scene, camera);
}

function animate() {
  updateCamera();
  const width = canvas.clientWidth;
  const height = canvas.clientHeight;
  const half = Math.floor(width / 2);

  renderEye(0, 0, half, height);
  renderEye(half, 0, width - half, height);
  requestAnimationFrame(animate);
}

function startDrag(event) {
  isDragging = true;
  lastX = event.clientX;
  lastY = event.clientY;
  document.body.classList.add("is-dragging");
  canvas.setPointerCapture(event.pointerId);
}

function drag(event) {
  if (!isDragging) return;

  const dx = event.clientX - lastX;
  const dy = event.clientY - lastY;
  lastX = event.clientX;
  lastY = event.clientY;

  yaw -= dx * 0.0042;
  pitch = THREE.MathUtils.clamp(pitch - dy * 0.0042, -1.35, 1.35);
}

function endDrag() {
  isDragging = false;
  document.body.classList.remove("is-dragging");
}

async function enableGyro() {
  if (!window.DeviceOrientationEvent) return;

  if (typeof DeviceOrientationEvent.requestPermission === "function") {
    const permission = await DeviceOrientationEvent.requestPermission();
    if (permission !== "granted") return;
  }

  useGyro = !useGyro;
  gyroButton.classList.toggle("active", useGyro);
}

window.addEventListener("deviceorientation", (event) => {
  if (!useGyro) return;

  const alpha = THREE.MathUtils.degToRad(event.alpha || 0);
  const beta = THREE.MathUtils.degToRad(event.beta || 0);
  gyroYaw = -alpha;
  gyroPitch = THREE.MathUtils.clamp(beta - Math.PI / 2, -0.85, 0.85);
});

canvas.addEventListener("pointerdown", startDrag);
canvas.addEventListener("pointermove", drag);
canvas.addEventListener("pointerup", endDrag);
canvas.addEventListener("pointercancel", endDrag);
livingButton.addEventListener("click", () => loadRoom("living"));
room1Button.addEventListener("click", () => loadRoom("room1"));
gyroButton.addEventListener("click", enableGyro);
window.addEventListener("resize", resize);

resize();
loadRoom(currentRoom);
animate();
