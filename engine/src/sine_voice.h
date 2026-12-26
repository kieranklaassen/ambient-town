#pragma once

#include <cmath>

#include <dsp_util.h>

namespace ambient {

// One sine voice with a click-free linear attack and exponential release so
// releases decay into the reverb tail instead of cutting to silence.
//
// A finger can lie on it (docs/fingers.md): its bend is the pitch, its press
// swells the voice, and its slide colours it, with overtones towards the far
// edge of the key and the octave below towards the near one. A voice no
// finger has moved is the plain sine it always was, sample for sample.
struct SineVoice {
  enum class Stage { kIdle, kAttack, kSustain, kRelease };

  static constexpr float kTwoPi = 6.28318530717958647692f;
  static constexpr float kAttackSeconds = 0.008f;
  static constexpr float kReleaseSeconds = 0.4f;
  // A hand sends a value every few milliseconds: this is how long one takes to arrive.
  static constexpr float kFingerSeconds = 0.012f;
  // Pressed all the way the voice is twice as loud, 6 dB.
  static constexpr float kPressSwell = 1.0f;

  Stage stage = Stage::kIdle;
  int note_id = -1;
  float phase = 0.0f;
  float phase_increment = 0.0f;
  float gain = 0.0f;
  float envelope = 0.0f;
  float attack_increment = 0.0f;
  float release_coefficient = 0.0f;

  // The finger: where each axis is, and where it is going.
  bool touched = false;
  float finger_step = 0.0f;
  float bend = 0.0f, bend_to = 0.0f;
  float press = 0.0f, press_to = 0.0f;
  float slide = 0.0f, slide_to = 0.0f;  // -1 (near edge) to 1 (far edge)
  // The octave below runs at half the speed, so it needs a phase of its own.
  float sub_phase = 0.0f;

  void init(float sample_rate) {
    attack_increment = 1.0f / (kAttackSeconds * sample_rate);
    // Exponential decay reaching -60 dB over the release time.
    release_coefficient =
        std::exp(-6.9077553f / (kReleaseSeconds * sample_rate));
    finger_step = 1.0f - std::exp(-1.0f / (kFingerSeconds * sample_rate));
  }

  void note_on(int id, float frequency, float note_gain, float sample_rate) {
    note_id = id;
    phase_increment = kTwoPi * frequency / sample_rate;
    gain = note_gain;
    stage = Stage::kAttack;
    // A finger is on the note it struck: the next note starts at rest.
    touched = false;
    bend = bend_to = press = press_to = slide = slide_to = 0.0f;
    sub_phase = 0.0f;
  }

  void finger(int axis, float value) {
    touched = true;
    switch (axis) {
      case 0:
        bend_to = value;
        break;
      case 1:
        press_to = value < 0.0f ? 0.0f : value > 1.0f ? 1.0f : value;
        break;
      case 2:
        slide_to = (value < 0.0f ? 0.0f : value > 1.0f ? 1.0f : value) * 2.0f - 1.0f;
        break;
      default:
        break;
    }
  }

  void note_off() {
    if (stage != Stage::kIdle) stage = Stage::kRelease;
  }

  float render() {
    switch (stage) {
      case Stage::kIdle:
        return 0.0f;
      case Stage::kAttack:
        envelope += attack_increment;
        if (envelope >= 1.0f) {
          envelope = 1.0f;
          stage = Stage::kSustain;
        }
        break;
      case Stage::kSustain:
        break;
      case Stage::kRelease:
        envelope = livemix::flush_denormal(envelope * release_coefficient);
        if (envelope == 0.0f) {
          stage = Stage::kIdle;
          note_id = -1;
          return 0.0f;
        }
        break;
    }

    if (touched) return render_touched();
    phase += phase_increment;
    if (phase >= kTwoPi) phase -= kTwoPi;
    return std::sin(phase) * envelope * gain;
  }

  float render_touched() {
    bend += (bend_to - bend) * finger_step;
    press += (press_to - press) * finger_step;
    slide += (slide_to - slide) * finger_step;
    const float increment = phase_increment * std::exp2(bend * (1.0f / 12.0f));
    phase += increment;
    // A note bent far up can pass a whole turn in one step.
    while (phase >= kTwoPi) phase -= kTwoPi;
    sub_phase += increment * 0.5f;
    while (sub_phase >= kTwoPi) sub_phase -= kTwoPi;

    float tone = std::sin(phase);
    const float up = slide > 0.0f ? slide : 0.0f;
    const float down = slide < 0.0f ? -slide : 0.0f;
    // Overtones that would fold back over the top are left out before they do.
    const float room = increment < 0.7f ? 1.0f : increment > 1.0f ? 0.0f : (1.0f - increment) / 0.3f;
    tone += up * room * (0.42f * std::sin(2.0f * phase) + 0.2f * std::sin(3.0f * phase));
    tone += down * 0.5f * std::sin(sub_phase);
    // What was added is taken off again as loudness, so a slide is a colour and not a swell.
    tone /= 1.0f + 0.35f * up + 0.3f * down;
    return tone * envelope * gain * (1.0f + kPressSwell * press);
  }
};

}  // namespace ambient
