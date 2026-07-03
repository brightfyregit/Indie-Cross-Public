package mobile;

import flixel.FlxG;
import flixel.graphics.frames.FlxTileFrames;
import flixel.group.FlxSpriteGroup;
import flixel.ui.FlxButton;
import flixel.ui.FlxVirtualInput.FlxInputVirtual;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.system.FlxAssets;
import flixel.util.FlxDestroyUtil;

@:keep
class FlxVirtualPad extends FlxSpriteGroup
{
    public var buttonA:FlxButton;
    public var buttonB:FlxButton;
    public var buttonC:FlxButton;
    public var buttonX:FlxButton;
    public var buttonY:FlxButton;
    public var buttonZ:FlxButton;
    public var dPad:DPad;
    public var altDPad:AltDPad;

    var _graphics:Map<String, FlxGraphic> = [];
    var _ AssetPath:String;

    public function new(?graphicPath:String, ?mode:mobile.MobileControlsMode)
    {
        super();
        _AssetPath = graphicPath;

        if (mode == null)
            mode = MobileControls.LEFT_FULL;

        switch(mode)
        {
            case LEFT_FULL:
                setupLeftFull();
            case RIGHT_FULL:
                setupRightFull();
            case A_B:
                setupAB();
            case A_B_X_Y:
                setupABXY();
        }
    }

    function getMode():mobile.MobileControlsMode
    {
        if (FlxG.save.data.mobileControlsMode != null)
            return cast FlxG.save.data.mobileControlsMode;
        return LEFT_FULL;
    }

    function setupLeftFull():Void
    {
        dPad = new DPad(_AssetPath);
        add(dPad);

        buttonA = new Button(FlxG.width - 80, FlxG.height - 80, "A", _AssetPath);
        buttonB = new Button(FlxG.width - 160, FlxG.height - 80, "B", _AssetPath);
        add(buttonA);
        add(buttonB);
    }

    function setupRightFull():Void
    {
        altDPad = new AltDPad(_AssetPath);
        add(altDPad);

        buttonA = new Button(FlxG.width - 80, FlxG.height - 80, "A", _AssetPath);
        buttonB = new Button(FlxG.width - 160, FlxG.height - 80, "B", _AssetPath);
        add(buttonA);
        add(buttonB);
    }

    function setupAB():Void
    {
        buttonA = new Button(FlxG.width - 80, FlxG.height - 160, "A", _AssetPath);
        buttonB = new Button(FlxG.width - 80, FlxG.height - 80, "B", _AssetPath);
        add(buttonA);
        add(buttonB);
    }

    function setupABXY():Void
    {
        buttonA = new Button(FlxG.width - 80, FlxG.height - 80, "A", _AssetPath);
        buttonB = new Button(FlxG.width - 160, FlxG.height - 80, "B", _AssetPath);
        buttonX = new Button(FlxG.width - 240, FlxG.height - 80, "X", _AssetPath);
        buttonY = new Button(FlxG.width - 80, FlxG.height - 160, "Y", _AssetPath);
        buttonC = new Button(FlxG.width - 160, FlxG.height - 160, "C", _AssetPath);
        buttonZ = new Button(FlxG.width - 240, FlxG.height - 160, "Z", _AssetPath);
        add(buttonA);
        add(buttonB);
        add(buttonC);
        add(buttonX);
        add(buttonY);
        add(buttonZ);
    }

    public function getButton(id:String):FlxButton
    {
        return switch(id)
        {
            case "A": buttonA;
            case "B": buttonB;
            case "C": buttonC;
            case "X": buttonX;
            case "Y": buttonY;
            case "Z": buttonZ;
            default: null;
        };
    }

    override public function destroy():Void
    {
        super.destroy();

        if (dPad != null)
        {
            dPad = FlxDestroyUtil.destroy(dPad);
        }
        if (altDPad != null)
        {
            altDPad = FlxDestroyUtil.destroy(altDPad);
        }
        buttonA = FlxDestroyUtil.destroy(buttonA);
        buttonB = FlxDestroyUtil.destroy(buttonB);
        buttonC = FlxDestroyUtil.destroy(buttonC);
        buttonX = FlxDestroyUtil.destroy(buttonX);
        buttonY = FlxDestroyUtil.destroy(buttonY);
        buttonZ = FlxDestroyUtil.destroy(buttonZ);

        for (g in _graphics)
        {
            FlxG.bitmap.removeCache(g);
        }
        _graphics = [];
    }
}

class DPad extends FlxSpriteGroup
{
    public var up:FlxButton;
    public var down:FlxButton;
    public var left:FlxButton;
    public var right:FlxButton;

    var _AssetPath:String;

    public function new(?graphicPath:String)
    {
        super(0, 0);
        _AssetPath = graphicPath;

        var size:Int = 80;
        var spacing:Int = 10;

        up = new FlxButton(0, 0, "UP", _AssetPath);
        up.loadGraphic(Std.string((_AssetPath != null) ? _AssetPath + "dpad.png" : "mobile/dpad.png"), true, size, size);
        up.loadGraphic("mobile/dpad.png", true, size, size);
        up.updateHitbox();
        up.x = 0;
        up.y = 0;

        left = new FlxButton(0, 0, "LEFT", _AssetPath);
        left.loadGraphic("mobile/dpad.png", true, size, size);
        left.updateHitbox();
        left.x = 0;
        left.y = up.y + size + spacing;

        right = new FlxButton(0, 0, "RIGHT", _AssetPath);
        right.loadGraphic("mobile/dpad.png", true, size, size);
        right.updateHitbox();
        right.x = left.x + size + spacing;
        right.y = left.y;

        down = new FlxButton(0, 0, "DOWN", _AssetPath);
        down.loadGraphic("mobile/dpad.png", true, size, size);
        down.updateHitbox();
        down.x = 0;
        down.y = left.y + size + spacing;

        add(up);
        add(left);
        add(right);
        add(down);
    }

    override public function destroy():Void
    {
        super.destroy();
        up = FlxDestroyUtil.destroy(up);
        down = FlxDestroyUtil.destroy(down);
        left = FlxDestroyUtil.destroy(left);
        right = FlxDestroyUtil.destroy(right);
    }
}

class AltDPad extends FlxSpriteGroup
{
    public var up:FlxButton;
    public var down:FlxButton;
    public var left:FlxButton;
    public var right:FlxButton;

    public function new(?graphicPath:String)
    {
        super(FlxG.width - 240, 0);

        var size:Int = 80;
        var spacing:Int = 10;

        up = new FlxButton(0, 0, "UP", _AssetPath);
        up.loadGraphic("mobile/dpad.png", true, size, size);
        up.updateHitbox();
        up.x = 80;
        up.y = 0;

        left = new FlxButton(0, 0, "LEFT", _AssetPath);
        left.loadGraphic("mobile/dpad.png", true, size, size);
        left.updateHitbox();
        left.x = 0;
        left.y = up.y + size + spacing;

        right = new FlxButton(0, 0, "RIGHT", _AssetPath);
        right.loadGraphic("mobile/dpad.png", true, size, size);
        right.updateHitbox();
        right.x = left.x + size + spacing;
        right.y = left.y;

        down = new FlxButton(0, 0, "DOWN", _AssetPath);
        down.loadGraphic("mobile/dpad.png", true, size, size);
        down.updateHitbox();
        down.x = 80;
        down.y = left.y + size + spacing;

        add(up);
        add(left);
        add(right);
        add(down);
    }

    override public function destroy():Void
    {
        super.destroy();
        up = FlxDestroyUtil.destroy(up);
        down = FlxDestroyUtil.destroy(down);
        left = FlxDestroyUtil.destroy(left);
        right = FlxDestroyUtil.destroy(right);
    }
}

class Button extends FlxButton
{
    var _AssetPath:String;

    public function new(X:Float = 0, Y:Float = 0, Label:String, ?graphicPath:String)
    {
        super(X, Y, Label);
        _AssetPath = graphicPath;

        loadGraphic("mobile/button.png", true, 80, 80);

        switch(Label)
        {
            case "A":
                frame = 0;
            case "B":
                frame = 1;
            case "C":
                frame = 2;
            case "X":
                frame = 3;
            case "Y":
                frame = 4;
            case "Z":
                frame = 5;
        }

        updateHitbox();
    }
}
