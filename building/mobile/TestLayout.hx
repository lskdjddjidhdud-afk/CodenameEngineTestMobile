import mobile.LaneMath;
import mobile.ArrowZones;
import mobile.ArrowZones.LaneHit;
import mobile.GestureKeys;

class TestLayout {
	static function main() {
		for (test in [[1280, 720, 1280, 720], [2400, 1080, 1600, 720], [2532, 1170, 1558, 720], [2048, 1536, 1280, 960], [0, 0, 1280, 720]]) {
			var v = LaneMath.viewport(test[0], test[1], 1280, 720, true);
			if (v.w != test[2] || v.h != test[3]) throw "Unexpected screen size";
			var f = LaneMath.viewport(test[0], test[1], 1280, 720, false);
			if (f.w != 1280 || f.h != 720) throw "Fixed size changed";
			for (count in [1, 4, 5, 6, 9]) {
				for (i in 0...count)
					if (LaneMath.pick(v.w * (i + 0.5) / count, v.h / 2, v.w, v.h, count) != i) throw "Wrong lane";
				for (xy in [[-1, 0], [0, -1], [v.w, 0], [0, v.h]])
					if (LaneMath.pick(xy[0], xy[1], v.w, v.h, count) != -1) throw "Out of bounds";
			}
		}
		for (i in 0...4) {
			if (LaneMath.pick(320 * i, 1, 1280, 720, 4) != i) throw "Left edge";
			if (LaneMath.pick(320 * (i + 1) - 0.1, 719, 1280, 720, 4) != i) throw "Right edge";
		}
		testArrows();
		testGestures();
		Sys.println("Layout, chords and gestures passed");
	}

	static function testArrows() {
		var zones = new ArrowZones();
		for (centers in [[150, 344, 643, 837], [440, 633, 975, 1168], [64, 146, 272, 354]]) {
			function at(x:Float, previous:LaneHit = -1, hidden:Int = -1):LaneHit {
				zones.begin(x, previous);
				for (i => center in centers) if (i != hidden)
					zones.add(i, center, 122, 164);
				return zones.result();
			}
			for (i => center in centers) {
				var hit = at(center);
				if (hit.first != i || hit.last != i) throw "Single arrow";
			}
			for (i in 0...3) {
				var middle = (centers[i] + centers[i + 1]) / 2;
				var hit = at(middle);
				if (hit.first != i || hit.last != i + 1) throw "Adjacent pair";
				if (at(middle + 5, hit) != hit || at(middle - 5, hit) != hit) throw "Hold jitter";
				if (at(centers[i + 1], hit) != LaneHit.single(i + 1)) throw "Slide onto single";
				if (at(middle, LaneHit.single(i)) != hit) throw "Slide onto pair";
				if (at(middle, -1, i).includes(i)) throw "Invisible arrow";
			}
			var a = at((centers[0] + centers[1]) / 2);
			var b = at((centers[2] + centers[3]) / 2);
			for (i in 0...4) if (a.includes(i) == b.includes(i)) throw "Two fingers";
			if (at(-500).first != -1 || at(3000).last != -1) throw "Outside arrows";
		}
	}

	static function testGestures() {
		var input = new GestureKeys();
		for (key in ["SPACE", "ENTER", "ACCEPT", "MOUSE"]) {
			input.frame(GestureKeys.TAP);
			if (!input.read(key, DOWN) || !input.read(key, HELD)) throw "Tap";
			for (other in ["SPACE", "ENTER", "ACCEPT", "MOUSE", "LEFT"])
				if (key != other && input.read(other, DOWN)) throw "Double action";
			input.frame(GestureKeys.TAP, true);
			if (input.read(key, DOWN) || !input.read(key, HELD)) throw "Hold";
			input.frame(null);
			if (!input.read(key, UP) || input.read(key, HELD)) throw "Release";
			input.frame(null);
			if (input.active) throw "Stuck key";
		}
		for (key in ["LEFT", "RIGHT", "UP", "DOWN", "ESCAPE"]) {
			input.frame(key);
			if (!input.read(key, DOWN) || input.read("ENTER", DOWN) || input.read("SPACE", DOWN))
				throw "Navigation";
			input.frame(null);
			if (!input.read(key, UP)) throw "Navigation release";
		}
		input.frame(GestureKeys.TAP);
		input.reset();
		if (input.active || input.read("ENTER", DOWN)) throw "State change";
	}
}
