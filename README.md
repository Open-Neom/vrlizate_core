# vrlizate_core

> **Capa 1 Base (100% Pure Dart) del VRlizate SDK** — Contratos limpios (`use_cases` y `repository`), modelos espaciales compartidos y llaves canónicas de localización para desacoplar los 26 módulos del SDK y facilitar la inyección de dependencias con SINT (`Bind.contract`).

![Arquitectura de vrlizate_core](doc/overview.png)

## Por qué existe `vrlizate_core`

- **100% Pure Dart (`sdk: ^3.14.0`, solo `vector_math`):** cero dependencia de Flutter. Corre en isolates, herramientas CLI, servidores y todos los paquetes Pure Dart de Capa 1 (`vrlizate_physics`, `vrlizate_world`, `vrlizate_earth`, `vrlizate_spatial_audio`, `vrlizate_ar`).
- **Inversión de Dependencias real:** cualquier módulo o app (`VRlizate_app`, experiencias `.vrlz`/`.vrlw` o proyectos que usan `neom_core`) importa únicamente `vrlizate_core` para hablar con servicios y repositorios mediante contratos abstractos, sin arrastrar paquetes concretos innecesarios.
- **Modelos y llaves compartidas:** elimina duplicación de poses 6DoF (`VrPose3D`), cajas envolventes (`VrBounds3D`), descriptores de experiencias (`VrExperienceDescriptor`), muestras de telemetría (`VrTelemetrySample`) y llaves de traducción (`VrCommonTranslationKeys`).

## Instalación

```yaml
dependencies:
  vrlizate_core: ^1.0.0
```

## Estructura Clean Architecture

| Carpeta | Contenido |
| :--- | :--- |
| `lib/domain/model/` | `VrPose3D`, `VrBounds3D`, `VrSpatialRayHit`, `VrExperienceDescriptor`, `VrGeoPoint`, `VrGeoPoiSummary`, `VrCorePresencePeer`, `VrTelemetrySample` |
| `lib/domain/repository/` | `VrPhysicsWorldRepository`, `VrWorldByteRepository`, `VrEarthPoiRepository`, `VrAcousticProfileRepository`, `VrArPlaneRepository`, `VrPresenceRepository`, `VrDocumentRepository`, `VrRetroSaveRepository`, `VrExperienceCatalogRepository`, `VrWatchPartyRepository` |
| `lib/domain/use_cases/` | `VrPhysicsService`, `VrWorldDecoderService`, `VrEarthGeodesicService`, `VrSpatialAudioService`, `VrArMeasurementUseCase`, `VrSpatialTrackingUseCase`, `VrInputSessionUseCase`, `VrCastUseCase`, `VrAssistantUseCase`, `VrNavigationService`, `VrReadingSessionUseCase`, `VrRetroRuntimeUseCase` |
| `lib/utils/` | `VrCoreCapabilityTier`, `VrExperienceFormat`, `VrTrackingReadiness`, `VrCoreSdkConstants`, `VrCommonTranslationKeys` |

## Ejemplo rápido (Pure Dart + Inyección de Contratos)

```dart
import 'package:vector_math/vector_math.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

void stepIfRegistered(VrPhysicsService physics) {
  physics.update(1 / 60);
  final hit = physics.raycast(Vector3(0, 1.6, 0), Vector3(0, 0, -1));
  if (hit != null) {
    print('Impacto en ${hit.targetId} a ${hit.distance.toStringAsFixed(2)} m');
  }
}
```

En capas Flutter con [`vrlizate_commons`](https://github.com/Open-Neom/vrlizate_commons) y [`sint`](https://pub.dev/packages/sint), cada paquete registra su implementación concreta al arrancar con `Bind.contract<VrPhysicsService, ...>()` y el resto del sistema solo llama `Sint.find<VrPhysicsService>()`.

## Licencia

Apache-2.0 — Open Neom.
