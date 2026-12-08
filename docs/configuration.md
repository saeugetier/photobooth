# Configuration

The application settings are stored in:

```text
~/.config/saeugetier/qtbooth.conf
```

This file holds settings such as the selected camera, neural-network runtime, printer, and settings-menu PIN. Prefer changing settings through the application menu when possible.

## Collage assets

Collage assets are stored in:

```text
~/.local/share/saeugetier/qtbooth/
```

This directory contains `Collages.xml`, backgrounds, borders, and other template images. Templates can be imported from USB storage: files ending in `xml`, `jpg`, `png`, or `svg` inside a USB `layout` directory are copied into the local template directory.

See [Collage templates](templates.md) for the XML structure and an example.