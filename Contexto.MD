APP PARA LOGISTICA DE UNA EMPRESA DE TRASLADO DE AUTOS
* IMPORTANTE: LOS ESCENARIOS SON EL CONTRATO -> Si algo no está escrito, no se pide, y si se busca implementar algo distinto a lo ecrito, el escenario no se cumple.

- 2 ROLES. Coductor: Traslada los autos desde la consencionaria hasta un punto. Supervisor: Supervisa las operaciones.
- Conductor: Comparte ubicacion, detecta frenado brusco, 
- Supervisor: Ve el veiculo en un mapa (Vehiculo del conductor),sabe cuanto falta para que llegue, puede chatear con el conductor.
- Reglas:  frenazo por un semaforo solo se registra, dos frenazos en menos de un minuto es una señal de conduccion peligrosa y se avvisan al supervisor. Se defini un punto de entrega unico y este esta en la latitud -0.2105 y longitud -78.4910
- La aplicacion usa el acelerómetro del celular para conocer los frenazos, ,una desaceleracion fuerte que dra una freccion de segundo. Con el telefono quieto sobre la mesa la lectura ronda 0.
- Simulacion: La aplicacion debe incluir un simulador del sensor para validarla el dia de la defensa: un interruptor para pasar del sensor real al modo simulado, un control deslizante para variar la lectura y un botón "Simular frenazo" que produzca el evento completo. En la pantalla simepre debe verse si la lectura es real o simulada. En las pantallas dentro de la app no se puede cambiar de tipo de modo, eso se delega a la pantalla de ingreso.
- Supabase: Se usa el real time de supabase para el chat y el guardado de estado en sus base de datos, no es necesario un manejo de cuentas, se trabaja con datos quemados. 

- Para ver la ruta y la ubicacion del conductor se usa un mapa Gratuito.
- Se va a usar una API de rutas que entregue la distancia y el tiempo por carretera. (Como referencia OSRM u oPENrOUTEsERVICE -Puedes recomendarme otra en esta parte si es que lo prefieres).
- Reglas app: La interfaz no debe acceder directamente al sensor, a Supabase ni a la API externa.

* REQUISITOS

* * Seleccion de rol

- Escenario 1: Entrar con un rol -> Dado que la aplicacion muestra la pantalla de inicio con los botones "Entrar como conductor" y "Entrar como supervisor"  , CUANDO el ususario presiona uno de los botones , ENTONCES se abre la pantalla de ese rol
- Escenario 2: Salir del rol ->  DADO QUE el usuario en la pantalla de su rol , CUANDO presiona salir , ENTONCES cvuelve a la pantalla de inicio y l aaplicacion deja de enviar posisiones

* * Deteccion de frenazos

- Escenario 1: Lectura del sensor -> DADO QUE el conductor tiene abierta su pantalla, CUANDO el telefono se mueve, ENTONCES se ve la lectura del acelerómetro actualizandose y la indicacion de si es real o simulada.
- Escenario 2: Frenazo aislado -> DADO QUE el conductor tiene abierta su pantalla, CUENDO se detecta un frenazo, con el sensor real o con el boton "Simular Frenazo", y  no hubo uno otro en el último minuto, ENTONCES el frenazo se guarda con la osicon pero no se avisa alñ supervisor.
- Escenario 3: Conduccion Brusca -> DADO QUE ya se registro un frenazo, CUANDO se detecta otro antes de que pase un minuto, ENTONCES el supervisor ve un aviso en su pantalla y en el chat aparece un mensaje del sistema con alerta.
- ESCENARIO 4: Frenazos separados -> DADO QUE ya se eregistro un frenazo CUANDO  el siguiente ocurre despues de más de un minuto ENTONCES no se avisa al supervisor.

* * Posision del mapa

- EScenario 1: Sguimiento -> DADO QUE el conductor consedio el permiso de ubicacion, CUANDO pasan 15 segundos, ENTONCES su posicion se guarfa y el marcador del vehiculo se mueve en el mapael supervisor sin recargar la pantalla , junto al marcador fijo del punto de entrega.
- Escenario 2: Permiso denegado -> DADO QUE  el conductor abre su pantalla , CUANDO niega el permiso de ubicacion, ENTONCES se muestra un mensaje que explica para qué se necesita el permiso y la aplicacion no se cierra.

* * Tiempo estimado de llegada

- Escenario 1: Consulta de la ruta -> DADO QUE existe una posion del vehiculo, CUANDO el supervisor abre su pantalla o presiona Actualizar, ENTONCES  se muestran la distancia y el tiempo que faltan para llegar al punto de entrega por carretera.
- Escenario 2: Falla de la API -> DADO QUE la consulta de la ruta falla, CUANDO el supervisor mira la atrjeta del tiempo de llegada, ENTONCES  se muestra  "No se pudo calcular el tiempo de llegada" con un botón Reintentar y la aplicacion no se cierra.

* * Chat
- Escenario 1: Mensajes en tiempo real -> DADO QUE los dos roles tienen el chat abierto en dispositivvos distintos¿, CUANDO uno envia un mensaje, ENTONCES el otro ve lo que aparece sin recargar.
- Escenario 2: Historial y mensajes del sistema ->DADO QUE existen mensajes guardados , CUANDO el usuario abre el chat, ENTONCES ve los mensajes anteriores en orden, y los mensajes del sistema se distinguen de los escritos por las personas.

