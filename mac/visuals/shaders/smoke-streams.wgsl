struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> ssPx: f32;
var<private> ssWide: f32;
var<private> ssN: vec3<f32>;
var<private> ssFlash: f32;
var<private> ssSkin: vec3<f32>;
var<private> ssHalo: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e329 = (*p);
(*p) = fract((_e329 * vec2<f32>(105.354f, 406.228f)));
let _e332 = (*p);
let _e333 = (*p);
let _e336 = (*p);
(*p) = (_e336 + vec2(dot(_e332, (_e333 + vec2<f32>(47.04f, 47.04f)))));
let _e340 = (*p)[0u];
let _e342 = (*p)[1u];
return fract((_e340 * _e342));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e329 = (*c);
let _e337 = (*c)[2u];
let _e341 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e329.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e341)) * _e337);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e331 = (*c_1);
let _e336 = (*c_1);
let _e342 = (*c_1)[2u];
let _e344 = (*c_1)[1u];
let _e347 = mix(vec4<f32>(_e331.z, _e331.y, -1f, 0.6666667f), vec4<f32>(_e336.y, _e336.z, 0f, -0.33333334f), vec4(step(_e342, _e344)));
q = _e347;
let _e350 = (*c_1)[0u];
let _e355 = (*c_1)[0u];
let _e360 = q[0u];
let _e361 = (*c_1)[0u];
r = mix(vec4<f32>(_e347.x, _e347.y, _e347.w, _e350), vec4<f32>(_e355, _e347.y, _e347.z, _e347.x), vec4(step(_e360, _e361)));
let _e366 = r[0u];
let _e368 = r[3u];
let _e370 = r[1u];
let _e372 = (_e366 - min(_e368, _e370));
let _e374 = r[2u];
let _e375 = r[3u];
let _e376 = r[1u];
let _e383 = r[0u];
let _e386 = r[0u];
return vec3<f32>(abs((_e374 + ((_e375 - _e376) / ((6f * _e372) + 0.000001f)))), (_e372 / (_e383 + 0.000001f)), _e386);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4714_: bool;
let _e333 = given.uCalm;
let _e334 = (_e333 <= 0f);
phi_4714_ = _e334;
if _e334 {
let _e336 = given.uPull;
phi_4714_ = (_e336 <= 0f);
}
let _e339 = phi_4714_;
if _e339 {
let _e340 = (*c_2);
return _e340;
}
let _e341 = (*c_2);
param = _e341;
let _e342 = gradeToHsv_f((&param));
h = _e342;
let _e344 = given.uArcMid;
let _e346 = given.uArcWide;
let _e348 = h[0u];
let _e356 = h[1u];
let _e359 = h[2u];
param_1 = vec3<f32>(fract((_e344 + (_e346 * sin((6.2831855f * (_e348 - 0.32f)))))), (_e356 * 0.9f), _e359);
let _e361 = gradeToRgb_f((&param_1));
let _e362 = (*c_2);
let _e364 = given.uPull;
(*c_2) = mix(_e362, _e361, vec3(_e364));
let _e367 = (*c_2);
let _e369 = (*c_2);
(*c_2) = mix(_e369, vec3(dot(_e367, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e333));
let _e373 = min(_e333, 0.5f);
let _e374 = (*c_2);
return ((_e374 * (1f - (0.2f * _e373))) + vec3((0.024f * _e373)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e330 = (*turn);
let _e331 = (_e330 * 6.2831855f);
let _e332 = cos(_e331);
let _e333 = (*c_3);
let _e335 = (*c_3);
let _e340 = (*c_3);
return (((_e333 * _e332) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e335) * sin(_e331))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e340)) * (1f - _e332)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e329 = (*c_4);
return dot(_e329, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5220_: f32;
var phi_5221_: vec3<f32>;
var phi_5222_: f32;
let _e333 = (*c_5);
let _e337 = given.uTouch[0u];
(*c_5) = (min(_e333, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e337)));
let _e341 = (*c_5);
let _e344 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e341, vec3((1f + (select(1.1f, 0.7f, (_e344 < 0f)) * _e344)))), vec3<f32>(0f, 0f, 0f));
let _e352 = (*c_5);
param_2 = _e352;
let _e353 = worldLight_f((&param_2));
let _e356 = given.uTouch[3u];
phi_5220_ = _e353;
if (_e356 > 0f) {
let _e358 = (*c_5);
(*c_5) = max((_e358 + vec3((_e356 * (1f - (2f * min(_e353, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e366 = (*c_5);
param_3 = _e366;
let _e367 = worldLight_f((&param_3));
phi_5220_ = _e367;
}
let _e369 = phi_5220_;
let _e371 = given.uToned;
if (_e371 > 0f) {
let _e373 = clamp(_e369, 0f, 1f);
if (_e373 < 0.5f) {
let _e377 = given.uTones[0i];
let _e380 = given.uTones[1i];
phi_5221_ = mix(_e377, _e380, vec3(smoothstep(0f, 0.5f, _e373)));
} else {
let _e386 = given.uTones[1i];
let _e389 = given.uTones[2i];
phi_5221_ = mix(_e386, _e389, vec3(smoothstep(0.5f, 1f, _e373)));
}
let _e394 = phi_5221_;
let _e395 = (*c_5);
(*c_5) = mix(_e395, _e394, vec3(_e371));
}
let _e398 = (*c_5);
param_4 = _e398;
let _e399 = worldLight_f((&param_4));
let _e401 = (*c_5);
let _e404 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e399), _e401, vec3((1f + (select(1.2f, 1f, (_e404 < 0f)) * _e404)))), vec3<f32>(0f, 0f, 0f));
let _e414 = given.uMist[3u];
if (_e414 > 0f) {
let _e417 = (*p_1)[1u];
let _e419 = clamp((0.5f + _e417), 0f, 1f);
let _e421 = given.uMistFrom;
if (_e421 < 0f) {
phi_5222_ = mix(1f, (1f - _e419), -(_e421));
} else {
phi_5222_ = mix(1f, _e419, _e421);
}
let _e428 = phi_5222_;
let _e429 = (*c_5);
let _e431 = given.uMist;
(*c_5) = mix(_e429, _e431.xyz, vec3(clamp((_e414 * mix(1f, (1.4f * _e428), abs(_e421))), 0f, 1f)));
}
let _e440 = (*c_5);
let _e442 = given.uEdge;
let _e443 = (*p_1);
return (_e440 * (1f - (_e442 * smoothstep(0.3f, 1.05f, length((_e443 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e329 = (*n);
return fract((sin((_e329 * 127.1f)) * 43758.547f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e334 = (*p_2);
let _e335 = floor(_e334);
let _e336 = (*p_2);
let _e337 = fract(_e336);
f = ((_e337 * _e337) * (vec2<f32>(3f, 3f) - (_e337 * 2f)));
param_5 = _e335;
let _e342 = hash21_f((&param_5));
param_6 = (_e335 + vec2<f32>(1f, 0f));
let _e344 = hash21_f((&param_6));
let _e346 = f[0u];
param_7 = (_e335 + vec2<f32>(0f, 1f));
let _e349 = hash21_f((&param_7));
param_8 = (_e335 + vec2<f32>(1f, 1f));
let _e351 = hash21_f((&param_8));
let _e352 = f[0u];
let _e355 = f[1u];
return mix(mix(_e342, _e344, _e346), mix(_e349, _e351, _e352), _e355);
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e329 = (*x);
let _e331 = (clamp(_e329, 0f, 1f) * 15f);
let _e333 = i32(floor(_e331));
let _e336 = given.uBands[_e333];
let _e341 = given.uBands[min((_e333 + 1i), 15i)];
return mix(_e336, _e341, fract(_e331));
}
fn ssOther_f(was: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, psi: ptr<function, f32>, face: ptr<function, vec2<f32>>, steep: ptr<function, f32>, n_1: ptr<function, f32>, s: ptr<function, vec2<f32>>, dye: ptr<function, vec3<f32>>, all_: ptr<function, f32>, far: ptr<function, f32>, shade: ptr<function, f32>, hole: ptr<function, f32>) -> vec3<f32> {
var param_9: f32;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var phi_4897_: vec3<f32>;
var phi_4896_: vec3<f32>;
var phi_4903_: vec3<f32>;
var phi_4898_: vec3<f32>;
var phi_4900_: vec3<f32>;
var phi_4899_: i32;
var local: vec3<f32>;
var phi_4905_: vec3<f32>;
var phi_4904_: vec3<f32>;
var phi_4912_: vec3<f32>;
var phi_4909_: vec3<f32>;
var phi_4913_: vec3<f32>;
var phi_4914_: vec3<f32>;
var phi_4915_: vec3<f32>;
var phi_4916_: vec3<f32>;
var local_1: vec3<f32>;
let _e354 = given.uOwn[2i];
let _e355 = max(_e354, 0f);
let _e357 = max(-(_e354), 0f);
let _e360 = given.uOwn[1i];
let _e361 = max(_e360, 0f);
let _e364 = given.uOwn[3i];
let _e365 = max(_e364, 0f);
let _e368 = given.uOwn[4i];
let _e369 = max(_e368, 0f);
let _e371 = max(-(_e368), 0f);
let _e372 = (*psi);
let _e373 = (*n_1);
let _e374 = (_e372 * _e373);
let _e375 = floor(_e374);
let _e376 = (_e374 - _e375);
let _e377 = (*n_1);
let _e378 = (*steep);
let _e380 = ssPx;
let _e382 = max(((_e377 * _e378) * _e380), 0.001f);
let _e383 = smoothstep(0.35f, 0.9f, _e382);
let _e384 = (*far);
let _e386 = (1.12f - (0.42f * _e384));
let _e389 = given.uKind[0i];
let _e390 = (*was);
let _e391 = (*psi);
let _e393 = ssWide;
param_9 = clamp((0.5f + ((0.5f * _e391) / _e393)), 0f, 1f);
let _e397 = band_f((&param_9));
let _e400 = (_e355 > 0f);
phi_4897_ = _e390;
phi_4896_ = vec3<f32>(0.04f, 0.04f, 0.04f);
if _e400 {
let _e403 = (*p_3);
param_10 = (_e403 * 70f);
let _e405 = noise_f((&param_10));
let _e409 = (*shade);
let _e411 = (((mix(vec3<f32>(0.95f, 0.925f, 0.87f), _e389, vec3<f32>(0.12f, 0.12f, 0.12f)) * _e386) * (0.97f + (0.05f * _e405))) * mix(0.72f, 1f, _e409));
let _e412 = (*dye);
let _e413 = (*dye);
let _e417 = (*all_);
let _e422 = vec3(_e355);
let _e425 = (*s)[1u];
let _e428 = (*dye);
let _e429 = (*all_);
let _e438 = (*s)[0u];
phi_4897_ = mix(_e390, mix((_e411 * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e428, vec3(clamp(_e429, 0f, 1f)))) * clamp((_e425 * 0.16f), 0f, 1f)))), mix(vec3<f32>(0.1f, 0.1f, 0.13f), (_e412 * mix(0.75f, 0.5f, dot(_e413, vec3<f32>(0.33f, 0.33f, 0.33f)))), vec3((clamp(_e417, 0f, 1f) * 0.9f))), vec3(clamp(((_e438 * 2f) * (0.72f + (0.75f * _e397))), 0f, 1f))), _e422);
phi_4896_ = mix(vec3<f32>(0.04f, 0.04f, 0.04f), _e411, _e422);
}
let _e446 = phi_4897_;
let _e448 = phi_4896_;
let _e449 = (_e357 > 0f);
phi_4903_ = _e446;
phi_4898_ = _e448;
if _e449 {
let _e452 = (*shade);
let _e457 = (*p_3);
param_11 = (_e457 * vec2<f32>(3f, 5f));
let _e459 = noise_f((&param_11));
let _e463 = vec3(_e357);
let _e464 = mix(_e448, ((_e389 * (0.28f + (((0.75f * _e386) * _e386) * mix(0.45f, 1f, _e452)))) * (0.9f + (0.2f * _e459))), _e463);
let _e467 = (*was);
phi_4903_ = mix(_e446, (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - min(_e464, vec3<f32>(1f, 1f, 1f))) * (vec3<f32>(1f, 1f, 1f) - min(_e467, vec3<f32>(1f, 1f, 1f))))), _e463);
phi_4898_ = _e464;
}
let _e474 = phi_4903_;
let _e476 = phi_4898_;
let _e479 = max(_e355, _e357);
let _e480 = vec3(_e479);
let _e482 = (*dye);
let _e483 = (*all_);
let _e487 = mix(mix(((_e389 * 0.75f) + vec3<f32>(0.06f, 0.06f, 0.06f)), _e476, _e480), _e482, vec3((0.55f * clamp(_e483, 0f, 1f))));
let _e488 = (_e361 > 0f);
phi_4905_ = _e474;
phi_4904_ = _e487;
if _e488 {
phi_4900_ = vec3<f32>(0f, 0f, 0f);
phi_4899_ = -1i;
loop {
let _e490 = phi_4900_;
let _e492 = phi_4899_;
local = _e490;
if (_e492 <= 1i) {
let _e494 = f32(_e492);
let _e496 = ((_e375 + _e494) + 388f);
let _e500 = (_e496 - (floor((_e496 / 97f)) * 97f));
param_12 = (_e500 + 11f);
let _e502 = hash11_f((&param_12));
param_13 = (_e500 + 29f);
let _e504 = hash11_f((&param_13));
let _e505 = (_e376 - _e494);
let _e506 = (-0.5f * _e382);
let _e507 = (0.5f * _e382);
let _e516 = given.uKind[i32((_e502 * 4.99f))];
let _e521 = (_e505 - 0.35f);
local_1 = (_e490 + (((_e516 * (0.62f + (0.6f * _e504))) * (smoothstep(_e506, _e507, _e505) - smoothstep(_e506, _e507, (_e505 - 1f)))) * mix(1f, (0.72f + (0.4f * clamp((1f - ((3f * _e521) * _e521)), 0f, 1f))), (1f - _e383))));
continue;
} else {
break;
}
continuing {
let _e878 = local_1;
phi_4900_ = _e878;
phi_4899_ = (_e492 + 1i);
}
}
let _e535 = given.uKind[1i];
let _e539 = given.uKind[2i];
let _e543 = given.uKind[3i];
let _e549 = local;
let _e550 = mix(_e549, ((((_e389 + _e535) + _e539) + _e543) * 0.22f), vec3(smoothstep(0.7f, 1.6f, _e382)));
let _e552 = (*dye);
let _e555 = (*all_);
let _e563 = (*shade);
let _e567 = (*s)[0u];
let _e571 = given.uLevel;
let _e575 = (((mix(_e550, ((_e550 * 0.4f) + (_e552 * 0.65f)), vec3((0.6f * clamp(_e555, 0f, 1f)))) * (0.75f + (0.35f * _e386))) * mix(0.5f, 1f, _e563)) * (1f + ((0.5f * min(_e567, 1f)) * (0.3f + _e571))));
let _e576 = vec3(_e361);
let _e582 = min(_e376, (1f - _e376));
phi_4905_ = mix(_e474, mix(_e575, (_e575 * (0.5f + (0.8f * _e355))), vec3(((0.35f * exp(((-(_e582) * _e582) * 160f))) * (1f - _e383)))), _e576);
phi_4904_ = mix(_e487, _e575, _e576);
}
let _e594 = phi_4905_;
let _e596 = phi_4904_;
let _e597 = (_e365 > 0f);
phi_4912_ = _e594;
if _e597 {
let _e598 = (*face);
let _e599 = (*face);
param_14 = ((_e375 - (floor((_e375 / 97f)) * 97f)) + 3f);
let _e609 = hash11_f((&param_14));
let _e610 = (6.2831855f * _e376);
let _e616 = ((-(sin(_e610)) * dot((_e598 / vec2(max(length(_e599), 0.0001f))), vec2<f32>(-0.78631836f, 0.6178216f))) * (1f - _e383));
let _e620 = mix((0.5f - (0.5f * cos(_e610))), 0.5f, _e383);
let _e621 = (*p_3);
param_15 = (_e621 * 190f);
let _e623 = noise_f((&param_15));
let _e625 = (*p_3);
param_16 = (_e625 * 83f);
let _e627 = noise_f((&param_16));
let _e631 = (1f - (0.45f * _e355));
let _e647 = (*shade);
let _e657 = given.uLevel;
let _e663 = (*s)[0u];
phi_4912_ = mix(_e594, (((((_e596 * ((((0.6f + (0.22f * _e355)) + ((0.42f * _e631) * _e616)) + ((0.28f * _e631) * _e620)) + (0.22f * (((_e623 * 0.6f) + (_e627 * 0.4f)) - 0.5f)))) * (0.85f + (0.25f * _e386))) * mix(0.5f, 1f, _e647)) + (((vec3<f32>(0.06f, 0.06f, 0.06f) + (_e596 * 0.25f)) * smoothstep(0.35f, 0.95f, _e616)) * ((0.6f + (0.6f * _e609)) + (0.6f * _e657)))) * (1f + (((0.5f * min(_e663, 1.5f)) * _e620) * (0.25f + (0.5f * _e657))))), vec3(_e365));
}
let _e675 = phi_4912_;
if _e400 {
phi_4909_ = mix(vec3<f32>(0.045f, 0.045f, 0.045f), _e476, vec3(_e355));
} else {
phi_4909_ = _e476;
}
let _e680 = phi_4909_;
let _e686 = given.uKind[1i];
let _e688 = (*p_3)[1u];
let _e697 = given.uOwn[7i];
let _e701 = mix((mix(vec3<f32>(0.045f, 0.045f, 0.045f), _e680, _e480) * mix(1f, 0.16f, _e479)), ((_e686 * (0.75f + (0.6f * clamp((0.5f + _e688), 0f, 1f)))) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((_e357 * max(_e697, 0f))));
phi_4913_ = _e701;
if _e488 {
let _e702 = ssN;
let _e705 = (*p_3);
param_17 = (_e705 * 14f);
let _e707 = noise_f((&param_17));
let _e710 = (length(_e702.xy) * (1f + (0.1f * _e707)));
let _e711 = (*n_1);
let _e717 = given.uKind[2i];
let _e730 = given.uLevel;
phi_4913_ = mix(_e701, ((mix(_e717, _e389, vec3(smoothstep(0.2f, 0.8f, abs(((fract((_e710 * (3f + (_e711 * 0.05f)))) * 2f) - 1f))))) * (0.25f + ((0.5f * _e710) * _e710))) * (0.8f + (0.5f * _e730))), vec3(_e361));
}
let _e737 = phi_4913_;
let _e738 = ssFlash;
let _e744 = given.uKind[4i];
let _e750 = (*hole);
let _e753 = mix(_e675, mix((_e744 + vec3<f32>(0.15f, 0.15f, 0.15f)), (_e744 * 0.7f), vec3(_e355)), vec3(((0.55f * (1f - exp((-0.8f * _e738)))) * _e750)));
phi_4914_ = _e753;
if (((_e597 || _e488) || _e400) || _e449) {
let _e757 = (*hole);
phi_4914_ = mix(_e737, _e753, vec3(_e757));
}
let _e761 = phi_4914_;
let _e763 = ssN[2u];
phi_4915_ = _e761;
if ((_e763 > 0f) && (_e369 > 0f)) {
let _e767 = ssN;
let _e769 = ssN;
let _e772 = min(dot(_e767.xy, _e769.xy), 1f);
let _e774 = sqrt((1f - _e772));
let _e775 = ssN;
let _e780 = dot(vec3<f32>(_e775.x, _e775.y, _e774), vec3<f32>(-0.5709368f, 0.589968f, 0.5709368f));
let _e781 = ssN;
let _e785 = (_e781.xy * (1f + (0.35f * _e772)));
let _e787 = ssSkin;
param_18 = ((_e785 * 3f) + (_e787.xy * 9f));
let _e791 = noise_f((&param_18));
param_19 = ((_e785 * 9f) + vec2<f32>(4f, 4f));
let _e795 = noise_f((&param_19));
param_20 = (_e785 * 30f);
let _e799 = noise_f((&param_20));
let _e802 = ssSkin;
let _e822 = given.uLevel;
let _e827 = ssN[2u];
phi_4915_ = mix(_e761, (((mix(vec3<f32>(0.34f, 0.33f, 0.33f), (_e802 * 0.75f), vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.65f + (0.7f * (((_e791 * 0.6f) + (_e795 * 0.25f)) + (_e799 * 0.15f))))) * ((0.1f + (1.15f * clamp((0.12f + (0.88f * _e780)), 0f, 1f))) + ((0.22f * (1f - _e774)) * _e479))) + vec3(((0.28f * pow(clamp(_e780, 0f, 1f), 24f)) * (0.5f + _e822)))), vec3((_e369 * _e827)));
}
let _e832 = phi_4915_;
phi_4916_ = _e832;
if (_e371 > 0f) {
let _e834 = ssN;
let _e836 = ssN;
let _e840 = clamp((1f - dot(_e834.xy, _e836.xy)), 0f, 1f);
let _e841 = ssSkin;
let _e849 = ssN[2u];
let _e853 = ssHalo;
let _e855 = ssN[2u];
let _e861 = (mix(_e832, ((_e841 * (0.5f + (0.55f * _e840))) + vec3(((0.35f * _e840) * _e840))), vec3((_e371 * _e849))) + (((_e853 * _e371) * (1f - _e855)) * (1f - (0.75f * _e355))));
let _e862 = ssHalo;
phi_4916_ = mix(_e861, (_e861 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + (_e862 * 0.6f)), vec3<f32>(0.6f, 0.6f, 0.6f))), vec3((_e371 * _e355)));
}
let _e871 = phi_4916_;
return _e871;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e329 = (*light);
(*light) = max(_e329, vec3<f32>(0f, 0f, 0f));
let _e331 = (*light);
let _e332 = (*light);
let _e336 = (*light);
(*light) = ((_e331 * (vec3<f32>(1f, 1f, 1f) + (_e332 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e336));
let _e339 = (*light);
return pow(_e339, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn ssLight_f(s_1: ptr<function, vec2<f32>>, haze: ptr<function, f32>, dye_1: ptr<function, vec3<f32>>, amount: ptr<function, f32>, lamp: ptr<function, f32>, far_1: ptr<function, f32>) -> vec3<f32> {
var phi_4895_: vec3<f32>;
let _e334 = (*far_1);
let _e337 = (*dye_1);
let _e339 = (*amount);
let _e343 = (*dye_1);
let _e344 = (*amount);
let _e347 = mix(vec3<f32>(0.42f, 0.56f, 0.8f), _e343, vec3((_e344 * 0.9f)));
let _e350 = given.uOwn[3i];
phi_4895_ = _e347;
if (_e350 < 0f) {
phi_4895_ = mix(_e347, ((_e347 * _e347) * 1.25f), vec3((-0.8f * _e350)));
}
let _e358 = phi_4895_;
let _e359 = (*lamp);
let _e361 = (*s_1)[0u];
let _e365 = (*s_1)[1u];
let _e368 = given.uSpace;
let _e371 = (*amount);
let _e376 = (*haze);
return (((((mix(mix(vec3<f32>(1f, 0.95f, 0.86f), vec3<f32>(0.8f, 0.88f, 1f), vec3(_e334)), (_e337 * 1.2f), vec3((_e339 * 0.8f))) * _e361) * 1.45f) + ((_e358 * _e365) * ((0.03f + (0.03f * _e368)) + (0.12f * _e371)))) + (_e358 * _e376)) * _e359);
}
fn ssFront_f(psi_1: ptr<function, f32>, n_2: ptr<function, f32>, T: ptr<function, f32>, from_: ptr<function, f32>, to: ptr<function, f32>) -> f32 {
var param_21: f32;
let _e334 = (*T);
let _e335 = (*psi_1);
let _e336 = (*n_2);
let _e338 = floor((_e335 * _e336));
param_21 = ((_e338 - (floor((_e338 / 89f)) * 89f)) + 7f);
let _e344 = hash11_f((&param_21));
let _e348 = (*from_);
let _e349 = (*to);
let _e351 = given.uHits;
let _e354 = ((_e334 + (0.06f * (_e344 - 0.5f))) - mix(_e348, _e349, (1f - _e351)));
let _e364 = given.uEnergy;
return (((_e351 * exp(((-(_e354) * _e354) * select(70f, 2600f, (_e354 > 0f))))) * 5f) * (0.6f + _e364));
}
fn ssShade_f(away: ptr<function, f32>, side: ptr<function, f32>, a: ptr<function, f32>) -> f32 {
let _e331 = (*away);
let _e333 = (0.11f * max(_e331, 0f));
let _e335 = (*a);
let _e336 = (*away);
let _e340 = (*side);
let _e341 = (*a);
let _e347 = (*away);
return (((0.6f * smoothstep(0f, _e335, _e336)) * (1f - smoothstep((-0.035f - _e333), (0.035f + _e333), (_e340 - (_e341 * 0.87f))))) * exp((-1.6f * max(_e347, 0f))));
}
fn ssSmoke_f(psi_2: ptr<function, f32>, steep_1: ptr<function, f32>, press: ptr<function, f32>, age: ptr<function, f32>, run: ptr<function, f32>, n_3: ptr<function, f32>) -> vec2<f32> {
var param_22: f32;
var param_23: vec2<f32>;
var phi_4892_: f32;
var phi_4893_: vec2<f32>;
var phi_4894_: vec2<f32>;
let _e336 = ssPx;
let _e337 = (*psi_2);
let _e338 = (*n_3);
let _e339 = (_e337 * _e338);
let _e340 = floor(_e339);
let _e342 = ((_e339 - _e340) - 0.5f);
let _e343 = abs(_e342);
let _e344 = (*steep_1);
let _e345 = max(_e344, 0.25f);
let _e349 = (_e340 - (floor((_e340 / 97f)) * 97f));
param_22 = (_e349 + 3f);
let _e351 = hash11_f((&param_22));
let _e352 = (0.4f * _e351);
let _e360 = given.uTravel;
let _e361 = (_e360 * 0.9f);
let _e367 = ((_e361 - (floor((_e361 / 6.2831855f)) * 6.2831855f)) + (_e351 * 40f));
let _e368 = (*run);
let _e372 = (*run);
let _e380 = smoothstep(0.3f, 1.9f, (sin(((_e368 * 11f) - _e367)) + sin((((_e372 * 18f) - (2f * _e367)) + (_e351 * 9f)))));
let _e382 = given.uTone;
let _e384 = (*age);
let _e392 = (((mix(0.0019f, 0.0011f, _e382) * (0.8f + (1.3f * _e384))) * ((0.8f + _e352) + (0.3f * _e380))) / _e345);
let _e395 = given.uOwn[0i];
phi_4892_ = _e392;
if (_e395 != 0f) {
phi_4892_ = (_e392 * exp2((-1.15f * _e395)));
}
let _e401 = phi_4892_;
let _e403 = max(_e401, (0.68f * _e336));
let _e404 = (*n_3);
let _e407 = (*n_3);
let _e411 = smoothstep(1.9f, 3.6f, (1f / ((_e407 * _e345) * _e336)));
let _e412 = (*age);
let _e414 = (*age);
let _e419 = ((_e343 / (_e404 * _e345)) - ((((0.0024f * _e412) * _e414) * (0.4f + _e351)) / _e345));
let _e429 = (*n_3);
let _e435 = (-(_e343) * _e343);
let _e436 = (*age);
let _e440 = mix(0.5f, exp((_e435 * mix(38f, 12f, _e436))), _e411);
let _e441 = (*press);
let _e444 = given.uLevel;
let _e451 = (_e441 * mix(0.85f, (((0.6f + _e352) + ((((0.5f * _e351) * _e351) * _e351) * _e351)) * (0.85f + ((0.6f * _e380) * (0.3f + (0.7f * _e444))))), _e411));
let _e452 = (*age);
let _e457 = (vec2<f32>((mix(min((((1.77f * _e401) * _e429) * _e345), 0.6f), (exp(((-(_e419) * _e419) / (_e403 * _e403))) * min((_e401 / _e403), 1f)), _e411) * (1f - (0.4f * _e452))), _e440) * _e451);
let _e460 = given.uOwn[1i];
phi_4893_ = _e457;
if (_e460 < 0f) {
let _e462 = (*run);
let _e463 = (*n_3);
let _e469 = ((((_e462 * _e463) * 0.42f) - (_e360 * 0.5f)) + (_e351 * 7f));
let _e470 = floor(_e469);
let _e472 = (fract(_e469) - 0.5f);
param_23 = vec2<f32>(_e349, (_e470 - (floor((_e470 / 211f)) * 211f)));
let _e478 = hash21_f((&param_23));
let _e481 = (0.16f + ((0.26f * _e478) * _e478));
let _e488 = (*n_3);
let _e491 = max(((_e488 * _e345) * _e336), 0.03f);
phi_4893_ = mix(_e457, (vec2<f32>(mix(0.08f, ((((1f - smoothstep((_e481 - _e491), (_e481 + _e491), length(vec2<f32>(_e342, ((select(1f, 0.5f, (_e472 < 0f)) * _e472) * 2.3809524f))))) * step(0.22f, _e478)) * ((0.5f + (0.9f * _e380)) + _e352)) * 0.85f), _e411), (0.3f * _e440)) * mix(1f, _e451, 0.3f)), vec2(-(_e460)));
}
let _e512 = phi_4893_;
let _e515 = given.uOwn[3i];
phi_4894_ = _e512;
if (_e515 < 0f) {
phi_4894_ = mix(_e512, (vec2<f32>(0f, (mix(0.6f, (exp((_e435 * 14f)) * ((0.5f + _e351) + (0.5f * _e380))), _e411) * 5f)) * _e451), vec2(-(_e515)));
}
let _e531 = phi_4894_;
return _e531;
}
fn ssMany_f(n_4: ptr<function, f32>) -> f32 {
var phi_4891_: f32;
let _e331 = given.uRes[1u];
let _e334 = (*n_4);
let _e335 = clamp(floor((_e331 * 0.16666667f)), 12f, _e334);
let _e338 = given.uOwn[0i];
if (_e338 == 0f) {
phi_4891_ = _e335;
} else {
phi_4891_ = (_e335 * exp2((1.25f * _e338)));
}
let _e344 = phi_4891_;
return _e344;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_346_: bool;
var phi_353_: bool;
var phi_360_: bool;
let _e330 = (*uv)[0u];
let _e331 = (_e330 < 0f);
phi_346_ = _e331;
if !(_e331) {
let _e333 = (*uv)[0u];
phi_346_ = (_e333 > 1f);
}
let _e336 = phi_346_;
phi_353_ = _e336;
if !(_e336) {
let _e339 = (*uv)[1u];
phi_353_ = (_e339 < 0f);
}
let _e342 = phi_353_;
phi_360_ = _e342;
if !(_e342) {
let _e345 = (*uv)[1u];
phi_360_ = (_e345 > 1f);
}
let _e348 = phi_360_;
if _e348 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e349 = (*uv);
let _e350 = textureSample(uMapT, uMapS, _e349);
return _e350;
}
fn ssDye_f(i: ptr<function, i32>) -> vec3<f32> {
var k: vec3<f32>;
let _e330 = (*i);
let _e333 = given.uKind[_e330];
k = _e333;
let _e335 = k[0u];
let _e337 = k[1u];
let _e339 = k[2u];
let _e344 = (_e333 / vec3(max(max(_e335, max(_e337, _e339)), 0.05f)));
k = _e344;
return mix(vec3(dot(_e344, vec3<f32>(0.3f, 0.55f, 0.15f))), _e344, vec3<f32>(0.85f, 0.85f, 0.85f));
}
fn ssAcross_f(psi_3: ptr<function, f32>, wide: ptr<function, f32>, dye_2: ptr<function, vec3<f32>>, all_1: ptr<function, f32>) {
var param_24: i32;
var param_25: i32;
var param_26: vec2<f32>;
let _e335 = (*psi_3);
let _e337 = (*wide);
let _e341 = (clamp((0.5f + ((0.5f * _e335) / _e337)), 0f, 1f) * 5f);
let _e342 = floor(_e341);
param_24 = i32(min(_e342, 4f));
let _e347 = ssDye_f((&param_24));
param_25 = i32(min((_e342 + 1f), 4f));
let _e351 = ssDye_f((&param_25));
let _e354 = (*psi_3);
let _e356 = (*wide);
param_26 = vec2<f32>(clamp((0.5f + ((0.5f * _e354) / _e356)), 0f, 1f), 0.5f);
let _e361 = piece_f((&param_26));
let _e365 = (*dye_2);
let _e369 = given.uOwn[7i];
let _e370 = -(_e369);
(*dye_2) = mix(_e365, (mix(_e347, _e351, vec3(smoothstep(0.35f, 0.65f, fract(_e341)))) * (0.6f + (0.4f * _e361.w))), vec3(_e370));
let _e373 = (*all_1);
(*all_1) = mix(_e373, 1f, _e370);
return;
}
fn outerOf_f(a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> mat2x2<f32> {
let _e330 = (*a_1);
let _e332 = (*b)[0u];
let _e333 = (_e330 * _e332);
let _e334 = (*a_1);
let _e336 = (*b)[1u];
let _e337 = (_e334 * _e336);
return mat2x2<f32>(_e333, _e337);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e329 = (*a_2);
let _e330 = cos(_e329);
let _e331 = (*a_2);
let _e332 = sin(_e331);
return mat2x2<f32>(vec2<f32>(_e330, -(_e332)), vec2<f32>(_e332, _e330));
}
fn ssKind_f(i_1: ptr<function, i32>) -> f32 {
var phi_4887_: f32;
var phi_4888_: f32;
var phi_4889_: f32;
var phi_4890_: f32;
let _e329 = (*i_1);
if (_e329 == 0i) {
let _e332 = given.uDrone;
phi_4890_ = _e332;
} else {
let _e333 = (*i_1);
if (_e333 == 1i) {
let _e336 = given.uPad;
phi_4889_ = _e336;
} else {
let _e337 = (*i_1);
if (_e337 == 2i) {
let _e340 = given.uTexture;
phi_4888_ = _e340;
} else {
let _e341 = (*i_1);
if (_e341 == 3i) {
let _e344 = given.uPhrase;
phi_4887_ = _e344;
} else {
let _e346 = given.uHits;
phi_4887_ = ((4f * _e346) * (1f - _e346));
}
let _e351 = phi_4887_;
phi_4888_ = _e351;
}
let _e353 = phi_4888_;
phi_4889_ = _e353;
}
let _e355 = phi_4889_;
phi_4890_ = _e355;
}
let _e357 = phi_4890_;
return _e357;
}
fn ssWake_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var c_6: vec2<f32>;
var q_1: vec2<f32>;
var param_27: i32;
var param_28: f32;
var to_1: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: i32;
var d: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var m: vec2<f32>;
var to_2: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: i32;
var param_65: i32;
var face_1: vec2<f32>;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec3<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var phi_5153_: f32;
var phi_5154_: f32;
var phi_5155_: vec2<f32>;
var phi_5164_: f32;
var phi_5159_: mat2x2<f32>;
var phi_5158_: vec3<f32>;
var phi_5157_: f32;
var phi_5156_: i32;
var phi_5204_: f32;
var phi_5207_: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: mat2x2<f32>;
var local_5: f32;
var phi_5174_: vec3<f32>;
var phi_5170_: f32;
var phi_5160_: f32;
var local_6: f32;
var phi_5165_: f32;
var local_7: f32;
var phi_4006_: bool;
var phi_4013_: bool;
var phi_4020_: bool;
var phi_5175_: f32;
var phi_5203_: vec3<f32>;
var local_8: f32;
var local_9: mat2x2<f32>;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: f32;
let _e387 = ssWide;
let _e388 = (_e387 < 0.5f);
if _e388 {
let _e390 = (*p_4)[1u];
let _e393 = (*p_4)[0u];
(*p_4) = vec2<f32>(-(_e390), _e393);
}
let _e396 = given.uCue;
let _e399 = ((4f * _e396) * (1f - _e396));
let _e403 = given.uOwn[5i];
let _e404 = (_e403 > 0f);
if _e404 {
phi_5153_ = (1f + (0.75f * _e403));
} else {
phi_5153_ = (1f + (0.45f * _e403));
}
let _e410 = phi_5153_;
let _e411 = (select(1f, 0.6f, _e388) * _e410);
if _e388 {
phi_5154_ = 0.5f;
} else {
let _e412 = ssWide;
phi_5154_ = min(_e412, 0.9f);
}
let _e415 = phi_5154_;
let _e417 = given.uLevel;
let _e420 = ((0.085f + (0.045f * _e417)) * _e411);
c_6 = vec2<f32>(select(-0.5f, -0.3f, _e388), select(0.07f, 0.02f, _e388));
if (_e403 != 0f) {
let _e425 = c_6;
if _e404 {
phi_5155_ = vec2<f32>(select(-0.42f, -0.3f, _e388), -0.06f);
} else {
phi_5155_ = vec2<f32>(select(-0.68f, -0.4f, _e388), 0.1f);
}
let _e431 = phi_5155_;
c_6 = mix(_e425, _e431, vec2(abs(_e403)));
}
let _e436 = given.uTime;
let _e444 = c_6[1u];
c_6[1u] = (_e444 + ((0.012f * sin((_e436 * 0.05f))) - ((0.13f * _e399) * _e411)));
let _e446 = (*p_4);
q_1 = _e446;
let _e447 = (0.27f * _e411);
let _e449 = given.uTravel;
let _e451 = ((_e449 * 0.035f) / _e447);
phi_5164_ = 0f;
phi_5159_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_5158_ = vec3<f32>(0f, 0f, 0f);
phi_5157_ = 0f;
phi_5156_ = 5i;
loop {
let _e454 = phi_5164_;
let _e456 = phi_5159_;
let _e458 = phi_5158_;
let _e460 = phi_5157_;
let _e462 = phi_5156_;
local_2 = _e460;
local_3 = _e458;
local_4 = _e456;
local_5 = _e460;
local_12 = _e460;
local_6 = _e454;
local_7 = _e454;
if (_e462 >= 0i) {
let _e465 = (floor(_e451) - f32(_e462));
let _e466 = (_e451 - _e465);
let _e467 = (_e466 * _e447);
let _e473 = (((_e465 - (floor((_e465 / 2f)) * 2f)) * 2f) - 1f);
let _e479 = i32(((_e465 - (floor((_e465 / 5f)) * 5f)) + 0.5f));
param_27 = _e479;
let _e480 = ssKind_f((&param_27));
let _e481 = (_e467 / _e411);
let _e485 = (smoothstep(0.14f, 0.5f, _e481) * (1f - smoothstep(5f, 5.9f, _e466)));
let _e486 = smoothstep(0.4f, 1.4f, _e481);
let _e488 = c_6[0u];
let _e492 = c_6[1u];
let _e505 = vec2<f32>(((_e488 + (_e420 * 0.6f)) + _e467), ((_e492 * (1f - (0.6f * _e486))) - (((_e473 * (0.06f + (0.03f * _e486))) * _e411) * (1f + ((2f * _e420) / _e411)))));
let _e506 = q_1;
let _e507 = (_e506 - _e505);
let _e513 = (((0.1f + (0.04f * _e486)) * _e411) * (1f + (0.22f * _e480)));
let _e515 = (_e513 * _e513);
let _e516 = (dot(_e507, _e507) / _e515);
let _e518 = exp(-(_e516));
let _e525 = given.uOwn[6i];
if (_e525 > 0f) {
phi_5204_ = (1f + (0.9f * _e525));
} else {
phi_5204_ = (1f + (0.82f * _e525));
}
let _e532 = phi_5204_;
let _e533 = (((_e473 * _e485) * (3.2f + (2.4f * _e480))) * _e532);
let _e535 = exp((-2.6f * _e516));
let _e536 = (0.4f * _e518);
param_28 = (_e533 * (_e536 + (0.9f * _e535)));
let _e547 = rot_f((&param_28));
let _e548 = (_e547 * _e507);
to_1 = _e548;
let _e550 = to_1[1u];
let _e552 = to_1[0u];
param_29 = vec2<f32>(_e550, -(_e552));
param_30 = ((((_e507 * -2f) * _e533) * (_e536 + (2.34f * _e535))) / vec2(_e515));
let _e555 = outerOf_f((&param_29), (&param_30));
q_1 = (_e505 + _e548);
local_8 = (_e454 + (_e485 * _e518));
local_9 = (mat2x2<f32>((_e547[0] + _e555[0]), (_e547[1] + _e555[1])) * _e456);
phi_5207_ = _e480;
if (_e479 == 4i) {
let _e569 = given.uHits;
phi_5207_ = _e569;
}
let _e571 = phi_5207_;
let _e578 = (((_e518 * _e485) * (0.12f + (1.3f * _e571))) * (1f - (0.4f * _e486)));
param_31 = _e479;
let _e579 = ssDye_f((&param_31));
local_10 = (_e458 + (_e579 * _e578));
local_11 = (_e460 + _e578);
continue;
} else {
break;
}
continuing {
let _e923 = local_8;
phi_5164_ = _e923;
let _e926 = local_9;
phi_5159_ = _e926;
let _e929 = local_10;
phi_5158_ = _e929;
let _e932 = local_11;
phi_5157_ = _e932;
phi_5156_ = (_e462 - 1i);
}
}
let _e585 = local_2;
let _e589 = local_3;
let _e590 = (_e589 / vec3(max(_e585, 0.001f)));
let _e591 = q_1;
let _e592 = c_6;
d = (_e591 - _e592);
let _e595 = d[0u];
let _e598 = d[0u];
let _e600 = select(1f, 0.45f, (_e598 > 0f));
let _e601 = d[0u];
d[0u] = (_e601 * _e600);
let _e603 = d;
let _e605 = max(dot(_e603, _e603), 0.0001f);
let _e607 = ((_e420 * _e420) / _e605);
let _e608 = (0.05f * _e399);
let _e610 = given.uLow;
let _e611 = (0.2f + _e610);
let _e614 = q_1[0u];
let _e617 = ((_e614 * 4f) - (_e436 * 0.2f));
let _e619 = d[1u];
let _e620 = (1f - _e607);
let _e628 = (((_e619 * _e620) + ((_e399 * 0.025f) * log(_e605))) + ((0.008f * _e611) * sin(_e617)));
let _e629 = d[1u];
let _e633 = d[0u];
let _e641 = d[1u];
let _e645 = d[1u];
let _e651 = local_4;
let _e652 = (vec2<f32>((((((((2f * _e629) * _e607) + _e608) * _e633) / _e605) * _e600) + ((_e611 * 0.032f) * cos(_e617))), (_e620 + (((((2f * _e641) * _e607) + _e608) * _e645) / _e605))) * _e651);
let _e653 = length(_e652);
let _e654 = (_e628 / _e420);
let _e655 = q_1[0u];
let _e657 = d[0u];
let _e668 = (((_e655 - ((0.9f * _e607) * _e657)) + (((0.5f * _e420) / (0.2f + (_e654 * _e654))) * smoothstep(-0.2f, 1f, (_e595 / _e420)))) + ((0.45f * _e628) * _e628));
let _e670 = c_6[0u];
let _e671 = c_6[0u];
let _e675 = (*p_4)[0u];
let _e676 = smoothstep(_e670, (_e671 + (1.5f * _e411)), _e675);
let _e678 = given.uKeys;
let _e681 = q_1[0u];
let _e683 = (_e436 * 2.1f);
let _e691 = (_e628 + (((0.003f * _e678) * _e676) * sin(((_e681 * 34f) - (_e683 - (floor((_e683 / 6.2831855f)) * 6.2831855f))))));
let _e694 = smoothstep(0.98f, 1.2f, (sqrt(_e605) / _e420));
let _e698 = given.uOwn[7i];
phi_5174_ = _e590;
let _e943 = local_12;
phi_5170_ = _e943;
if (_e698 < 0f) {
param_32 = _e691;
param_33 = 0.5f;
param_34 = _e590;
let _e701 = local_5;
param_35 = _e701;
ssAcross_f((&param_32), (&param_33), (&param_34), (&param_35));
let _e702 = param_34;
let _e703 = param_35;
phi_5174_ = _e702;
phi_5170_ = _e703;
}
let _e705 = phi_5174_;
let _e707 = phi_5170_;
if (_e698 > 0f) {
let _e709 = ssPx;
let _e710 = fwidth(_e691);
ssPx = max(_e709, ((0.7f * _e710) / max(_e653, 0.25f)));
}
param_36 = 36f;
let _e715 = ssMany_f((&param_36));
let _e721 = ((_e715 / _e411) * (1f - (0.3f * max(-(_e403), 0f))));
param_37 = _e691;
param_38 = _e653;
param_39 = ((pow(clamp(_e653, 0.3f, 2.2f), 0.8f) * _e694) * (1f - (0.2f * _e676)));
param_40 = _e676;
param_41 = _e668;
param_42 = _e721;
let _e728 = ssSmoke_f((&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
let _e729 = (*p_4);
let _e730 = c_6;
let _e734 = smoothstep(0f, 0.009f, (length((_e729 - _e730)) - _e420));
if _e388 {
let _e735 = ssWide;
phi_5160_ = (2f * _e735);
} else {
phi_5160_ = 1f;
}
let _e738 = phi_5160_;
param_43 = clamp((0.5f + (_e691 / _e738)), 0f, 1f);
let _e742 = band_f((&param_43));
let _e744 = vec2<f32>((0.1f * _e415), 0.72f);
let _e745 = (*p_4);
let _e750 = clamp((length((_e745 - _e744)) / (0.75f + _e415)), 0f, 1f);
let _e751 = (*p_4);
let _e752 = c_6;
let _e753 = (_e751 - _e752);
m = _e753;
let _e755 = normalize((_e752 - _e744));
to_2 = _e755;
let _e758 = to_2[0u];
let _e760 = m[1u];
let _e763 = to_2[1u];
let _e765 = m[0u];
param_44 = dot(_e753, _e755);
param_45 = abs(((_e758 * _e760) - (_e763 * _e765)));
param_46 = _e420;
let _e769 = ssShade_f((&param_44), (&param_45), (&param_46));
let _e770 = (1f - _e769);
let _e773 = given.uEnergy;
let _e785 = (((_e770 * (0.8f + ((0.75f * _e742) * (0.5f + _e773)))) * (1.75f - (1.7f * _e750))) * (1f - (0.35f * smoothstep(0.15f, 0.45f, abs(_e691)))));
let _e788 = given.uOwn[3i];
phi_5165_ = _e785;
if (_e788 < 0f) {
let _e792 = given.uHits;
let _e795 = local_6;
phi_5165_ = (_e785 * (1f - (((0.9f * _e788) * _e792) * clamp(_e795, 0f, 1f))));
}
let _e801 = phi_5165_;
let _e802 = (0.17f - _e415);
param_47 = _e691;
param_48 = _e721;
param_49 = _e668;
param_50 = _e802;
param_51 = 1.1f;
let _e803 = ssFront_f((&param_47), (&param_48), (&param_49), (&param_50), (&param_51));
let _e817 = given.uMic;
let _e821 = local_7;
let _e827 = (*p_4)[0u];
let _e828 = c_6[0u];
param_52 = _e728;
param_53 = (((0.004f + (0.03f * _e817)) + ((0.02f * clamp(_e821, 0f, 1f)) * _e676)) + ((0.011f * (1f - _e694)) * exp(((-0.9f * max(((_e827 - _e828) - _e420), 0f)) / _e420))));
param_54 = _e705;
param_55 = clamp(_e707, 0f, 1f);
param_56 = (_e801 * ((1f + _e803) + (((2f * _e396) * exp(((-(_e654) * _e654) * 0.5f))) * (1f - (0.7f * _e676)))));
param_57 = _e750;
let _e838 = ssLight_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56), (&param_57));
param_58 = ((_e838 * _e734) + vec3<f32>(0.0011f, 0.0012f, 0.0015f));
let _e841 = screenOf_f((&param_58));
let _e844 = given.uOwn[1i];
let _e845 = (_e844 > 0f);
phi_4006_ = _e845;
if !(_e845) {
let _e849 = given.uOwn[2i];
phi_4006_ = (_e849 != 0f);
}
let _e852 = phi_4006_;
phi_4013_ = _e852;
if !(_e852) {
phi_4013_ = (_e788 > 0f);
}
let _e856 = phi_4013_;
phi_4020_ = _e856;
if !(_e856) {
let _e860 = given.uOwn[4i];
phi_4020_ = (_e860 != 0f);
}
let _e863 = phi_4020_;
phi_5203_ = _e841;
if _e863 {
param_59 = _e691;
param_60 = _e721;
param_61 = _e668;
param_62 = _e802;
param_63 = 1.1f;
let _e864 = ssFront_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
ssFlash = _e864;
let _e866 = (length(_e753) - _e420);
let _e868 = (_e753 / vec2(_e420));
ssN = vec3<f32>(_e868.x, _e868.y, (1f - smoothstep(-0.004f, 0.004f, _e866)));
if _e388 {
let _e875 = ssN[1u];
let _e877 = ssN[0u];
let _e878 = -(_e877);
ssN[0u] = _e875;
ssN[1u] = _e878;
}
param_64 = 0i;
let _e880 = ssDye_f((&param_64));
param_65 = 1i;
let _e881 = ssDye_f((&param_65));
let _e887 = mix(_e880, _e881, vec3((0.5f + (0.5f * sin((_e436 * 0.06f))))));
let _e890 = given.uOwn[4i];
if (_e890 < 0f) {
phi_5175_ = (0.5f + (0.6f * _e417));
} else {
phi_5175_ = 1f;
}
let _e895 = phi_5175_;
ssSkin = (_e887 * _e895);
ssHalo = ((_e887 * (0.2f + (0.6f * _e417))) * exp((-(max(_e866, 0f)) / ((0.4f * _e420) + 0.05f))));
face_1 = _e652;
if _e388 {
let _e908 = face_1[1u];
let _e910 = face_1[0u];
face_1 = vec2<f32>(_e908, -(_e910));
}
param_66 = _e841;
let _e913 = (*p_4);
param_67 = _e913;
param_68 = _e691;
let _e914 = face_1;
param_69 = _e914;
param_70 = _e653;
param_71 = _e721;
param_72 = _e728;
param_73 = _e705;
param_74 = _e707;
param_75 = _e750;
param_76 = _e770;
param_77 = _e734;
let _e915 = ssOther_f((&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
phi_5203_ = _e915;
}
let _e917 = phi_5203_;
return _e917;
}
fn ssMul_f(a_3: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e331 = (*a_3)[0u];
let _e333 = (*b_1)[0u];
let _e336 = (*a_3)[1u];
let _e338 = (*b_1)[1u];
let _e341 = (*a_3)[0u];
let _e342 = (*b_1)[1u];
let _e344 = (*a_3)[1u];
let _e345 = (*b_1)[0u];
return vec2<f32>(((_e331 * _e333) - (_e336 * _e338)), ((_e341 * _e342) + (_e344 * _e345)));
}
fn ssInv_f(d_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e330 = (*d_1)[0u];
let _e332 = (*d_1)[1u];
let _e335 = (*d_1);
let _e336 = (*d_1);
return (vec2<f32>(_e330, -(_e332)) / vec2(max(dot(_e335, _e336), 0.00001f)));
}
fn ssBodies_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var z: vec2<f32>;
var c_7: array<vec2<f32>, 5>;
var param_78: i32;
var a_4: array<f32, 5>;
var W: vec2<f32>;
var mid: array<f32, 5>;
var q_2: vec2<f32>;
var param_79: vec2<f32>;
var q2_: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var m_1: array<vec2<f32>, 5>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var d_2: vec2<f32>;
var q_3: vec2<f32>;
var param_84: vec2<f32>;
var f_1: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: i32;
var param_91: i32;
var param_92: i32;
var to_3: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var d_3: vec2<f32>;
var param_96: i32;
var param_97: i32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var phi_4917_: i32;
var phi_5047_: f32;
var phi_5048_: f32;
var phi_5049_: f32;
var phi_5053_: f32;
var phi_5054_: f32;
var phi_5055_: f32;
var phi_5061_: f32;
var phi_5062_: f32;
var phi_5063_: f32;
var phi_4918_: i32;
var phi_5045_: vec2<f32>;
var phi_5043_: i32;
var phi_5152_: vec2<f32>;
var local_13: vec2<f32>;
var phi_4949_: f32;
var phi_4933_: f32;
var phi_4929_: vec2<f32>;
var phi_4968_: f32;
var phi_4955_: f32;
var phi_4948_: f32;
var phi_4932_: f32;
var phi_4919_: i32;
var phi_5016_: f32;
var phi_5109_: f32;
var phi_5018_: f32;
var phi_2671_: bool;
var phi_5021_: f32;
var phi_5022_: f32;
var phi_4959_: f32;
var phi_4942_: f32;
var phi_4925_: f32;
var phi_4923_: vec3<f32>;
var phi_4921_: f32;
var phi_4920_: i32;
var local_14: f32;
var phi_5007_: f32;
var phi_5147_: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var phi_4972_: vec3<f32>;
var phi_4970_: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var phi_4975_: f32;
var phi_3154_: bool;
var phi_3161_: bool;
var phi_3168_: bool;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var phi_5003_: vec3<f32>;
var local_32: vec2<f32>;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: vec3<f32>;
var local_41: f32;
var local_42: f32;
let _e406 = (*p_5)[1u];
let _e409 = (*p_5)[0u];
z = vec2<f32>(-(_e406), _e409);
let _e411 = ssWide;
let _e412 = smoothstep(0.3f, 0.8f, _e411);
let _e414 = given.uCue;
let _e417 = ((4f * _e414) * (1f - _e414));
let _e418 = vec2(_e412);
c_7[0i] = mix(vec2<f32>(0.16f, -0.12f), vec2<f32>(0.13f, -0.4f), _e418);
c_7[1i] = mix(vec2<f32>(-0.14f, 0.12f), vec2<f32>(-0.13f, 0.33f), _e418);
c_7[2i] = mix(vec2<f32>(-0.33f, -0.1f), vec2<f32>(-0.22f, -0.06f), _e418);
c_7[3i] = mix(vec2<f32>(0.33f, 0.14f), vec2<f32>(0.2f, 0.62f), _e418);
c_7[4i] = mix(vec2<f32>(-0.08f, -0.2f), vec2<f32>(-0.17f, -0.7f), _e418);
phi_4917_ = 0i;
loop {
let _e430 = phi_4917_;
if (_e430 < 5i) {
let _e432 = f32(_e430);
param_78 = _e430;
let _e433 = ssKind_f((&param_78));
let _e434 = (_e430 == 0i);
if _e434 {
phi_5049_ = 0.074f;
} else {
if (_e430 == 1i) {
phi_5048_ = 0.052f;
} else {
if (_e430 == 2i) {
phi_5047_ = 0.028f;
} else {
phi_5047_ = select(0.024f, 0.04f, (_e430 == 3i));
}
let _e440 = phi_5047_;
phi_5048_ = _e440;
}
let _e442 = phi_5048_;
phi_5049_ = _e442;
}
let _e444 = phi_5049_;
if _e434 {
phi_5055_ = 0.095f;
} else {
if (_e430 == 1i) {
phi_5054_ = 0.075f;
} else {
if (_e430 == 2i) {
phi_5053_ = 0.045f;
} else {
phi_5053_ = select(0.02f, 0.055f, (_e430 == 3i));
}
let _e450 = phi_5053_;
phi_5054_ = _e450;
}
let _e452 = phi_5054_;
phi_5055_ = _e452;
}
let _e454 = phi_5055_;
let _e457 = mix(0.62f, 1f, _e412);
a_4[_e430] = ((_e444 + (_e454 * _e433)) * _e457);
let _e461 = given.uTime;
let _e463 = (_e432 * 2.4f);
let _e473 = c_7[_e430];
c_7[_e430] = (_e473 + (vec2<f32>(sin(((_e461 * 0.031f) + _e463)), sin(((_e461 * 0.043f) + (_e432 * 1.7f)))) * 0.02f));
let _e477 = given.uOwn[5i];
if (_e477 > 0f) {
if (_e430 == 1i) {
let _e480 = c_7[_e430];
c_7[_e430] = mix(_e480, vec2<f32>(0f, (0.04f * sin((_e461 * 0.04f)))), vec2(_e477));
let _e487 = a_4[_e430];
let _e489 = given.uLevel;
a_4[_e430] = mix(_e487, ((0.2f + (0.05f * _e489)) * _e457), _e477);
} else {
let _e494 = a_4[_e430];
a_4[_e430] = max((_e494 * (1f - _e477)), 0.004f);
}
}
if (_e477 < 0f) {
let _e499 = c_7[_e430];
if _e434 {
phi_5063_ = 1f;
} else {
if (_e430 == 1i) {
phi_5062_ = 3f;
} else {
if (_e430 == 2i) {
phi_5061_ = 2f;
} else {
phi_5061_ = select(0f, 4f, (_e430 == 3i));
}
let _e514 = phi_5061_;
phi_5062_ = _e514;
}
let _e516 = phi_5062_;
phi_5063_ = _e516;
}
let _e518 = phi_5063_;
let _e521 = ssWide;
let _e525 = -(_e477);
c_7[_e430] = mix(_e499, vec2<f32>(((0.02f + (0.07f * sin((_e463 + 0.5f)))) + (0.01f * sin(((_e461 * 0.05f) + _e432)))), (((_e518 - 2f) * 0.34f) * min(_e521, 0.9f))), vec2(_e525));
let _e528 = a_4[_e430];
a_4[_e430] = mix(_e528, ((0.034f + (0.03f * _e433)) * _e457), _e525);
}
if (_e430 == 1i) {
let _e543 = c_7[_e430][1u];
c_7[_e430][1u] = (_e543 - (((0.2f * _e417) * mix(0.5f, 1f, _e412)) * (1f - (0.6f * max(_e477, 0f)))));
}
continue;
} else {
break;
}
continuing {
phi_4917_ = (_e430 + 1i);
}
}
let _e547 = given.uLow;
let _e549 = (0.012f + (0.05f * _e547));
let _e551 = given.uTime;
let _e552 = (_e551 * 0.21f);
let _e557 = ((0.06f * sin((_e551 * 0.05f))) * (0.3f + _e547));
let _e559 = z[1u];
let _e561 = z[0u];
let _e564 = (_e549 * 0.4f);
let _e565 = z[0u];
let _e571 = z[0u];
let _e572 = -(_e557);
let _e573 = (_e549 * 1.24f);
let _e574 = z[0u];
W = vec2<f32>(1f, (_e572 + (_e573 * cos(((3.1f * _e574) - _e552)))));
phi_4918_ = 0i;
loop {
let _e582 = phi_4918_;
if (_e582 < 5i) {
let _e586 = c_7[_e582][0u];
let _e595 = c_7[_e582][1u];
let _e596 = c_7[_e582][0u];
let _e599 = c_7[_e582][0u];
mid[_e582] = ((_e595 - (_e557 * _e596)) + (_e564 * sin(((3.1f * _e599) - _e552))));
phi_5045_ = vec2<f32>(1f, (_e557 - (_e573 * cos(((3.1f * _e586) - _e552)))));
phi_5043_ = 0i;
loop {
let _e607 = phi_5045_;
let _e609 = phi_5043_;
local_13 = _e607;
if (_e609 < 5i) {
phi_5152_ = _e607;
if (_e609 != _e582) {
let _e613 = c_7[_e582];
let _e615 = c_7[_e609];
param_79 = (_e613 - _e615);
let _e617 = ssInv_f((&param_79));
q_2 = _e617;
param_80 = _e617;
param_81 = _e617;
let _e618 = ssMul_f((&param_80), (&param_81));
q2_ = _e618;
let _e620 = a_4[_e609];
let _e621 = a_4[_e609];
let _e624 = q2_[0u];
let _e627 = q2_[1u];
let _e631 = a_4[_e609];
let _e632 = a_4[_e609];
let _e635 = q_2[1u];
let _e637 = mid[_e582];
mid[_e582] = (_e637 + ((_e631 * _e632) * _e635));
phi_5152_ = (_e607 + (vec2<f32>(-(_e624), _e627) * (_e620 * _e621)));
}
let _e640 = phi_5152_;
local_32 = _e640;
continue;
} else {
break;
}
continuing {
let _e1140 = local_32;
phi_5045_ = _e1140;
phi_5043_ = (_e609 + 1i);
}
}
let _e643 = a_4[_e582];
let _e644 = a_4[_e582];
let _e647 = local_13;
m_1[_e582] = (_e647 * (_e643 * _e644));
continue;
} else {
break;
}
continuing {
phi_4918_ = (_e582 + 1i);
}
}
let _e651 = ssWide;
let _e653 = vec2<f32>(-0.34f, (-0.5f - _e651));
let _e656 = given.uOwn[6i];
let _e657 = (_e656 < 0f);
phi_4949_ = _e571;
phi_4933_ = ((_e559 - (_e557 * _e561)) + (_e564 * sin(((3.1f * _e565) - _e552))));
phi_4929_ = vec2<f32>(1f, 0f);
if _e657 {
let _e658 = (-0.7f * _e656);
let _e659 = z;
let _e660 = (vec2<f32>(0.35f, 0.1f) + _e659);
param_82 = _e660;
param_83 = _e660;
let _e661 = ssMul_f((&param_82), (&param_83));
let _e665 = z;
z = (_e665 + ((_e661 * _e658) - (vec2<f32>(0.16f, 0.11f) * _e658)));
let _e670 = z[1u];
let _e671 = z[0u];
let _e674 = z[0u];
let _e680 = z[0u];
let _e681 = z[0u];
W = vec2<f32>(1f, (_e572 + (_e573 * cos(((3.1f * _e681) - _e552)))));
phi_4949_ = _e680;
phi_4933_ = ((_e670 - (_e557 * _e671)) + (_e564 * sin(((3.1f * _e674) - _e552))));
phi_4929_ = (vec2<f32>(1f, 0f) + (_e660 * (_e656 * -1.4f)));
}
let _e689 = phi_4949_;
let _e691 = phi_4933_;
let _e693 = phi_4929_;
phi_4968_ = 1f;
phi_4955_ = 1f;
phi_4948_ = _e689;
phi_4932_ = _e691;
phi_4919_ = 0i;
loop {
let _e695 = phi_4968_;
let _e697 = phi_4955_;
let _e699 = phi_4948_;
let _e701 = phi_4932_;
let _e703 = phi_4919_;
local_14 = _e701;
local_18 = _e701;
local_20 = _e701;
local_21 = _e701;
local_22 = _e701;
local_24 = _e699;
local_25 = _e697;
local_28 = _e695;
local_30 = _e697;
local_31 = _e695;
if (_e703 < 5i) {
let _e705 = z;
let _e707 = c_7[_e703];
let _e708 = (_e705 - _e707);
d_2 = _e708;
param_84 = _e708;
let _e709 = ssInv_f((&param_84));
q_3 = _e709;
let _e711 = m_1[_e703];
param_85 = _e711;
param_86 = _e709;
let _e712 = ssMul_f((&param_85), (&param_86));
f_1 = _e712;
let _e713 = length(_e708);
let _e715 = f_1[1u];
let _e716 = (_e701 + _e715);
param_87 = _e712;
param_88 = _e709;
let _e717 = ssMul_f((&param_87), (&param_88));
let _e718 = W;
W = (_e718 - _e717);
let _e721 = f_1[0u];
let _e723 = (_e703 == 1i);
local_35 = (_e699 - _e721);
phi_5016_ = _e716;
if _e723 {
let _e724 = (0.05f * _e417);
let _e730 = q_3[1u];
let _e733 = q_3[0u];
let _e736 = W;
W = (_e736 + (vec2<f32>(-(_e730), _e733) * _e724));
phi_5016_ = (_e716 + (_e724 * log(max(_e713, 0.02f))));
}
let _e739 = phi_5016_;
phi_5109_ = _e739;
if (_e656 > 0f) {
param_89 = (f32(_e703) + 2f);
let _e743 = hash11_f((&param_89));
let _e748 = a_4[_e703];
let _e753 = (((_e656 * (0.55f + (0.45f * _e743))) * _e748) * select(2.1f, -2.1f, (_e723 || (_e703 == 3i))));
let _e760 = q_3[1u];
let _e763 = q_3[0u];
let _e766 = W;
W = (_e766 + (vec2<f32>(-(_e760), _e763) * _e753));
phi_5109_ = (_e739 + (_e753 * log((max(_e713, 0.02f) * 2.5f))));
}
let _e769 = phi_5109_;
let _e771 = a_4[_e703];
let _e775 = given.uOwn[5i];
local_36 = _e769;
if ((_e775 > 0f) && (_e703 != 1i)) {
phi_5018_ = (0.014f * _e775);
} else {
phi_5018_ = 0f;
}
let _e781 = phi_5018_;
let _e782 = ((_e713 - _e771) + _e781);
let _e785 = given.uOwn[4i];
let _e786 = (_e785 != 0f);
phi_2671_ = _e786;
if !(_e786) {
let _e790 = given.uOwn[1i];
phi_2671_ = (_e790 > 0f);
}
let _e793 = phi_2671_;
if _e793 {
let _e795 = (1f - smoothstep(-0.004f, 0.004f, _e782));
param_90 = _e703;
let _e796 = ssKind_f((&param_90));
if (_e795 > 0f) {
let _e799 = d_2[1u];
let _e801 = d_2[0u];
let _e804 = a_4[_e703];
ssN = (vec3<f32>(_e799, -(_e801), 0f) / vec3(_e804));
ssN[2u] = _e795;
param_91 = _e703;
let _e808 = ssDye_f((&param_91));
if (_e785 < 0f) {
if (_e703 == 4i) {
let _e812 = given.uHits;
phi_5021_ = _e812;
} else {
phi_5021_ = 0f;
}
let _e814 = phi_5021_;
phi_5022_ = (0.45f + (0.6f * clamp((_e796 + _e814), 0f, 1f)));
} else {
phi_5022_ = 1f;
}
let _e820 = phi_5022_;
ssSkin = (_e808 * _e820);
}
param_92 = _e703;
let _e822 = ssDye_f((&param_92));
let _e829 = a_4[_e703];
let _e835 = a_4[_e703];
let _e838 = ssHalo;
ssHalo = (_e838 + (((_e822 * (0.12f + (0.6f * clamp(_e796, 0f, 1f)))) * exp((-(max(_e782, 0f)) / ((0.25f * _e829) + 0.05f)))) * smoothstep(0.002f, 0.02f, _e835)));
}
let _e842 = c_7[_e703];
let _e844 = normalize((_e842 - _e653));
to_3 = _e844;
let _e847 = to_3[0u];
let _e849 = d_2[1u];
let _e852 = to_3[1u];
let _e854 = d_2[0u];
param_93 = dot(_e708, _e844);
param_94 = abs(((_e847 * _e849) - (_e852 * _e854)));
let _e858 = a_4[_e703];
param_95 = _e858;
let _e859 = ssShade_f((&param_93), (&param_94), (&param_95));
local_33 = (_e695 * smoothstep(0f, 0.009f, _e782));
local_34 = (_e697 * (1f - _e859));
continue;
} else {
break;
}
continuing {
let _e1149 = local_33;
phi_4968_ = _e1149;
let _e1152 = local_34;
phi_4955_ = _e1152;
let _e1155 = local_35;
phi_4948_ = _e1155;
let _e1158 = local_36;
phi_4932_ = _e1158;
phi_4919_ = (_e703 + 1i);
}
}
phi_4959_ = 0f;
phi_4942_ = 0f;
phi_4925_ = 0f;
phi_4923_ = vec3<f32>(0f, 0f, 0f);
phi_4921_ = 0f;
phi_4920_ = 0i;
loop {
let _e864 = phi_4959_;
let _e866 = phi_4942_;
let _e868 = phi_4925_;
let _e870 = phi_4923_;
let _e872 = phi_4921_;
let _e874 = phi_4920_;
local_15 = _e872;
local_16 = _e870;
local_17 = _e868;
local_19 = _e872;
local_42 = _e872;
local_23 = _e866;
local_26 = _e864;
local_27 = _e868;
local_29 = _e864;
if (_e874 < 5i) {
let _e876 = z;
let _e878 = c_7[_e874];
d_3 = (_e876 - _e878);
let _e881 = mid[_e874];
let _e883 = local_14;
let _e886 = a_4[_e874];
let _e887 = ((_e883 - _e881) / _e886);
let _e889 = d_3[0u];
let _e890 = a_4[_e874];
let _e891 = (_e889 / _e890);
let _e897 = (0.5f + ((0.5f * _e891) / sqrt(((_e891 * _e891) + 0.6f))));
let _e898 = a_4[_e874];
let _e906 = (-(_e887) * _e887);
let _e911 = max(_e891, 0f);
param_96 = _e874;
let _e916 = ssKind_f((&param_96));
local_38 = (_e866 + (((0.5f * _e898) / (0.25f + (_e887 * _e887))) * _e897));
phi_5007_ = _e916;
if (_e874 == 4i) {
let _e919 = given.uHits;
phi_5007_ = _e919;
}
let _e921 = phi_5007_;
local_39 = (_e868 + ((_e897 * exp((_e906 * 2f))) * exp((_e911 * -0.2f))));
phi_5147_ = _e864;
if (_e874 == 1i) {
phi_5147_ = (_e414 * exp((_e906 * 0.5f)));
}
let _e934 = phi_5147_;
let _e938 = (((exp((_e906 * 1.3f)) * smoothstep(-2.2f, 0.6f, _e891)) * exp((_e911 * -0.12f))) * (0.12f + clamp((_e921 * 1.4f), 0f, 1f)));
param_97 = _e874;
let _e939 = ssDye_f((&param_97));
local_37 = _e934;
local_40 = (_e870 + (_e939 * _e938));
local_41 = (_e872 + _e938);
continue;
} else {
break;
}
continuing {
let _e1168 = local_37;
phi_4959_ = _e1168;
let _e1171 = local_38;
phi_4942_ = _e1171;
let _e1174 = local_39;
phi_4925_ = _e1174;
let _e1177 = local_40;
phi_4923_ = _e1177;
let _e1180 = local_41;
phi_4921_ = _e1180;
phi_4920_ = (_e874 + 1i);
}
}
let _e945 = local_15;
let _e949 = local_16;
let _e950 = (_e949 / vec3(max(_e945, 0.001f)));
let _e951 = z[0u];
let _e956 = local_17;
let _e959 = clamp(((0.75f * clamp((_e951 + 0.5f), 0f, 1f)) + (0.5f * _e956)), 0f, 1f);
if _e657 {
let _e960 = W;
param_98 = _e960;
param_99 = _e693;
let _e961 = ssMul_f((&param_98), (&param_99));
W = _e961;
}
let _e964 = given.uOwn[7i];
phi_4972_ = _e950;
let _e1193 = local_42;
phi_4970_ = _e1193;
if (_e964 < 0f) {
let _e967 = local_18;
param_100 = _e967;
let _e968 = ssWide;
param_101 = _e968;
param_102 = _e950;
let _e970 = local_19;
param_103 = _e970;
ssAcross_f((&param_100), (&param_101), (&param_102), (&param_103));
let _e971 = param_102;
let _e972 = param_103;
phi_4972_ = _e971;
phi_4970_ = _e972;
}
let _e974 = phi_4972_;
let _e976 = phi_4970_;
let _e977 = (_e964 > 0f);
if _e977 {
let _e978 = ssPx;
let _e980 = local_20;
let _e981 = fwidth(_e980);
let _e983 = W;
ssPx = max(_e978, ((0.7f * _e981) / max(length(_e983), 0.25f)));
}
let _e989 = given.uKeys;
let _e993 = z[0u];
let _e995 = (_e551 * 2.1f);
let _e1002 = local_21;
let _e1010 = local_22;
let _e1011 = (_e1010 + (((0.0028f + (0.004f * _e989)) * _e959) * sin((((_e993 * 34f) - (_e995 - (floor((_e995 / 6.2831855f)) * 6.2831855f))) + (sin((_e1002 * 23f)) * 2f)))));
let _e1015 = local_23;
let _e1018 = local_24;
let _e1019 = (_e1018 + (_e1015 + ((0.16f * _e1011) * _e1011)));
param_104 = 32f;
let _e1020 = ssMany_f((&param_104));
let _e1021 = W;
let _e1022 = length(_e1021);
param_105 = _e1011;
param_106 = _e1022;
param_107 = pow(clamp(_e1022, 0.3f, 2.6f), 0.9f);
param_108 = _e959;
param_109 = _e1019;
param_110 = _e1020;
let _e1025 = ssSmoke_f((&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
let _e1027 = ssWide;
param_111 = clamp((0.5f + ((0.5f * _e1011) / _e1027)), 0f, 1f);
let _e1031 = band_f((&param_111));
let _e1032 = z;
let _e1036 = ssWide;
let _e1039 = clamp(((0.6f * length((_e1032 - _e653))) / (0.6f + _e1036)), 0f, 1f);
let _e1042 = given.uEnergy;
let _e1047 = local_25;
param_112 = _e1011;
param_113 = _e1020;
param_114 = _e1019;
param_115 = -0.34f;
param_116 = 0.9f;
let _e1052 = ssFront_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116));
let _e1055 = local_26;
let _e1060 = given.uMic;
let _e1064 = given.uLevel;
let _e1068 = local_27;
param_117 = _e1025;
param_118 = (((0.004f + (0.03f * _e1060)) + (0.006f * _e1064)) + (0.02f * _e1068));
param_119 = _e974;
param_120 = clamp(_e976, 0f, 1f);
param_121 = (((_e1047 * (0.8f + ((0.75f * _e1031) * (0.5f + _e1042)))) * (1.35f - (1.2f * _e1039))) * ((1f + _e1052) + (2f * _e1055)));
param_122 = _e1039;
let _e1072 = ssLight_f((&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122));
let _e1074 = local_28;
param_123 = ((_e1072 * _e1074) + vec3<f32>(0.0011f, 0.0012f, 0.0015f));
let _e1077 = screenOf_f((&param_123));
if _e977 {
phi_4975_ = mix(-0.34f, 0.1f, _e964);
} else {
phi_4975_ = -0.34f;
}
let _e1080 = phi_4975_;
param_124 = _e1011;
param_125 = _e1020;
param_126 = _e1019;
param_127 = _e1080;
param_128 = 0.9f;
let _e1081 = ssFront_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
ssFlash = _e1081;
let _e1084 = given.uOwn[1i];
let _e1085 = (_e1084 > 0f);
phi_3154_ = _e1085;
if !(_e1085) {
let _e1089 = given.uOwn[2i];
phi_3154_ = (_e1089 != 0f);
}
let _e1092 = phi_3154_;
phi_3161_ = _e1092;
if !(_e1092) {
let _e1096 = given.uOwn[3i];
phi_3161_ = (_e1096 > 0f);
}
let _e1099 = phi_3161_;
phi_3168_ = _e1099;
if !(_e1099) {
let _e1103 = given.uOwn[4i];
phi_3168_ = (_e1103 != 0f);
}
let _e1106 = phi_3168_;
phi_5003_ = _e1077;
if _e1106 {
let _e1108 = W[0u];
let _e1110 = W[1u];
let _e1113 = W;
let _e1116 = local_29;
param_129 = _e1077;
let _e1119 = (*p_5);
param_130 = _e1119;
param_131 = _e1011;
param_132 = vec2<f32>(_e1108, -(_e1110));
param_133 = length(_e1113);
param_134 = _e1020;
param_135 = (_e1025 * (1f + _e1116));
param_136 = _e974;
param_137 = _e976;
param_138 = _e1039;
let _e1121 = local_30;
param_139 = _e1121;
let _e1123 = local_31;
param_140 = _e1123;
let _e1124 = ssOther_f((&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
phi_5003_ = _e1124;
}
let _e1126 = phi_5003_;
return _e1126;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var phi_5218_: vec3<f32>;
var phi_5217_: vec3<f32>;
let _e335 = given.uRes[0u];
let _e339 = given.uRes[1u];
ssWide = ((0.5f * _e335) / _e339);
ssPx = (1f / _e339);
ssN = vec3<f32>(0f, 0f, 0f);
ssSkin = vec3<f32>(0.5f, 0.5f, 0.5f);
ssHalo = vec3<f32>(0f, 0f, 0f);
let _e344 = given.uOwn[7i];
if (_e344 <= 0f) {
let _e347 = given.uVar;
if (_e347 < 0.5f) {
let _e349 = (*p_6);
param_141 = _e349;
let _e350 = ssBodies_f((&param_141));
phi_5218_ = _e350;
} else {
let _e351 = (*p_6);
param_142 = _e351;
let _e352 = ssWake_f((&param_142));
phi_5218_ = _e352;
}
let _e354 = phi_5218_;
return _e354;
}
let _e357 = (*p_6)[1u];
let _e360 = (1f - ((_e344 * 2.3f) * (_e357 + 0.16f)));
let _e361 = max(_e360, 0.05f);
let _e363 = (*p_6)[0u];
let _e364 = (*p_6)[1u];
let _e373 = (((vec2<f32>(_e363, _e364) / vec2(_e361)) * (1f - (0.12f * _e344))) + vec2<f32>(0f, (-0.1f * _e344)));
let _e374 = ssPx;
ssPx = (_e374 / _e361);
let _e377 = given.uVar;
if (_e377 < 0.5f) {
param_143 = _e373;
let _e379 = ssBodies_f((&param_143));
phi_5217_ = _e379;
} else {
param_144 = _e373;
let _e380 = ssWake_f((&param_144));
phi_5217_ = _e380;
}
let _e382 = phi_5217_;
let _e385 = given.uOwn[2i];
let _e389 = (*p_6)[1u];
let _e394 = (_e389 - ((1f / max((2.3f * _e344), 0.01f)) - 0.16f));
let _e402 = given.uKind[1i];
let _e414 = given.uKind[0i];
return mix(mix(mix(mix(vec3<f32>(0.02f, 0.022f, 0.028f), vec3<f32>(0.17f, 0.18f, 0.2f), vec3(exp((-9f * abs(_e394))))), mix(vec3<f32>(0.9f, 0.88f, 0.84f), mix(_e402, vec3<f32>(0.95f, 0.95f, 0.95f), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(clamp((_e394 * 3.5f), 0f, 1f))), vec3(max(_e385, 0f))), mix(((_e402 * 1.05f) + vec3<f32>(0.16f, 0.16f, 0.16f)), (_e414 * 0.6f), vec3(clamp((_e394 * 2.6f), 0f, 1f))), vec3(max(-(_e385), 0f))), _e382, vec3(smoothstep(0.06f, 0.34f, _e360)));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_145: f32;
var phi_5219_: f32;
let _e332 = given.uStand[0u];
param_145 = _e332;
let _e333 = rot_f((&param_145));
let _e334 = (*p_7);
(*p_7) = (_e333 * _e334);
let _e338 = given.uBend[0u];
if (_e338 > 1.5f) {
let _e340 = (6.2831855f / _e338);
let _e341 = (*p_7);
let _e342 = length(_e341);
if (_e342 > 0.00001f) {
let _e345 = (*p_7)[1u];
let _e347 = (*p_7)[0u];
phi_5219_ = atan2(_e345, _e347);
} else {
phi_5219_ = 0f;
}
let _e350 = phi_5219_;
let _e357 = abs(((_e350 - (floor((_e350 / _e340)) * _e340)) - (3.1415927f / _e338)));
(*p_7) = (vec2<f32>(cos(_e357), sin(_e357)) * _e342);
}
let _e364 = given.uBend[1u];
let _e366 = (*p_7);
let _e367 = (*p_7);
let _e372 = (*p_7);
(*p_7) = (_e372 * max(0.2f, (1f + ((0.55f * _e364) * dot(_e366, _e367)))));
let _e376 = given.uBend[2u];
let _e379 = (*p_7)[1u];
let _e382 = given.uTime;
let _e386 = (*p_7)[1u];
let _e394 = (*p_7)[0u];
let _e399 = (*p_7)[0u];
let _e408 = (*p_7);
(*p_7) = (_e408 + (vec2<f32>((sin(((_e379 * 9f) + (_e382 * 0.53f))) + (0.6f * sin(((_e386 * 21f) - (_e382 * 0.71f))))), (sin(((_e394 * 8f) - (_e382 * 0.47f))) + (0.6f * sin(((_e399 * 19f) + (_e382 * 0.67f)))))) * (0.02f * _e376)));
let _e410 = (*p_7);
let _e413 = given.uStand[3u];
let _e417 = given.uStand;
return ((_e410 / vec2(_e413)) + _e417.yz);
}
fn main_1() {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var phi_4885_: vec2<f32>;
var phi_4886_: vec3<f32>;
let _e337 = gl_FragCoord_1[0u];
let _e340 = given.uRes[1u];
let _e342 = gl_FragCoord_1[1u];
let _e344 = gl_FragCoord_1;
let _e349 = vec4<f32>(_e337, (_e340 - _e342), _e344.z, _e344.w).xy;
let _e351 = given.uRes;
let _e355 = ((_e349 - (_e351 * 0.5f)) / vec2(_e340));
let _e357 = given.uSize;
let _e360 = (_e355 / vec2((0.5f + _e357)));
let _e362 = given.uWorld;
let _e363 = (_e362 > 0.5f);
phi_4885_ = _e360;
if _e363 {
param_146 = _e360;
let _e364 = worldStand_f((&param_146));
phi_4885_ = _e364;
}
let _e366 = phi_4885_;
param_147 = _e366;
let _e367 = render_f((&param_147));
let _e368 = max(_e367, vec3<f32>(0f, 0f, 0f));
phi_4886_ = _e368;
if _e363 {
param_148 = _e368;
param_149 = _e355;
let _e369 = worldColour_f((&param_148), (&param_149));
phi_4886_ = _e369;
}
let _e371 = phi_4886_;
param_150 = _e371;
let _e373 = given.uHue;
param_151 = _e373;
let _e374 = hueShift_f((&param_150), (&param_151));
param_152 = _e374;
let _e375 = grade_f((&param_152));
let _e377 = given.uTime;
param_153 = (_e349 + vec2((fract(_e377) * 91.7f)));
let _e382 = hash21_f((&param_153));
let _e387 = clamp((_e375 + vec3(((_e382 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e387.x, _e387.y, _e387.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
