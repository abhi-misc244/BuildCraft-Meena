# BuildCraft Meena

A house decorating game for kids, drawn in a realistic 2D isometric style. Pick a house, decorate the outside, then go from room to room filling each one with furniture, gadgets, gym equipment and decorations. Everything saves by itself.

## Houses and rooms

Every house starts **Outside**: the whole house on its plot, where you can add trees, hedges, plants, flower beds, lamps, a pool, stone paths, sun loungers and more, and change the house and roof colour.

| House | Rooms |
|---|---|
| Mansion | Living, Dining, Kitchen, Pantry, Garage, Game Room, Gymnastics Room, Bed Room, Guest Room, Religion Room, Work Room, Front Yard, Backyard, Swimming Pool, Alfresco, Garden |
| Individual House | Living, Kitchen, Dining, Bed Room, Religion Room, Garage, Front Yard, Backyard, Garden |
| Apartment | Living, Dining, Kitchen, Bed Room, Guest Room, Work Room |
| Unit | Living, Kitchen, Bed Room |

## Mini map

The map in the top right shows the floor plan of the house. A veranda runs through the middle of every house and joins all the rooms. Each room has an open door onto the veranda, and each room on the outside of the house has a window. The room you are in glows orange, and the map slides over to it when you change rooms. Tap a room on the map to go there, or tap the garden around the house to go Outside.

## How to play

* Tap a house on the first screen.
* Change rooms with the arrows, the room name at the top (shows every room), or the mini map. The house button goes back to the first screen.
* Pick a tab at the bottom, pick a thing, and tap the floor to put it there. Big things like the couch, bed, car and dining table take two tiles.
* Small things (laptop, phone, computer, plant, music system) go on top of a table, desk or dining table.
* Tap a thing again with the same tool, or use **Turn**, to spin it around. Use the **Eraser** to take things away. You can drag to paint carpets, pool water and paths, or to erase.

## Running it on your PC

1. Download Godot 4.3 or newer (the standard version, not .NET) from https://godotengine.org/download.
2. Open Godot, click **Import**, and pick this folder's `project.godot`.
3. Press **F5** (or the ▶ Play button). You can use the mouse in place of a finger.

## Putting it on an Android phone or tablet

1. In Godot: **Editor > Manage Export Templates > Download and Install**.
2. Install the Android SDK (the easiest way is Android Studio), then set its path in **Editor > Editor Settings > Export > Android**.
3. **Project > Export > Add... > Android**, then click **Export Project** to get an `.apk` file, or use the one-click deploy button with the phone connected over USB.

Full guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

## iOS (iPhone / iPad)

You need a Mac with Xcode and an Apple developer account. Godot exports an Xcode project, and you build that project on the Mac.
Guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html

## Changing things

Everything is in `main.gd`:

* `HOUSES` lists the houses, their room size, plot size and rooms. `PLANS` is the mini map layout, and `VERANDA` is the hall that joins the rooms (doors and windows are worked out from these).
* `ROOMS` sets each room's starting floor, wall colour and curtains.
* `_define_items()` draws each piece of furniture out of simple boxes. Copy one and change the numbers to make a new one, then add its name to `TAB_ITEMS`. The house outsides are in `_building_parts()`.
