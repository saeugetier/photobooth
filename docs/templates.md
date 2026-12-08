# Collage templates

Create or edit `Collages.xml` in the local template directory, `~/.local/share/saeugetier/qtbooth/`. The root element is `catalog`; each `collage` describes one selectable layout. A collage requires a `name`, `icon`, `background`, and at least one `image`. A `foreground` is optional and is drawn above the photos.

Image positions and sizes are fractions of the output area, from `0.0` to `1.0`. Optional border elements specify an image and its margins. Set `printable` to `false` for a non-printable, single-image layout.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<catalog version="1.0">
    <collage>
        <name>Single Image</name>
        <printable>false</printable>
        <icon>Single.svg</icon>
        <background>WhiteBackground.png</background>
        <foreground>ExampleForeground.png</foreground>
        <images>
            <image>
                <position x="0.0" y="0.0"/>
                <size width="1.0" height="1.0"/>
            </image>
        </images>
    </collage>
</catalog>
```

Use transparent PNG or SVG assets where transparency is needed, especially for foreground overlays and image borders. The repository's existing `Collages.xml` and image assets are useful examples.