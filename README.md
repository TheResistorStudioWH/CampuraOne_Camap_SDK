# Campura One CAMAP SDK

[中文](#中文) · [English](#english)

---

## 中文

四种语言共用 CAMAP 0.1.0 文件格式，分别构建。格式规范由独立仓库 `CampuraOne_Camap` 管理；本仓库不依赖其工作目录。固定的规范版本与 Schema 摘要记录在 `camap-spec.lock.json`。

需要对齐 Apple 底图时，可使用 [Mac 原生对点校准工具](tools/mapkit-calibration/README.md)。一个锚点只修正平移，两个分散地标独立验证；通过后导出独立 `mapkit` 绑定及校准记录。近似坐标转换只用于初始候选，不作为验证数据。Swift 的 `TranslationCalibration` 提供相同的求解、验证与保留几何的文档更新接口。Xcode 仍只需选择 `CamapKit` library 产品。

## 目录与能力

| 目录 | 用途 | 本版能力 |
| --- | --- | --- |
| 根目录 Package.swift、swift/ | Xcode / Swift Package Manager | 类型模型、包读写、引用校验、坐标投影 |
| dart/ | Flutter / Dart | 包读写、保留字段的文档模型、引用校验、坐标投影 |
| typescript/ | 万卷图、学校 Web、Node | 包读写、引用校验、三方合并、室外路网寻路、坐标投影 |
| php/ | PHP 8.3 服务端 | 包读写、引用校验、三方合并、室外路网寻路 |
| tools/cli/ | Node 命令行 | 检查、校验、JSON 导入导出 |

各语言的包解析器限制为两文件、20 MiB 的 ZIP STORE，校验 CRC32 和 SHA-256。校验器检查核心字段、几何与引用关系；Schema 是独立的完整结构约束。**不要把 SDK 的成功解析视为对任意附加元数据的完整 JSON Schema 验证。** Swift 的 Codable 模型只保留已声明字段，应用不要添加规范外字段。扩展字段应先升级格式版本并同步全部 SDK。

## 接入方式

### iOS

在 Xcode 的 File → Add Package Dependencies 输入本 SDK 仓库的 Git URL，选择 `CamapKit`。根目录的 Package.swift 只引用 Swift 目录，Dart、TypeScript 和 PHP 文件不参与 iOS 构建。也可先用 Xcode 的 Add Local Package 选择本仓库根目录。

```swift
import CamapKit
let document = try Camap.read(from: fileURL)
try Camap.write(document, to: anotherURL)
// 高德 GCJ-02 → 近似 WGS-84，x 为经度、y 为纬度：
let gps = try CoordinateConversion.gcj02ToWGS84(Point(114.398994, 30.370608))
```

学生端 iOS 已通过 `CamapKit` 读取并校验已发布地图、绘制室外要素，并用于路线预览。SDK 本身不会自行请求定位、加载地图或生成室内导航。

### Server（PHP）

PHP SDK 与 `Camap.php` 一起部署在服务端，自动加载或 `CAMPURA_CAMAP_SDK_PATH` 必须能找到两个类。SDK 可通过 Composer path repository 安装，也可由服务端环境变量指向 `php/`；详见 `Server/docs/camap.md` 与 `Server/docs/navigation-deployment.md`。

### 学校 Web 与万卷图（TypeScript）

```json
{ "dependencies": { "@campura/camap": "file:../CampuraOne_Camap_SDK/typescript" } }
```

使用 TypeScript 本地依赖前先执行该目录的 `npm ci && npm run build`。Dart Git 依赖需指定 `path: dart`，Swift 不需要指定子路径。

## 本地构建与测试

```sh
swift test
cd typescript
npm ci
npm test
cd ../dart
dart pub get
dart analyze
dart test
cd ../php
php tests/test.php
```

## 命令行

在 TypeScript 编译完成后：

```sh
node tools/cli/camap.mjs inspect campus.camap
node tools/cli/camap.mjs validate campus.camap
node tools/cli/camap.mjs to-json campus.camap campus.json
node tools/cli/camap.mjs from-json campus.json campus.camap
```

## 坐标与绑定

文件内使用局部米制坐标。AMap 与 MapKit 分别保存绑定，不能直接复用 GCJ-02 与 WGS84 经纬度；投影函数不承担两者转换。示例只使用未绑定真实位置的演示校区。

Swift 的 `CoordinateConversion.gcj02ToWGS84` 是常用算法的近似反算，不是高德官方接口；仅提供粗略的经纬度范围检查，区域边界和转换精度不保证。无效、超范围或未收敛会抛错。结果适合生成候选坐标；用于 MapKit 校准、校园地标或导航之前，必须在实际底图和多个已知点核对误差。它只转换单点，不会自动生成或写入 `mapkit` 绑定，也不会解决旋转、比例或原始测绘误差。其他语言 SDK 暂未提供此转换。

坐标审计记录见 `docs/mapkit-coordinate-audit-2026-11-04.md`。

## 许可

为保证项目正常开发与协作，本仓库当前暂时使用自定义许可：源码公开可见，便于开发、评审与教学演示；版权归 Lin Shay（LShayc1owN）所有，目的在于防止他人冒名顶替或挪用本项目及 Codex 协助产出的劳动成果。商业使用、生产部署与再分发需另行取得书面授权。

---

## English

Four languages share the CAMAP 0.1.0 file format and are built separately. The format specification is managed by the independent repository `CampuraOne_Camap`; this repository does not depend on its working directory. The pinned specification version and Schema digest are recorded in `camap-spec.lock.json`.

To align with Apple basemaps, use the [Mac native point-pair calibration tool](tools/mapkit-calibration/README.md). One anchor only corrects translation, and two spread landmarks verify independently; once accepted it exports a separate `mapkit` binding and a calibration record. Approximate coordinate conversion is only for initial candidates, never as verification data. Swift's `TranslationCalibration` offers the same solving, verification and geometry-preserving document update API. Xcode still only needs the `CamapKit` library product.

## Directories and capabilities

| Directory | Purpose | Capabilities in this version |
| --- | --- | --- |
| Root Package.swift, swift/ | Xcode / Swift Package Manager | Type models, package read/write, reference validation, coordinate projection |
| dart/ | Flutter / Dart | Package read/write, field-preserving document model, reference validation, coordinate projection |
| typescript/ | Campura Map Studio, School Web, Node | Package read/write, reference validation, three-way merge, outdoor road-network routing, coordinate projection |
| php/ | PHP 8.3 server side | Package read/write, reference validation, three-way merge, outdoor road-network routing |
| tools/cli/ | Node command line | Inspect, validate, JSON import/export |

The package parsers in every language are limited to a two-file, 20 MiB ZIP STORE and verify CRC32 and SHA-256. Validators check core fields, geometry and reference relations; the Schema is a separate complete structural constraint. **Do not treat a successful SDK parse as full JSON Schema validation of arbitrary extra metadata.** Swift's Codable models keep only declared fields, and applications must not add fields outside the specification. Extending fields requires a format version bump and synchronised updates across all SDKs.

## Integration

### iOS

In Xcode choose File → Add Package Dependencies, enter this SDK repository's Git URL and select `CamapKit`. The root Package.swift references only the Swift directory, so Dart, TypeScript and PHP files take no part in the iOS build. You can also use Xcode's Add Local Package and pick this repository root.

```swift
import CamapKit
let document = try Camap.read(from: fileURL)
try Camap.write(document, to: anotherURL)
// AMap GCJ-02 → approximate WGS-84, x is longitude and y is latitude:
let gps = try CoordinateConversion.gcj02ToWGS84(Point(114.398994, 30.370608))
```

The student iOS app already uses `CamapKit` to read and validate published maps, draw outdoor features and support route preview. The SDK itself never requests location, loads a basemap or generates indoor navigation.

### Server (PHP)

The PHP SDK is deployed together with `Camap.php` on the server; autoloading or `CAMPURA_CAMAP_SDK_PATH` must resolve both classes. It can be installed through a Composer path repository or pointed at by a server environment variable; see `Server/docs/camap.md` and `Server/docs/navigation-deployment.md`.

### School Web and Campura Map Studio (TypeScript)

```json
{ "dependencies": { "@campura/camap": "file:../CampuraOne_Camap_SDK/typescript" } }
```

Run `npm ci && npm run build` in that directory before using the TypeScript local dependency. Dart Git dependencies must specify `path: dart`; Swift needs no subpath.

## Local build and test

```sh
swift test
cd typescript
npm ci
npm test
cd ../dart
dart pub get
dart analyze
dart test
cd ../php
php tests/test.php
```

## Command line

After the TypeScript build completes:

```sh
node tools/cli/camap.mjs inspect campus.camap
node tools/cli/camap.mjs validate campus.camap
node tools/cli/camap.mjs to-json campus.camap campus.json
node tools/cli/camap.mjs from-json campus.json campus.camap
```

## Coordinates and bindings

Files use local metric coordinates. AMap and MapKit store separate bindings and GCJ-02 and WGS84 coordinates cannot be reused across them; projection functions do not convert between the two. Examples only use demo campuses not bound to real locations.

Swift's `CoordinateConversion.gcj02ToWGS84` is an approximate inverse of a common algorithm, not an official AMap interface; it only provides coarse range checks and guarantees neither regional boundaries nor conversion accuracy. Invalid, out-of-range or non-converging input throws. The result suits generating candidate coordinates; before using it for MapKit calibration, campus landmarks or navigation you must check the error on the real basemap at multiple known points. It converts single points only, never generates or writes a `mapkit` binding, and does not resolve rotation, scale or original survey error. The other language SDKs do not provide this conversion yet.

The coordinate audit record is `docs/mapkit-coordinate-audit-2026-11-04.md`.

## License

To keep development and collaboration working, this repository temporarily uses a custom license: the source is publicly visible for development, review and teaching demonstrations, while copyright remains with Lin Shay (LShayc1owN). The purpose is to prevent others from falsely claiming or appropriating the work of this project and of the Codex-assisted output. Commercial use, production deployment and redistribution require separate written authorization.
