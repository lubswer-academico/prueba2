| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
| --- | --- | --- | --- | --- |
| Selección de rol | Entrar con un rol | Entré a la app con un rol y verifique que el timepo de entrada y los datos presentados sean los correspondientes | | entrar.png |
| Selección de rol | Salir del rol | Cerré la sesion del rol y verifique que me redirija a la pantalla de inicio de la app | Cumple | salir.jpeg |
| Detección de frenazos | Lectura del sensor | Se agita fuertemente el celular para verificar que la lectura suba, esto sin la simulacion  | Cumple | sensor.jpeg|
| Detección de frenazos | Frenazo aislado |Se entra en modo simulacion y se manda un frenado simulado | Cumple | frenado.jpeg|
| Detección de frenazos | Conducción brusca | Se entra en modo simulado y se hace os frenados consecutivos antes de un minuto | cumple y se verifica que al supervisor le llegue la alerta | brusco.jpeg y supervisorBrusco.jpeg |
| Detección de frenazos | Frenazos separados | Se verifica que detecte los frenazos y queden registrados por separado en supaBase | Cumple | registro.jpeg |
| Posición del mapa | Seguimiento | Se verifica que se visualice la posicion en el mapa | Cumple | mapa.jpeg |
| Posición del mapa | Permiso denegado | Se entra en modo simulacion y se desactiva el permiso de ubicacion, verificando que no se envie la posicion | Cumple | denegado.jpeg |
| Tiempo estimado de llegada | Consulta de la ruta | Se verifica que se visualice el tiempo de llegada| Cumple| llegada.jpeg |
| Tiempo estimado de llegada | Falla de la API | Se quitan los datos moviles en el secular y se intenta ingresar a la app | Cumple | api.jpeg |
| Chat | Mensajes en tiempo real | Se verifica que se puedan mandar mensjajes y aparezca el historial para los dos roles| Cumple | chat.jpeg|

