
//#include </shader/simplexNoise.glsl>

uniform vec2 uResolution;
uniform float uProgress;
varying vec3 vColor;
attribute vec3 aPositionTarget;


void main()
{
    float progress = uProgress;
    vec3 mixedPosition = mix(position, aPositionTarget, progress);

    // Вычисляем финальную позицию частицы
    vec4 modelPosition = modelMatrix * vec4(mixedPosition, 1.0); // позиция в локальных координатах модели
    vec4 viewPosition = viewMatrix * modelPosition;          // позиция относительно камеры
    vec4 projectedPosition = projectionMatrix * viewPosition; // экранные координаты
    gl_Position = projectedPosition;   
    
    // Устанавливаем размер точки
    gl_PointSize = 1.5 * uResolution.y;
    gl_PointSize *= (1.0 / - viewPosition.z);    
    
}