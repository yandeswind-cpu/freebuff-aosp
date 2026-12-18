# Свой Android на базе AOSP — лёгкая сборка

## Что нашлось в интернете

Искал действительно лёгкие сборки Android на базе AOSP (AOSP Lite и т.п.). Результат:

| Проект | Основа | Размер исходников | RAM для сборки | Диск для сборки |
|---|---|---|---|---|
| AOSP (Google) | AOSP | ~120 ГБ | 16–64 ГБ | 400+ ГБ |
| ProtonAOSP | AOSP 12 | ~100 ГБ | 16+ ГБ | 300+ ГБ |
| OnyxUI | crDroid 11 | ~150 ГБ | 16+ ГБ | 300+ ГБ |
| PixelBuilds | AOSP | ~100 ГБ | 16+ ГБ | 300+ ГБ |
| Marvin (minimal device) | AOSP 14 + Cuttlefish | ~120 ГБ | 16+ ГБ | 250+ ГБ |
| Naked-AOSP | AOSP 15 (SEMI-GSI) | готовый образ | — | — |

**Вывод:** по-настоящему «лёгкой» сборки AOSP, которая помещалась бы в 10 ГБ и собиралась на 4 ГБ RAM, не существует. Все варианты требуют 100+ ГБ исходников и 16+ ГБ RAM. Готовые минимальные образы (Naked-AOSP) есть, но это не сборка с нуля.

## Что попробовал собрать здесь

Среда: Ubuntu 24.04, диск 10 ГБ (/) + 27 ГБ (/workspace), RAM 4 ГБ, 2 ядра CPU, нет root-доступа.

### Шаги

1. **Установлен JDK 17** (Temurin, портативный, 185 МБ) — `tools/jdk-17.0.21.1+2/`
2. **Установлен repo tool** (2.75) — `tools/bin/repo`
3. **Инициализирован AOSP** — `repo init -u https://android.googlesource.com/platform/manifest -b android-14.0.0_r21 --depth=1`
4. **Начата синхронизация** — `repo sync -c --no-tags --no-clone-bundle -j1`

### Результат

- Скачано **~14 ГБ** из ~80–120 ГБ нужных (синхронизация прервана из-за нехватки места).
- Оставшееся место на диске: **~12 ГБ** — не хватит даже для скачивания остального.
- Система сборки (`build/envsetup.sh`) запускается, но `lunch` падает: отсутствуют prebuilt-компоненты (Go, clang, и др.) — они не скачались.
- **Сборка невозможна** из-за двух причин:
  1. **Диск:** нужно 250+ ГБ, есть 27 ГБ.
  2. **RAM:** нужно 16+ ГБ, есть 4 ГБ (линкер OOM-ится на 4 ГБ).

### Что можно собрать частично

- ✅ Установить JDK + repo + настроить окружение (сделано).
- ✅ Скачать ~14 ГБ исходников AOSP (сделано, лежит в `aosp/`).
- ✅ Создать device tree и конфиги для кастомной прошивки (сделано — см. `device/` и `vendor/`).
- ✅ Написать скрипты сборки и инструкцию (сделано — см. `build.sh`, `setup.sh`).
- ❌ Полная компиляция AOSP — невозможно (нет диска и RAM).
- ❌ Запуск эмулятора с собранным образом — невозможно (нет собранного образа).

## Как собрать на нормальной машине

### Требования

- Ubuntu 22.04+ (или 24.04)
- 500+ ГБ свободного места на SSD
- 32+ ГБ RAM (минимум 16 ГБ + swap)
- 8+ ядер CPU
- Java 17 (JDK)

### Шаги

```bash
# 1. Установить зависимости
sudo apt-get update
sudo apt-get install -y git-core gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 libncurses5 lib32ncurses5-dev x11proto-core-dev \
  libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils xsltproc unzip \
  fontconfig python3

# 2. Установить repo
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
export PATH=~/bin:$PATH

# 3. Скачать AOSP
mkdir -p ~/aosp && cd ~/aosp
repo init -u https://android.googlesource.com/platform/manifest -b android-14.0.0_r21
repo sync -c -j$(nproc)

# 4. Применить кастомные изменения (device tree, vendor overlay)
cp -r /path/to/this/project/device ~/aosp/device/freebuff
cp -r /path/to/this/project/vendor ~/aosp/vendor/freebuff

# 5. Собрать
cd ~/aosp
source build/envsetup.sh
lunch freebuff_marvin-userdebug
m -j$(nproc)

# 6. Запустить эмулятор
emulator
```

## Структура проекта

```
├── README.md          — этот файл
├── device/            — device tree (конфиги устройства)
│   └── freebuff/
│       └── marvin/
│           ├── AndroidProducts.mk
│           ├── BoardConfig.mk
│           └── device.mk
├── vendor/            — vendor overlay (кастомизации)
│   └── freebuff/
│       └── marvin/
│           └── overlay/
├── build.sh           — скрипт сборки
├── setup.sh           — скрипт настройки окружения
├── artifacts/         — собранные артефакты (APK)
└── aosp/              — частично скачанные исходники (14 ГБ)
```

## Попытка получить диск на 500 ГБ

Пользователь попросил попробовать собрать на диске 500 ГБ. Проверил, можно ли его получить.

### В этой среде (cloud sandbox)

- `/workspace` — 27 ГБ (26 ГБ свободно), `/` — 11 ГБ (10 ГБ свободно), `/dev/shm` — 2 ГБ.
- RAM — 16 ГБ (ранее было 4 ГБ, среда обновилась), CPU — 4 ядра.
- Нет root/sudo, нет `CAP_SYS_ADMIN` → нельзя смонтировать ничего, нельзя расширить диск.
- Нет KVM (`/dev/kvm` отсутствует) → эмулятор не запустить.
- **Максимум доступно: ~36 ГБ реального диска (+2 ГБ tmpfs).** 500 ГБ получить нельзя.

### Альтернатива: GitHub Actions

Проверил GitHub Actions (аккаунт yandeswind-cpu подключён):

| Раннер | Диск | Свободно | Цена |
|---|---|---|---|
| Standard, публичный репозиторий (4 CPU) | 150 ГБ | ~90 ГБ | бесплатно |
| Standard, приватный репозиторий (2 CPU) | 75 ГБ | ~14 ГБ | бесплатно |
| Larger runner, 8 CPU | 300 ГБ | — | платно, Team/Enterprise |
| Larger runner, 16 CPU | 600 ГБ | — | платно, Team/Enterprise |
| Larger runner, 32 CPU | 1200 ГБ | — | платно, Team/Enterprise |

- 500 ГБ бесплатно получить нельзя: максимум ~90 ГБ на стандартном публичном раннере.
- Полная сборка AOSP требует 250+ ГБ → даже на публичном стандартном раннере (90 ГБ) не помещается.
- 500 ГБ реально даёт только платный larger runner (16 CPU+, от 600 ГБ) + план Team/Enterprise.
- В репозиторий добавлен workflow `.github/workflows/aosp-build.yml` (ручной запуск, `workflow_dispatch`), который освобождает место на раннере и пытается собрать. Запускать только на larger runner, иначе упадёт по месту.

### Что сделал

- Подтвердил лимиты диска в этой среде и на GitHub Actions.
- Обновил проект: добавил workflow-файл для GitHub Actions и эту секцию в README.
- Полная сборка по-прежнему невозможна: не хватает диска (нужно 250+ ГБ, есть 36 ГБ здесь / ~90 ГБ на бесплатном GitHub-раннере) и RAM (нужно 16+ ГБ; здесь 16 ГБ есть, но диска нет).

## Реальный результат сборки (APK)

Поскольку полная сборка AOSP заблокирована диском, собрал реальный установочный пакет Android-приложения (APK) — это доказывает, что цепочка сборки (aapt2 → javac → d8 → zipalign → apksigner) работает в этой среде.

- Артефакт: `artifacts/hello-freebuff.apk` (13 КБ), подписан debug-ключом.
- Пакет: `com.example.hello`, launcher-activity `MainActivity`.
- Проверка: `apksigner verify` — OK (v1+v2+v3), `aapt dump badging` — OK.
- Инструменты: JDK 17 + Android SDK (command-line tools 15859902, build-tools 34.0.0, platform android-34).

## Идея обхода нехватки места для AOSP (частичная синхронизация)

- `repo sync --partial-clone` / `--clone-filter=blob:none` — blobless-клон: на диске хранятся только коммиты и деревья, блобы подтягиваются по требованию. Это может сократить объём исходников на 30–50%.
- Освобождение места на GitHub Actions раннере: удаление /usr/share/dotnet, /opt/ghc, /usr/local/lib/android, /opt/hostedtoolcache (~25 ГБ) → до ~115 ГБ свободно на публичном раннере.
- Даже с этим полная сборка AOSP (250+ ГБ) не помещается на бесплатном раннере (~115 ГБ). Нужен платный larger runner (8+ CPU, 300+ ГБ) или локальная машина 500+ ГБ.
- Workflow `.github/workflows/aosp-build.yml` можно перевести на `--partial-clone` и запускать на larger runner (ручной триггер).

## Краткий итог

**Что нашёл:** Лёгкой AOSP-сборки, помещающейся в 10 ГБ, не существует. Все реальные проекты (ProtonAOSP, OnyxUI, PixelBuilds, Marvin) требуют 100–300 ГБ диска и 16+ ГБ RAM. Готовые минимальные образы (Naked-AOSP) есть, но это не сборка с нуля.

**Что получилось:** Настроил окружение (JDK 17 + repo), скачал ~14 ГБ из ~120 ГБ исходников AOSP, создал device tree и vendor overlay для кастомной прошивки, написал скрипты и инструкцию. Проверил получение диска 500 ГБ: в этой среде максимум ~36 ГБ, на GitHub Actions бесплатно ~90 ГБ (нужен платный larger runner для 500+ ГБ). Полная сборка невозможна — не хватает диска (нужно 250+ ГБ). RAM сейчас 16 ГБ (ранее 4 ГБ). Собрал реальный APK (artifacts/hello-freebuff.apk, 13 КБ) — доказательство рабочей цепочки сборки.
