# Create collage templates

Photobooth reads collage layouts from `Collages.xml`. The default local template directory is `~/.local/share/saeugetier/qtbooth/`. Put the XML file and its referenced images in that directory. You can also import templates from a USB drive: place the XML and its `.jpg`, `.png`, or `.svg` assets in a folder named `layout`.

The XML root is `<catalog version="1.0">`. Each child `<collage>` defines one layout shown in the selector. Use a unique `<name>` for each layout.

## Elements and attributes

| Element | Required | Attributes or value | Description |
| --- | --- | --- | --- |
| `<catalog>` | Yes | `version="1.0"` | Root element. The application currently accepts version `1.0`. It must contain at least one `<collage>`. |
| `<collage>` | Yes | None | Defines one layout. |
| `<name>` | Yes | Text | Unique layout name shown in the application. |
| `<icon>` | Yes | Text | Image file used in the layout selector. |
| `<printable>` | No | `true` or `false` | Whether the layout can be printed. Defaults to `true`. Use `false` for a capture-only layout. |
| `<background>` | Yes | Text | Background image drawn behind the photos. Exactly one is required. |
| `<foreground>` | No | Text | Optional overlay drawn in front of the photos. Use transparency to leave the photo openings visible. |
| `<size>` under `<collage>` | Yes | Integer `width` and `height` | Output canvas dimensions in pixels, for example `3570 x 2380`. |
| `<images>` | Yes | None | Contains one or more `<image>` elements. Exactly one `<images>` container is allowed per collage. |
| `<image>` | Yes | None | Defines a photo position and size. At least one is required. |
| `<position>` | Yes, per image | Float `x` and `y` | Top-left position as a fraction of the canvas, normally between `0.0` and `1.0`. |
| `<size>` under `<image>` | Yes, per image | Float `width` and `height` | Photo area as a fraction of the canvas. For example, `0.5` is half the canvas width or height. |
| `<rotation>` | No | Float text | Rotates the photo in degrees around its center. The rotated photo must still fit inside the canvas. |
| `<border>` | No | None | Adds a frame around this photo. Contains one required `<file>` and may contain a `<margin>`. |
| `<file>` under `<border>` | Yes, if `<border>` is used | Text | Border image filename. |
| `<margin>` under `<border>` | No | Integer `top`, `left`, `right`, and `bottom` | Insets for the border image. If present, all four attributes are required. |
| `<effectPreset>` | No | Effect resource path | Effect applied by default to this photo, for example `qrc:/shaders/posterize.frag.qsb`. |
| `<effectSelectable>` | No | `true` or `false` | Whether the user can choose an effect for this photo. Defaults to `true`. |

There are two different `<size>` elements: the one directly inside `<collage>` sets the output canvas in pixels; the one inside each `<image>` sets that photo's normalized area. Position and image-size values are floating-point fractions, not pixel values. Keep every photo rectangle, including its rotation, within the canvas.

The background is behind all photos. A foreground overlay and individual borders are drawn over them. Use transparent PNG or SVG assets for overlays and borders when parts of the image should remain visible.

## Example

This example defines a non-printable single-photo layout and a printable four-photo layout with borders. The canvas size is required for every collage.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<catalog version="1.0">
    <collage>
        <name>Single Image</name>
        <printable>false</printable>
        <icon>Single.svg</icon>
        <background>WhiteBackground.png</background>
        <foreground>ExampleForeground.png</foreground>
        <size width="3570" height="2380"/>
        <images>
            <image>
                <position x="0.0" y="0.0"/>
                <size width="1.0" height="1.0"/>
            </image>
        </images>
    </collage>
    <collage>
        <name>Four Images Border</name>
        <icon>FourBorder.svg</icon>
        <background>StarsBackground.jpg</background>
        <size width="3570" height="2380"/>
        <images>
            <image>
                <position x="0.0" y="0.0"/>
                <size width="0.5" height="0.5"/>
                <border>
                    <file>RedBorder.png</file>
                    <margin top="10" left="10" right="10" bottom="10"/>
                </border>
            </image>
            <image>
                <position x="0.5" y="0.0"/>
                <size width="0.5" height="0.5"/>
                <border>
                    <file>RedBorder.png</file>
                    <margin top="30" left="30" right="30" bottom="30"/>
                </border>
            </image>
            <image>
                <position x="0.0" y="0.5"/>
                <size width="0.5" height="0.5"/>
                <border>
                    <file>RedBorder.png</file>
                    <margin top="20" left="20" right="20" bottom="20"/>
                </border>
            </image>
            <image>
                <position x="0.5" y="0.5"/>
                <size width="0.5" height="0.5"/>
                <border>
                    <file>RedBorder.png</file>
                    <margin top="50" left="50" right="50" bottom="50"/>
                </border>
            </image>
        </images>
    </collage>
</catalog>
```

The example refers to `Single.svg`, `FourBorder.svg`, `WhiteBackground.png`, `ExampleForeground.png`, `StarsBackground.jpg`, and `RedBorder.png`; make sure each file exists in the template directory. The repository's `XmlData.xml` and `images/` directory contain additional examples.