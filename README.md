# 🔥 Flame Multiplayer — Battle City

Un juego multijugador tipo Battle City construido con **Flutter + Flame** y **Firebase Realtime Database**.

---

## 📋 Requisitos previos

| Herramienta | Versión mínima |
|-------------|---------------|
| Flutter     | ≥ 3.40       |
| Dart        | ≥ 3.11       |
| FVM (opcional) | cualquier versión |

---

## 🚀 Configuración inicial

### 1. Clona el repositorio

```bash
git clone https://github.com/TU_USUARIO/flame_multiplayer.git
cd flame_multiplayer
```

### 2. Instala las dependencias

```bash
flutter pub get
```

### 3. Configura Firebase

Este proyecto requiere un proyecto de Firebase propio. Las credenciales **no están incluidas en el repositorio** por razones de seguridad.

#### 3.1 Configura `firebase_options.dart`

```bash
# Copia el archivo de ejemplo
cp lib/firebase_options.dart.example lib/firebase_options.dart
```

Luego edita `lib/firebase_options.dart` y reemplaza todos los valores `YOUR_*` con las credenciales reales de tu proyecto Firebase. Puedes encontrarlas en:

> **Firebase Console** → Selecciona tu proyecto → ⚙️ Configuración del proyecto → Tus apps

#### 3.2 Configura `google-services.json` (Android)

1. Ve a **Firebase Console** → Configuración del proyecto → Android
2. Descarga el archivo `google-services.json`
3. Colócalo en: `android/app/google-services.json`

#### 3.3 Configura `GoogleService-Info.plist` (iOS)

1. Ve a **Firebase Console** → Configuración del proyecto → iOS
2. Descarga el archivo `GoogleService-Info.plist`
3. Colócalo en: `ios/Runner/GoogleService-Info.plist`


#### 3.4 Activa Firebase Realtime Database

En la consola de Firebase, asegúrate de que **Firebase Realtime Database** esté activado con las reglas adecuadas para desarrollo:

```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```

> ⚠️ Cambia estas reglas antes de pasar a producción.

---

## ▶️ Correr el proyecto

```bash
# Android / iOS
flutter run

# Web
flutter run -d chrome

# Con FVM
fvm flutter run
```

---

## 📁 Estructura del proyecto

```
flame_multiplayer/
├── lib/
│   ├── main.dart                      # Punto de entrada, inicialización de Firebase
│   ├── firebase_options.dart.example  # ✅ Plantilla pública
│   ├── data/                          # Repositorios y servicios de datos
│   └── presentation/
│       └── game.dart                  # Juego principal con Flame
└── pubspec.yaml
```

---

## 📦 Dependencias principales

| Paquete | Uso |
|---------|-----|
| [flame](https://pub.dev/packages/flame) | Motor de juego 2D |
| [firebase_core](https://pub.dev/packages/firebase_core) | Inicialización Firebase |
| [firebase_database](https://pub.dev/packages/firebase_database) | Realtime Database (multijugador) |
| [uuid](https://pub.dev/packages/uuid) | Generación de IDs únicos para jugadores |

---

## 🤝 Contribuir

1. Haz un fork del proyecto
2. Crea tu rama: `git checkout -b feature/mi-feature`
3. Configura tu propio Firebase (ver sección de configuración)
4. Haz commit: `git commit -m "feat: mi nueva feature"`
5. Abre un Pull Request

---

## 📄 Licencia

Este proyecto está bajo la licencia [MIT](LICENSE).
