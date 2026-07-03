<!-- <p align="center">
	<img width="600" height="600" src="art/iconOG.png"> 
</p> -->

# Friday Night Funkin': Indie Cross
## About
FNF: Indie Cross is a massive community collaboration with the goal of bringing together an ultimate rhythm gaming experience

## Android Support
This fork includes **experimental Android mobile support**! APK builds are generated automatically via GitHub Actions.

### Building for Android
```bash
# Install dependencies
haxelib install lime 7.9.0
haxelib install openfl 9.2.1
haxelib install flixel 5.3.1
haxelib run lime setup android

# Build
haxelib run lime build android -debug    # Debug APK
haxelib run lime build android -release  # Release APK
```

### Mobile Controls
- Virtual D-Pad for movement mechanics
- A/B buttons for note inputs  
- Android Back button for pause/exit

# Credits
### Team Credits in-game

### Friday Night Funkin'
 - [ninjamuffin99](https://twitter.com/ninja_muffin99) - Programming
 - [PhantomArcade3K](https://twitter.com/phantomarcade3k) and [Evilsk8r](https://twitter.com/evilsk8r) - Art
 - [Kawai Sprite](https://twitter.com/kawaisprite) - Music

This game was made with love to Newgrounds and its community. Extra love to Tom Fulp.'

### Bendy and the Ink Machine
 - [Joey Drew Studios](https://twitter.com/joeydrewstu)

### Cuphead
 - [Studio MDHR](https://twitter.com/studiomdhr)

### Undertale
 - [Toby Fox](https://twitter.com/tobyfox)

### Untitled Goose Game
 - [House House](https://twitter.com/house_house_)

### BINK Video Player
 - [RAD Game Tools](http://www.radgametools.com/)

### Adobe Animate CC - Texture Atlas for OpenFL
 - [mathieuanthoine](https://github.com/mathieuanthoine)


# Installation
1. [Install Haxe](https://haxe.org/download)
2. Install `git`.
	- Windows: install from the [git-scm](https://git-scm.com/downloads) website.
	- Linux: install the `git` package: `sudo apt install git` (ubuntu), `sudo pacman -S git` (arch), etc... (you probably already have it)
3. Install and set up the necessary libraries:
	- `haxelib install lime`
	- `haxelib install openfl`
	- `haxelib install flixel`
	- `haxelib run lime setup`
	- `haxelib run lime setup flixel`
	- `haxelib install flixel-tools`
	- `haxelib run flixel-tools setup`
	- `haxelib install flixel-addons`
	- `haxelib install flixel-ui`
	- `haxelib install linc_luajit`
	- `haxelib git discord_rpc https://github.com/Aidan63/linc_discord-rpc`
	- `haxelib git systools https://github.com/haya3218/systools`
	- `haxelib run lime rebuild systools windows`
	- `haxelib git tentools https://github.com/TentaRJ/tentools`
