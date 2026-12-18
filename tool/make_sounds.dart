// Writes the files of assets/sounds: `make sounds`.
// Run it again after a change in draw_timeline.dart.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:family_games/games/two_letters/draw_timeline.dart';

const rate = 44100;
late Float64List samples;
final random = Random(7);

/// Adds a sound at [ms]; [wave] gives its level at a time in seconds.
void add(double ms, double seconds, double Function(double t) wave) {
  final start = (ms * rate / 1000).round();
  final length = (seconds * rate).round();
  for (var i = 0; i < length && start + i < samples.length; i++) {
    final t = i / rate;
    // Short fades at both ends: no crackle.
    final fade = min(1.0, min(i / 20, (length - i) / 200));
    samples[start + i] += wave(t) * fade;
  }
}

double tone(double hz, double t) => sin(2 * pi * hz * t);
double noise() => random.nextDouble() * 2 - 1;

/// A small wooden click, when a cell goes by.
void click(double ms, double hz, double level) {
  final pitch = hz * (0.97 + random.nextDouble() * 0.06);
  add(
    ms,
    0.04,
    (t) =>
        level *
        (tone(pitch, t) * exp(-t / 0.006) +
            0.5 * tone(pitch * 2.7, t) * exp(-t / 0.003) +
            0.5 * noise() * exp(-t / 0.0015)),
  );
}

/// The reel hits its stop: a wooden knock with some weight.
void knock(double ms, double level) {
  add(ms, 0.25, (t) {
    // The pitch falls from 190 to 80 Hz.
    final phase = 2 * pi * (80 * t + 110 * 0.03 * (1 - exp(-t / 0.03)));
    return level *
        (sin(phase) * exp(-t / 0.07) +
            0.6 * tone(520, t) * exp(-t / 0.018) +
            0.35 * noise() * exp(-t / 0.004));
  });
}

/// A marimba note.
void note(double ms, double hz, double level, double decay) {
  add(
    ms,
    decay * 5,
    (t) =>
        level *
        (tone(hz, t) * exp(-t / decay) +
            0.3 * tone(hz * 3.93, t) * exp(-t / (decay * 0.25)) +
            0.1 * tone(hz * 9.6, t) * exp(-t / (decay * 0.08))),
  );
}

/// A TV horn section: it holds the note, with a little vibrato, then lets go.
void horn(double ms, double hz, double level, double seconds) {
  var phase = 0.0;
  add(ms, seconds + 0.12, (t) {
    final vibrato = 1 + 0.006 * sin(2 * pi * 5.5 * t) * min(1, t / 0.15);
    phase += 2 * pi * hz * vibrato / rate;
    // Bright when it attacks, softer while it holds.
    final bright = 0.55 + 0.45 * exp(-t / 0.08);
    var sum = 0.0;
    for (var n = 1; n <= 16; n++) {
      sum += sin(phase * n) * pow(bright, n - 1) / n;
      sum += sin(phase * n * 1.004) * pow(bright, n - 1) / n * 0.6;
    }
    final attack = min(1.0, t / 0.012);
    final release = t < seconds ? 1.0 : exp(-(t - seconds) / 0.04);
    return level * sum * attack * release;
  });
}

/// A cymbal: bright noise that rings, then fades.
void cymbal(double ms, double level, double seconds) {
  var last = 0.0;
  add(ms, seconds, (t) {
    final value = noise();
    // Only the high part of the noise: the difference of two samples.
    final high = value - last;
    last = value;
    return level * high * exp(-t / (seconds * 0.3));
  });
}

/// A crowd that claps: many short claps, louder then fewer.
void applause(double ms, double seconds) {
  final count = (seconds * 90).round();
  for (var i = 0; i < count; i++) {
    final part = random.nextDouble();
    // More claps at the start, then they thin out.
    final at = ms + part * part * seconds * 1000;
    final level = 0.25 * (0.5 + random.nextDouble()) * (1 - part * 0.7);
    var last = 0.0;
    add(at, 0.03, (t) {
      last += (noise() - last) * 0.6;
      return level * last * exp(-t / 0.006);
    });
  }
}

/// A sparkle of small bells, high and quick.
void sparkle(double ms, int bells) {
  const hzs = [2093.0, 2637.0, 3136.0, 4186.0];
  for (var i = 0; i < bells; i++) {
    note(ms + i * 35, hzs[random.nextInt(hzs.length)], 0.08, 0.08);
  }
}

/// A game show buzzer: a sharp buzz that grabs the room, then a bright note.
void buzzer(double hz) {
  knock(0, 0.8);
  add(10, 0.22, (t) {
    // Odd harmonics only: the hard sound of a buzzer.
    var sum = 0.0;
    for (var n = 1; n <= 15; n += 2) {
      sum += sin(2 * pi * hz / 2 * n * t) / n;
    }
    return 0.3 * sum;
  });
  horn(200, hz * 2, 0.22, 0.25);
  note(200, hz * 4, 0.25, 0.12);
}

void main() {
  write('draw', 3400, draw);
  write('buzz_blue', 650, () => buzzer(293.66));
  write('buzz_red', 650, () => buzzer(392));
  write('wrong', 700, () {
    // The game show "no": two low buzzes, the second one longer.
    for (final (ms, seconds) in [(0.0, 0.16), (220.0, 0.38)]) {
      add(ms, seconds, (t) {
        var sum = 0.0;
        for (var n = 1; n <= 21; n += 2) {
          sum += sin(2 * pi * 98 * n * t) / n;
          sum += sin(2 * pi * 103.5 * n * t) / n;
        }
        return 0.25 * sum * min(1, t / 0.01);
      });
    }
  });
  write('found', 1300, () {
    // "Ta-da!": two short horn notes, then the chord, a cymbal and bells.
    horn(0, 392.00, 0.3, 0.09);
    horn(120, 523.25, 0.3, 0.09);
    for (final hz in [523.25, 659.26, 783.99, 1046.50]) {
      horn(240, hz, 0.22, 0.6);
    }
    cymbal(240, 0.25, 0.9);
    sparkle(260, 8);
  });
  write('win', 3600, () {
    // A fanfare in triplets, a long chord, and the crowd claps.
    for (final (i, hz) in [392.00, 392.00, 392.00, 523.25].indexed) {
      horn(i * 130.0, hz, 0.3, 0.1);
    }
    horn(560, 659.26, 0.3, 0.12);
    horn(720, 587.33, 0.3, 0.12);
    for (final hz in [523.25, 659.26, 783.99, 1046.50]) {
      horn(880, hz, 0.22, 1.3);
    }
    cymbal(880, 0.3, 1.6);
    sparkle(900, 12);
    applause(800, 2.8);
  });
  write('gong', 1800, gong);
  write('start', 650, () {
    // Dice shaken twice, then thrown.
    for (final ms in [0.0, 45.0, 110.0, 150.0]) {
      click(ms, 1700, 0.35);
    }
    knock(260, 0.6);
    click(320, 1500, 0.3);
    note(260, 783.99, 0.45, 0.07);
  });
  write('tick', 90, () => click(5, 1100, 0.6));
  write('tile', 450, () {
    knock(0, 0.5);
    note(0, 659.26, 0.4, 0.08);
  });
  write('card', 260, card);
  write('goose', 620, () {
    honk(0, 0.2);
    honk(260, 0.32);
  });
}

/// A small table gong. Its tones do not match, like those of real metal.
void gong() {
  knock(0, 0.35);
  for (final (ratio, level, decay) in [
    (1.0, 0.5, 0.45),
    (1.48, 0.3, 0.35),
    (2.09, 0.28, 0.28),
    (2.56, 0.18, 0.2),
    (3.91, 0.12, 0.1),
  ]) {
    add(0, 1.8, (t) => level * tone(220 * ratio, t) * exp(-t / decay));
    // A second voice, slightly apart, makes the metal shimmer.
    add(0, 1.8, (t) => level * 0.6 * tone(221.5 * ratio, t) * exp(-t / decay));
  }
}

/// A goose: a nasal voice that jumps up, then falls.
void honk(double ms, double seconds) {
  var phase = 0.0;
  add(ms, seconds, (t) {
    final part = t / seconds;
    final hz = 330 + 150 * sin(pi * min(1, part * 1.6)) - 60 * part;
    phase += 2 * pi * hz / rate;
    var sum = 0.0;
    for (var n = 1; n <= 14; n++) {
      // The throat rings around 1200 Hz.
      final near = (hz * n - 1200) / 700;
      sum += sin(phase * n) * (0.25 + exp(-near * near)) / sqrt(n);
    }
    return sum * (1 + 0.12 * noise()) * min(1, t / 0.015) * (1 - part * part);
  });
}

/// Paper rubs on paper, then the card snaps on the table.
void card() {
  var last = 0.0;
  add(0, 0.14, (t) {
    // Soft noise: each sample stays close to the one before.
    last += (noise() - last) * 0.35;
    return 0.5 * last * sin(pi * t / 0.14);
  });
  knock(140, 0.18);
  click(140, 900, 0.5);
}

void draw() {
  for (final (reel, hz, level) in [
    (themeReel, 900.0, 0.14),
    (firstLetterReel, 1250.0, 0.18),
    (secondLetterReel, 1600.0, 0.22),
  ]) {
    for (final ms in reel.clicksMs) {
      // The clicks get louder as the reel slows down.
      click(ms, hz, level * (0.6 + 0.6 * ms / reel.stopMs));
    }
  }

  // Each stop goes up the C major chord, and the last one opens it.
  knock(themeReel.stopMs, 0.45);
  note(themeReel.stopMs, 392.00, 0.3, 0.12);
  knock(firstLetterReel.stopMs, 0.6);
  note(firstLetterReel.stopMs, 523.25, 0.35, 0.14);
  knock(secondLetterReel.stopMs, 0.8);
  for (final (i, hz) in [523.25, 659.26, 783.99, 1046.50].indexed) {
    note(secondLetterReel.stopMs + i * 45, hz, 0.3, 0.2);
  }
}

/// Runs [make] on an empty track, then saves the track.
void write(String name, int ms, void Function() make) {
  samples = Float64List(rate * ms ~/ 1000);
  make();
  final peak = samples.fold(0.0, (m, v) => max(m, v.abs()));
  final data = Int16List.fromList([
    for (final v in samples) (v / peak * 0.89 * 32767).round(),
  ]).buffer.asUint8List();
  final header = ByteData(44);
  void text(int at, String value) {
    for (var i = 0; i < 4; i++) {
      header.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  header.setUint32(4, 36 + data.length, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, 1, Endian.little);
  header.setUint32(24, rate, Endian.little);
  header.setUint32(28, rate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  text(36, 'data');
  header.setUint32(40, data.length, Endian.little);
  File(
    'assets/sounds/$name.wav',
  ).writeAsBytesSync([...header.buffer.asUint8List(), ...data]);
}
