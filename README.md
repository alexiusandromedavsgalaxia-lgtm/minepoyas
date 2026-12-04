# MINEPOYAS

Sandbox 3D de mundo compartido para iPad, desarrollado con Godot 4.5.1 y GDScript.

## Universo y simulación

Construcción, recursos, economía, empleo, empresas, fábricas, tecnología, familias y habitantes comparten datos. Los sistemas nuevos están registrados como servicios del mundo y conectados al bucle principal donde corresponde.

## Sistemas implementados

- Proyecto Godot 4 con viewport 4:3 y orientación horizontal.
- Escena 3D, controles táctiles, modos creativo y supervivencia.
- Terreno procedural por chunks: ruido determinista, malla y colisión por chunk, carga y descarga alrededor del jugador.
- Depósitos finitos y recolección de recursos, incluidos minerales y materias primas industriales.
- Construcción de bloques con coste de materiales en supervivencia.
- Familias, casas físicas, habitantes autónomos y rutas A* sobre una cuadrícula compartida que evita edificios registrados.
- Necesidades, edades y actividades de residentes, empleo, empresas y salarios.
- Edificios físicos de fábrica, alimentación, ferretería, colegio y parque. Las tiendas tienen existencias y precios; comprar cerca de ellas consume inventario real.
- Red eléctrica con generadores, baterías, consumidores, prioridades y estados de suministro.
- Red de transporte del pueblo con paradas, línea, tarifa y autobús visible en movimiento.
- Cadenas industriales adicionales: cemento, acero, cable de cobre, plástico, panel solar, motor y autobús, además de las cadenas originales.
- Diseñador de sistemas operativos con módulos visuales conectables en un lienzo GraphEdit, manifiesto compilable, costes y versiones.
- Guardado local de la partida y datos de familias, habitantes, recursos, empresas y proyectos.

## Pruebas automáticas

El workflow de GitHub Actions valida los scripts, arranca la escena en modo headless y ejecuta tests/systems_smoke.gd, que comprueba energía, compras en tiendas, rutas de transporte, producción y compilación de proyectos OS.

## Compilación iPad

GitHub Actions usa un runner macOS. Para exportar un IPA instalable hacen falta los datos de firma de Apple y el perfil de aprovisionamiento configurados como secretos de Actions. Si no están configurados, el workflow ejecuta las pruebas y omite la exportación del IPA.

## Estado real

Esta ampliación añade sistemas jugables y sus conexiones principales, pero no equivale todavía a un simulador terminado ni a pruebas en un iPad físico. La navegación actual es A* en cuadrícula, el transporte es una primera línea automatizada, la electricidad usa balance de potencia y el diseñador OS genera un manifiesto de módulos, no ejecuta todavía un sistema operativo real. Quedan por desarrollar IA social y escolar más profunda, interiores y operaciones específicas de cada edificio, embarque de pasajeros y más líneas de transporte, redes eléctricas espaciales, interfaz de conexiones entre todos los sistemas y pruebas de rendimiento en hardware iPad.
