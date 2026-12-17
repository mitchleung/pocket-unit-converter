# Pocket Unit Converter

Pocket Unit Converter is a simple offline unit converter for everyday measurements. Convert length, weight/mass, volume, temperature, and area quickly on your Apple devices.

## Platforms

- iOS
- iPadOS
- macOS
- watchOS

## Features

- **Offline-first**: all conversions run on-device with no network required.
- **5 categories**: Length, Weight/Mass, Volume, Temperature, Area.
- **Grouped unit pickers**: From/To pickers show all units grouped by category.
- **Smart category switching**: when one picker moves to a different category, the other picker follows to that category’s first unit.
- **Tape-style pickers**: custom horizontal tape-measure style unit pickers with Canvas-drawn tick markings.
- **Live conversion**: result updates as you type or change units.
- **Swap units**: quickly swap From/To within the same category.
- **Sensible formatting**: locale-aware number formatting with trimmed trailing zeros.
- **Remembers last selection**: last used From/To units are stored locally on-device.
- **About screen**: app info and GitHub repository link.

## Units

### Length
Millimeter, Centimeter, Meter, Kilometer, Inch, Foot, Yard, Mile

### Weight / Mass
Milligram, Gram, Kilogram, Metric Ton, Ounce, Pound, Stone

### Volume
Milliliter, Liter, Cubic Meter, US Teaspoon, US Tablespoon, US Fluid Ounce, US Cup, US Pint, US Quart, US Gallon, UK Fluid Ounce, UK Pint, UK Quart, UK Gallon

### Temperature
Celsius, Fahrenheit, Kelvin

### Area
Square Millimeter, Square Centimeter, Square Meter, Square Kilometer, Square Inch, Square Foot, Square Yard, Acre, Hectare

## Project Setup

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the Xcode project.

### 1. Configure local signing

Copy the sample config and set your Apple Development Team ID:

```bash
cp Config/sample.xcconfig Config/local.xcconfig
```

Edit `Config/local.xcconfig`:

```xcconfig
APP_BUNDLE_IDENTIFIER = com.mitchleung.pocketunitconverter
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

> `Config/local.xcconfig` is gitignored and should not be committed.

### 2. Generate the Xcode project

```bash
xcodegen generate
```

### 3. Open in Xcode

Open `PocketUnitConverter.xcodeproj` and run the desired target.

## Testing

Run tests from Xcode or via `xcodebuild`. The core conversion logic is covered by unit tests (categories, conversion math, temperature offsets, formatting, and picker/category rules).

## Repository

https://github.com/mitchleung/pocket-unit-converter
