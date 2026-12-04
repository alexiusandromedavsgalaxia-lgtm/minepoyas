# MINEPOYAS

Sandbox 3D de mundo compartido, concebido para iPad y desarrollado con Godot 4 / GDScript.

## Visión
Un solo universo simulado. Construcción, recursos, economía, empleo, empresas, fábricas, tecnología, familias y habitantes comparten datos y se afectan entre sí. No son minijuegos separados.

## Base implementada
- Proyecto Godot 4 con viewport 4:3 y orientación horizontal.
- Escena 3D, terreno inicial, iluminación y personaje.
- Controles táctiles: joystick, giro de cámara y botones grandes.
- Modos creativo y supervivencia.
- Inventario común, depósitos finitos y recolección de recursos.
- Construcción de bloques con coste de materiales en supervivencia.
- Panel creativo para añadir recursos y ajustar el dinero.
- Mercado con compra y venta conectadas al inventario y al dinero.
- Creación de familias con nombres, adultos y menores.
- Casas físicas y habitantes 3D que se desplazan por el mundo.
- Necesidades, edades y actividades de los habitantes.
- Empresas, contratación y salarios diarios.
- Cadenas de fabricación temporizadas para tablones, vidrio, piezas, circuitos, baterías y teléfonos.
- Diseñador inicial de proyectos de sistema operativo con componentes que consumen recursos.
- Guardado local de inventario, dinero, tiempo, familias, habitantes, depósitos, bloques, empresas, proyectos y trabajos de fábrica.

## Abrir el proyecto
Abrir la carpeta en Godot 4.5.1 o posterior.

## Compilación iPad
El workflow ios-build.yml ejecuta la validación en un runner macOS de GitHub y prepara la exportación iOS. Para producir una compilación firmada e instalable se necesita configurar la identidad de equipo, certificado y perfil de aprovisionamiento de Apple en el entorno de Actions.

## Estado
Es una primera versión jugable de sistemas base, no el juego completo. Faltan, entre otras cosas, terreno procedural por chunks, navegación avanzada de habitantes, edificios funcionales, tiendas, transporte, electricidad, más cadenas industriales, diseñador OS visual más profundo, pruebas reales en iPad y distribución.
