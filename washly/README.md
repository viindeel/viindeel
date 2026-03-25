# 🚗 Washly

**Washly** es una aplicación móvil multiplataforma (iOS & Android) construida con **Flutter** que ayuda al usuario a decidir cuándo es el mejor momento para lavar su coche, basándose en las condiciones meteorológicas actuales y futuras.

---

## 📸 Características principales

| Funcionalidad | Descripción |
|---|---|
| 📅 **Calendario inteligente** | Vista mensual con días marcados en verde (recomendado) o rojo (no recomendado) |
| 🌦️ **Pronóstico del tiempo** | Integración con OpenWeatherMap (previsión de 7 días) |
| 🤖 **Sistema de recomendación** | Puntuación 0-100 basada en lluvia, viento y temperatura |
| 📍 **Geolocalización** | Detección automática de ubicación + cambio manual de ciudad |
| 🔔 **Notificaciones** | Alertas cuando hay un buen día para lavar o se acerca lluvia |
| 📊 **Historial** | Registro de lavados con estadísticas (total, media, último lavado) |
| 🌙 **Modo oscuro** | Tema claro y oscuro con Material 3 |
| ⚙️ **Configuración** | Sensibilidad a lluvia y viento personalizable |

---

## 🏗️ Arquitectura

El proyecto sigue **Clean Architecture** con separación clara de capas:

```
lib/
├── core/                        # Elementos compartidos
│   ├── constants/               # Constantes de app y API
│   ├── services/                # NotificationService
│   ├── theme/                   # AppTheme (light + dark)
│   └── utils/                   # Utilidades de fecha
├── data/                        # Capa de datos
│   ├── datasources/             # WeatherRemoteDatasource, WashHistoryLocalDatasource
│   ├── models/                  # WeatherModel, ForecastModel, WashRecordModel
│   └── repositories/            # Implementaciones de repositorios
├── domain/                      # Capa de dominio
│   ├── entities/                # WeatherEntity, WashRecommendationEntity, WashRecordEntity
│   ├── repositories/            # Interfaces de repositorios
│   └── usecases/                # GetWeatherForecast, GetWashRecommendation, WashHistory
└── presentation/                # Capa de presentación (MVVM)
    ├── providers/               # WeatherProvider, WashHistoryProvider, SettingsProvider
    ├── screens/                 # Home, Calendar, History, Settings
    └── widgets/                 # RecommendationCard, WeatherInfoCard, StatsCard, etc.
```

**Gestión de estado:** [Provider](https://pub.dev/packages/provider) (patrón MVVM)

---

## 🔧 Lógica de recomendación

La puntuación (0-100) se calcula así para cada día:

| Condición | Penalización |
|---|---|
| Probabilidad de lluvia ≥ umbral | Hasta -50 puntos |
| Velocidad del viento ≥ umbral | Hasta -30 puntos |
| Temperatura < 5 °C | -20 puntos |
| Lluvia activa prevista | -25 puntos |
| Tormenta eléctrica | -40 puntos |

| Puntuación | Mensaje | Estado |
|---|---|---|
| ≥ 80 | ¡Perfecto para lavar tu coche! 🚗✨ | ✅ Recomendado |
| 60-79 | Buen día para lavar tu coche 👍 | ✅ Recomendado |
| 40-59 | Condiciones aceptables, pero con precaución ⚠️ | ❌ No recomendado |
| 20-39 | No recomendable hoy 🌧️ | ❌ No recomendado |
| < 20 | Definitivamente NO laves tu coche hoy 🌊 | ❌ No recomendado |

---

## 🚀 Cómo ejecutar la app

### Requisitos previos

- [Flutter SDK](https://flutter.dev/docs/get-started/install) ≥ 3.0.0
- Dart ≥ 3.0.0
- Android Studio / Xcode (para emuladores)
- Una clave API gratuita de [OpenWeatherMap](https://openweathermap.org/api)

### 1. Configurar la API key

La app usa `String.fromEnvironment` para leer la clave en tiempo de compilación. La forma recomendada es:

```bash
flutter run --dart-define=OWM_API_KEY=tu_clave_aqui
flutter build apk --dart-define=OWM_API_KEY=tu_clave_aqui
```

Alternativamente, edita `lib/core/constants/api_constants.dart` y cambia el valor `defaultValue`:

```dart
static const String apiKey = String.fromEnvironment('OWM_API_KEY', defaultValue: 'tu_clave_aqui');
```

> **Nota de seguridad:** Nunca commitees una clave real en el código fuente.

### 2. Instalar dependencias

```bash
cd washly
flutter pub get
```

### 3. Ejecutar en Android / iOS

```bash
# Listar dispositivos disponibles
flutter devices

# Ejecutar en un dispositivo específico
flutter run -d <device_id>

# Ejecutar en modo release
flutter run --release
```

### 4. Construir APK (Android)

```bash
flutter build apk --release
# APK generado en: build/app/outputs/flutter-apk/app-release.apk
```

### 5. Construir IPA (iOS)

```bash
flutter build ios --release
# Requiere macOS con Xcode configurado
```

---

## 📦 Dependencias principales

| Paquete | Versión | Uso |
|---|---|---|
| `provider` | ^6.1.2 | Gestión de estado (MVVM) |
| `http` | ^1.2.1 | Llamadas a la API del tiempo |
| `geolocator` | ^12.0.0 | Geolocalización |
| `geocoding` | ^3.0.0 | Geocodificación inversa |
| `table_calendar` | ^3.1.2 | Calendario mensual |
| `shared_preferences` | ^2.3.2 | Persistencia de ajustes |
| `sqflite` | ^2.3.3+1 | Base de datos historial (SQLite) |
| `flutter_local_notifications` | ^18.0.1 | Notificaciones push locales |
| `timezone` | ^0.9.4 | Zonas horarias para notificaciones |
| `intl` | ^0.19.0 | Formato de fechas |
| `permission_handler` | ^11.3.1 | Gestión de permisos |
| `connectivity_plus` | ^6.0.5 | Detección de conectividad |

---

## 🗃️ Base de datos (SQLite)

Tabla `wash_records`:

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | INTEGER PK | Identificador único |
| `date` | TEXT | Fecha del lavado (ISO 8601) |
| `notes` | TEXT | Notas opcionales del usuario |
| `weather_condition` | TEXT | Condición meteorológica en ese momento |
| `created_at` | TEXT | Fecha de creación del registro |

---

## ⚙️ Permisos requeridos

### Android (`AndroidManifest.xml`)
- `INTERNET` — llamadas a la API del tiempo
- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` — geolocalización
- `POST_NOTIFICATIONS` — notificaciones (Android 13+)
- `RECEIVE_BOOT_COMPLETED` — restaurar notificaciones al reiniciar
- `VIBRATE` — vibración en notificaciones

### iOS (`Info.plist`)
- `NSLocationWhenInUseUsageDescription` — geolocalización
- Notificaciones locales (sin permisos especiales en Info.plist)

---

## 🎨 Diseño

- **Material 3** con tema verde (`#4CAF50`) como color principal
- **Verde** = día recomendado ✅
- **Rojo** (`#F44336`) = día no recomendado ❌
- **Ámbar** (`#FF9800`) = condiciones aceptables ⚠️
- Soporte completo de **modo oscuro**

---

## 📄 Estructura de carpetas completa

```
washly/
├── android/                     # Configuración nativa Android
│   ├── app/
│   │   ├── build.gradle
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── kotlin/com/washly/app/MainActivity.kt
│   └── build.gradle
├── ios/                         # Configuración nativa iOS
│   └── Runner/
│       ├── AppDelegate.swift
│       └── Info.plist
├── lib/                         # Código fuente Dart
│   ├── main.dart                # Punto de entrada
│   ├── app.dart                 # MaterialApp + tema
│   ├── core/
│   │   ├── constants/
│   │   ├── services/            # NotificationService
│   │   ├── theme/
│   │   └── utils/
│   ├── data/
│   │   ├── datasources/
│   │   ├── models/
│   │   └── repositories/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   └── presentation/
│       ├── providers/
│       ├── screens/
│       └── widgets/
├── pubspec.yaml                 # Dependencias Flutter
└── analysis_options.yaml        # Reglas de linting
```
