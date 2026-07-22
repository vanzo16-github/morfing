// Simplex 3D Noise
// by Ian McEwan, Stefan Gustavson (2011)
//
vec4 permute(vec4 x){ return mod(((x*34.0)+1.0)*x, 289.0); }
vec4 taylorInvSqrt(vec4 r){ return 1.79284291400159 - 0.85373472095314 * r; }

float snoise(vec3 v){
  // Константы для перекосивания пространства
  const vec2 C = vec2(1.0/6.0, 1.0/3.0);
  const vec4 D = vec4(0.0, 0.5, 1.0, 2.0);

  // --- ЭТАП 1: ПЕРЕКОСИВАНИЕ ПРОСТРАНСТВА (Skewing) ---
  // Находим, в какую "соту" (тетраэдр) попала наша точка.
  // Это делается для того, чтобы работать с простой решеткой из тетраэдров,
  // а не с кубической, как в шуме Перлина.
  float s = (v.x + v.y + v.z) * C.x;
  
  // Получаем координаты точки в перекошенном пространстве.
  vec3 i = floor(v + s);
  float t = (i.x + i.y + i.z) * C.y;
  
  // --- ЭТАП 2: НАХОЖДЕНИЕ ВЕРШИН ТЕТРАЭДРА ---
  // Находим координаты нашей точки относительно ближайшей вершины решетки.
  vec3 x0 = v - (i - t);

  // Определяем, для каких из трех осей координата x0 самая большая.
  // Это определяет, в какой из четырех возможных тетраэдров мы попали.
  i1 = step(x0.y, x0.x); // i1 = 1 если y > x, иначе 0
  i2 = 1.0 - i1;         // i2 = 1 если x > y, иначе 0

  // Находим координаты трех других вершин тетраэдра.
    // x1 = x0 - i1 + C.xxx
    // x2 = x0 - i2 + C.yyy (где C.y = 2/3)
    // x3 = x0 - 1.0 + C.zzz (где C.z = 1/6 + 2/3 = 5/6)
  vec3 x1 = x0 - i1 + C.xxx;
  vec3 x2 = x0 - i2 + C.yyy;
  vec3 x3 = x0 - D.zzz; // D.z = 1.0

  // --- ЭТАП 3: ХЭШИРОВАНИЕ И ВЫЧИСЛЕНИЕ ВЕСОВ ---
  // Переносим координаты вершин в диапазон [0, N] и хэшируем их,
  // чтобы получить псевдослучайные градиентные векторы.
  i = mod(i, 289.0); // Предотвращаем проблемы с большими числами
  
  vec4 p = permute(permute(permute(
             i.z + vec4(0.0, i1, i2, 1.0))
           .xy + i.y + vec4(0.0, i1, i2, 1.0))
           .xy + i.x + vec4(0.0, i1, i2, 1.0));

  // Вычисляем вклад каждой вершины.
  // n = t^4 * (t * (t * t * a + b) + c) - это сглаживающая функция,
  // которая дает вес в зависимости от расстояния до вершины.

  float n_ = 0.142857142857; // = 1.0/7.0
  vec3 ns = n_ * D.wyz - D.xzx;

  vec4 j = p - 49.0 * floor(p * ns.z * ns.z); // mod(p,7*7)

  vec4 x_ = floor(j * ns.z);
  vec4 y_ = floor(j - 7.0 * x_); // mod(j,7)

  vec4 x = x_ * ns.x + ns.yyyy;
  vec4 y = y_ * ns.x + ns.yyyy;

  // Получаем индексы для таблицы градиентов (неявно через p)
   vec4 h = min(0.5 - vec4(dot(x, x), dot(y, y), dot(x, z=vec3(x)), dot(y, z=vec3(y))), vec4(0.6));

   vec4 b0 = vec4(x.x, y.x, x.y, y.y);
   vec4 b1 = vec4(x.z, y.z, x.w, y.w);
   vec4 b2 = floor(b0 * n_) + n_;
   b0 = b0 - floor(b0 * n_);
   b1 = b1 - floor(b1 * n_);

   vec4 s0 = vec4(b0.x, b1.x, b2.x, b3.x);
   vec4 s1 = vec4(b0.y, b1.y, b2.y, b3.y);
   vec4 s2 = vec4(b0.z, b1.z, b2.z, b3.z);
   vec4 s3 = vec4(b0.w, b1.w, b2.w, b3.w);

   vec4 sh = -step(h, vec4(0.0));
   vec4 a0 = b0.xzyw + s0.xzyw * sh.xxyy;
   vec4 a1 = b1.xzyw + s1.xzyw * sh.xxyy;
   vec4 a2 = b2.xzyw + s2.xzyw * sh.xxyy;
   vec4 a3 = b3.xzyw + s3.xzyw * sh.xxyy;

   // --- ЭТАП 4: ФИНАЛЬНОЕ СМЕШИВАНИЕ ---
   // Вычисляем итоговый вклад от всех четырех вершин и нормируем результат.
   vec3 p0 = vec3(a0.x, a1.x, a2.x);
   vec3 p1 = vec3(a0.y, a1.y, a2.y);
   vec3 p2 = vec3(a0.z, a1.z, a2.z);
   vec3 p3 = vec3(a0.w, a1.w, a2.w);

   m = max(0.6 - vec3(dot(x0,x0), dot(x1,x1), dot(x2,x2), dot(x3,x3)), vec3(0.0));
   m = m * m;

 return 42.0 * dot(m*m, vec4(dot(p0,x0), dot(p1,x1), dot(p2,x2), dot(p3,x3) ) );
}