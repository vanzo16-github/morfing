import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls';
import vertex from './shader/vertex.glsl';
import fragment from './shader/fragment.glsl';
import { GLTFLoader } from 'three/examples/jsm/Addons.js';
import { GUI } from 'lil-gui';

// Initialize the GUI panel

const init = () => {
    const sizes = {
        width: window.innerWidth,
        height: window.innerHeight,
    };

    const scene = new THREE.Scene();
    const canvas = document.querySelector('.canvas');
    const camera = new THREE.PerspectiveCamera(75, sizes.width / sizes.height, 0.1, 1000);
    camera.position.set(0, 0, 70); // правильная позиция камеры

    const controls = new OrbitControls(camera, canvas);
    controls.target.set(0, 0, 0);  // точка фокусировки
    controls.enableDamping = true;
    controls.dampingFactor = 0.1;

    const renderer = new THREE.WebGLRenderer({ canvas });
    renderer.setSize(sizes.width, sizes.height);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));

    // Освещение (необязательно, но полезно)
    const directionalLight = new THREE.DirectionalLight(0xffffff, 1);
    directionalLight.position.set(1, 1, 1);
    scene.add(directionalLight);

    const ambientLight = new THREE.AmbientLight(0x404040);
    scene.add(ambientLight);

    const gui = new GUI();

   
    let particles = null;

    const loader = new GLTFLoader();
    loader.load('./hat.glb', (gltf) => {
        particles = {};

        const positions = gltf.scene.children.map(child => child.geometry.attributes.position)

        particles.maxCount = 0;
        for (const position of positions) {
            if (position.count > particles.maxCount)
                particles.maxCount = position.count;
        }

        // Создаем массив для хранения новых позиций
        particles.positions = [];
        for (const position of positions) {
            const originalArray = position.array;
            const newArray = new Float32Array(particles.maxCount * 3);

            for (let i = 0; i < particles.maxCount; i++) {
                const i3 = i * 3;

                if (i3 < originalArray.length) {
                    newArray[i3 + 0] = originalArray[i3 + 0]; // x
                    newArray[i3 + 1] = originalArray[i3 + 1]; // y
                    newArray[i3 + 2] = originalArray[i3 + 2]; // z
                }
                else {
                    const randomIndex = Math.floor(position.count * Math.random());
                    newArray[i3 + 0] = originalArray[randomIndex + 0]
                    newArray[i3 + 1] = originalArray[randomIndex + 1]
                    newArray[i3 + 2] = originalArray[randomIndex + 2]
                }
            }
            particles.positions.push(new THREE.Float32BufferAttribute(newArray, 3));
        }
        console.log(particles.positions)
        particles.geometry = new THREE.BufferGeometry();
        particles.geometry.setAttribute('position', particles.positions[1]);
        particles.geometry.setIndex(null);
        particles.geometry.setAttribute('aPositionTarget', particles.positions[0]);

        // Material
        particles.material = new THREE.ShaderMaterial({
            vertexShader: vertex,
            fragmentShader: fragment,
            uniforms: {
                // uSize: new THREE.Uniform(0.4),
                uResolution: new THREE.Uniform(new THREE.Vector2(sizes.width * sizes.pixelRatio, sizes.height * sizes.pixelRatio)),
                uProgress: new THREE.Uniform(0)

            },
            blending: THREE.AdditiveBlending,
            depthWrite: false,
            // transparent: true // Включаем прозрачность
        });

        // Объект
        const object = new THREE.Points(particles.geometry, particles.material );
        scene.add(object);

        gui
        .add(particles.material.uniforms.uProgress, 'value')
        .min(0)
        .max(1)
        .step(0.001)
        .name('Progress')
    })
    // Основной анимационный цикл
    function animate() {


        // Перерисовываем сцену
        renderer.render(scene, camera);

        // Повторяем процесс на следующем кадре
        requestAnimationFrame(animate);
    }
    animate();

    // Обработчик ресайза
    window.addEventListener('resize', () => {
        sizes.width = window.innerWidth;
        sizes.height = window.innerHeight;
        camera.aspect = sizes.width / sizes.height;
        camera.updateProjectionMatrix();
        renderer.setSize(sizes.width, sizes.height);
        renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
        material.uniforms.uResolution.value.set(sizes.width, sizes.height);
    });

    // Полноэкранный режим
    window.addEventListener('dblclick', () => {
        if (!document.fullscreenElement) {
            canvas.requestFullscreen();
        } else {
            document.exitFullscreen();
        }
    });
};

init();