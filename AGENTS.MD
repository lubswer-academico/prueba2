# AGENTS.MD

## Stack y Dependencias Aprobadas

- **Framework:** Flutter (Dart `^3.13.4`)
- **Sensores (Acelerómetro):** `sensors_plus`
- **Ubicación y permisos GPS:** `geolocator`
- **Backend y Realtime:** `supabase_flutter`
- **Gestión de estado:** BLoC (`flutter_bloc` + `equatable`)
- **Mapa gratuito:** OpenFreeMap + `maplibre_gl`
- **API de rutas (ETA / distancia):** OSRM (`https://router.project-osrm.org`)
- **Cliente HTTP:** `http`
- **Variables de entorno / credenciales:** `flutter_dotenv` (`.env` ignorado en Git)

## Arquitectura

Se adopta **Vertical Slicing** combinado con **Clean Architecture** y el patrón de **frontera de repositorio / inversión de dependencias**.

### Regla de Dependencias (No Negociable)

- La capa de `presentation` **NUNCA** accede directamente al acelerómetro, GPS, Supabase ni a la API de OSRM.
- Flujo estricto de dependencias:
  `presentation -> application -> domain <- infrastructure`
- `domain` es Dart puro: no importa Flutter, `supabase_flutter`, `sensors_plus`, `geolocator`, `maplibre_gl` ni `http`.
- La comunicación entre slices (por ejemplo, `braking` publicando un mensaje del sistema en `chat`) se realiza únicamente a través de interfaces definidas en `domain`, nunca acoplándose a `infrastructure`.
- La inyección de dependencias se resuelve en `core/di/` usando `RepositoryProvider` / `BlocProvider` de `flutter_bloc`.

### Slices del Proyecto (`lib/features/`)

- `session`: pantalla de inicio, selección de rol (Conductor / Supervisor) e interruptor de modo de sensor (Real / Simulado).
- `braking`: lectura de acelerómetro (real o simulado), regla de detección de frenazos y ventana `< 60 s`, y emisión de alertas.
- `tracking`: envío de GPS cada 15 s, manejo de permisos, mapa en tiempo real con OpenFreeMap (`maplibre_gl`) y cálculo de distancia/ETA por carretera con OSRM.
- `chat`: mensajería en tiempo real con Supabase Realtime, historial ordenado y mensajes del sistema.

### Estructura de Carpetas (`lib/`)

```text
lib/
├── main.dart
├── core/
│   ├── config/              # Constantes (punto de entrega -0.2105, -78.4910; 15s; 60s), .env, Supabase init
│   ├── errors/              # Fallos/excepciones tipadas de dominio
│   └── di/                  # Composición e inyección de dependencias (RepositoryProvider / factories)
│
└── features/<slice>/        # session | braking | tracking | chat
    ├── domain/
    │   ├── entities/        # Entidades puras de negocio
    │   ├── rules/           # Reglas puras (ej. ventana < 60s, umbral de frenazo)
    │   ├── repositories/    # Contratos abstractos de datos (Supabase, OSRM)
    │   └── services/        # Contratos abstractos de hardware (AccelerometerService, GpsService)
    ├── application/
    │   └── use_cases/       # Orquestación de casos de uso
    ├── infrastructure/
    │   ├── models/          # DTOs y mapeo JSON <-> Entity
    │   ├── repositories/    # Implementaciones concretas (Supabase*, Osrm*)
    │   └── services/        # Implementaciones de hardware (RealAccelerometer, SimulatedAccelerometer, Geolocator)
    └── presentation/
        ├── bloc/            # BLoCs / Cubits, eventos y estados (Equatable)
        ├── pages/           # Pantallas
        └── widgets/         # Componentes visuales reutilizables
```

### Convenciones

- Nombres de carpetas y archivos en `snake_case`.
- Si un slice (como `session`) no requiere alguna subcarpeta (por ejemplo `infrastructure/` o `rules/`), se omite en lugar de dejar carpetas vacías.
