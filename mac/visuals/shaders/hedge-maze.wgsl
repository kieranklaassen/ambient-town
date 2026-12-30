const table_0: array<vec4<f32>, 7> = array<vec4<f32>, 7>(vec4<f32>(-2.15f, 3.7f, 4.5f, 1.25f), vec4<f32>(1.35f, 4.5f, 0.95f, 10.52f), vec4<f32>(1.5f, 8.4f, 2.3f, 2.85f), vec4<f32>(-1.35f, 10.5f, 3.6f, 4.95f), vec4<f32>(-5.6f, 12.5f, 2.5f, 3f), vec4<f32>(0.1f, 15f, 3.1f, 9f), vec4<f32>(4f, 17f, 3f, 7.15f));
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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> hmSq: f32;
var<private> hmWind: f32;
var<private> hmThick: f32;
var<private> hmNap: f32;
var<private> hmRust: f32;
var<private> hmSnow: f32;
var<private> hmSun: vec3<f32>;
var<private> hmAmb: vec3<f32>;
var<private> hmSunC: vec3<f32>;
var<private> hmNight: f32;
var<private> hmPx: f32;
var<private> hmHaze: vec3<f32>;
var<private> hmFog: f32;
var<private> hmKind: i32;
var<private> hmK: i32;
var<private> hmTall: f32;
var<private> hmW: f32;
var<private> hmRose: f32;
var<private> hmDry: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e430 = (*p);
(*p) = fract((_e430 * vec2<f32>(105.354f, 406.228f)));
let _e433 = (*p);
let _e434 = (*p);
let _e437 = (*p);
(*p) = (_e437 + vec2(dot(_e433, (_e434 + vec2<f32>(47.04f, 47.04f)))));
let _e441 = (*p)[0u];
let _e443 = (*p)[1u];
return fract((_e441 * _e443));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e430 = (*c);
let _e438 = (*c)[2u];
let _e442 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e430.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e442)) * _e438);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e432 = (*c_1);
let _e437 = (*c_1);
let _e443 = (*c_1)[2u];
let _e445 = (*c_1)[1u];
let _e448 = mix(vec4<f32>(_e432.z, _e432.y, -1f, 0.6666667f), vec4<f32>(_e437.y, _e437.z, 0f, -0.33333334f), vec4(step(_e443, _e445)));
q = _e448;
let _e451 = (*c_1)[0u];
let _e456 = (*c_1)[0u];
let _e461 = q[0u];
let _e462 = (*c_1)[0u];
r = mix(vec4<f32>(_e448.x, _e448.y, _e448.w, _e451), vec4<f32>(_e456, _e448.y, _e448.z, _e448.x), vec4(step(_e461, _e462)));
let _e467 = r[0u];
let _e469 = r[3u];
let _e471 = r[1u];
let _e473 = (_e467 - min(_e469, _e471));
let _e475 = r[2u];
let _e476 = r[3u];
let _e477 = r[1u];
let _e484 = r[0u];
let _e487 = r[0u];
return vec3<f32>(abs((_e475 + ((_e476 - _e477) / ((6f * _e473) + 0.000001f)))), (_e473 / (_e484 + 0.000001f)), _e487);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6037_: bool;
let _e434 = given.uCalm;
let _e435 = (_e434 <= 0f);
phi_6037_ = _e435;
if _e435 {
let _e437 = given.uPull;
phi_6037_ = (_e437 <= 0f);
}
let _e440 = phi_6037_;
if _e440 {
let _e441 = (*c_2);
return _e441;
}
let _e442 = (*c_2);
param = _e442;
let _e443 = gradeToHsv_f((&param));
h = _e443;
let _e445 = given.uArcMid;
let _e447 = given.uArcWide;
let _e449 = h[0u];
let _e457 = h[1u];
let _e460 = h[2u];
param_1 = vec3<f32>(fract((_e445 + (_e447 * sin((6.2831855f * (_e449 - 0.32f)))))), (_e457 * 0.9f), _e460);
let _e462 = gradeToRgb_f((&param_1));
let _e463 = (*c_2);
let _e465 = given.uPull;
(*c_2) = mix(_e463, _e462, vec3(_e465));
let _e468 = (*c_2);
let _e470 = (*c_2);
(*c_2) = mix(_e470, vec3(dot(_e468, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e434));
let _e474 = min(_e434, 0.5f);
let _e475 = (*c_2);
return ((_e475 * (1f - (0.2f * _e474))) + vec3((0.024f * _e474)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e431 = (*turn);
let _e432 = (_e431 * 6.2831855f);
let _e433 = cos(_e432);
let _e434 = (*c_3);
let _e436 = (*c_3);
let _e441 = (*c_3);
return (((_e434 * _e433) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e436) * sin(_e432))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e441)) * (1f - _e433)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e430 = (*c_4);
return dot(_e430, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7180_: f32;
var phi_7181_: vec3<f32>;
var phi_7182_: f32;
let _e434 = (*c_5);
let _e438 = given.uTouch[0u];
(*c_5) = (min(_e434, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e438)));
let _e442 = (*c_5);
let _e445 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e442, vec3((1f + (select(1.1f, 0.7f, (_e445 < 0f)) * _e445)))), vec3<f32>(0f, 0f, 0f));
let _e453 = (*c_5);
param_2 = _e453;
let _e454 = worldLight_f((&param_2));
let _e457 = given.uTouch[3u];
phi_7180_ = _e454;
if (_e457 > 0f) {
let _e459 = (*c_5);
(*c_5) = max((_e459 + vec3((_e457 * (1f - (2f * min(_e454, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e467 = (*c_5);
param_3 = _e467;
let _e468 = worldLight_f((&param_3));
phi_7180_ = _e468;
}
let _e470 = phi_7180_;
let _e472 = given.uToned;
if (_e472 > 0f) {
let _e474 = clamp(_e470, 0f, 1f);
if (_e474 < 0.5f) {
let _e478 = given.uTones[0i];
let _e481 = given.uTones[1i];
phi_7181_ = mix(_e478, _e481, vec3(smoothstep(0f, 0.5f, _e474)));
} else {
let _e487 = given.uTones[1i];
let _e490 = given.uTones[2i];
phi_7181_ = mix(_e487, _e490, vec3(smoothstep(0.5f, 1f, _e474)));
}
let _e495 = phi_7181_;
let _e496 = (*c_5);
(*c_5) = mix(_e496, _e495, vec3(_e472));
}
let _e499 = (*c_5);
param_4 = _e499;
let _e500 = worldLight_f((&param_4));
let _e502 = (*c_5);
let _e505 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e500), _e502, vec3((1f + (select(1.2f, 1f, (_e505 < 0f)) * _e505)))), vec3<f32>(0f, 0f, 0f));
let _e515 = given.uMist[3u];
if (_e515 > 0f) {
let _e518 = (*p_1)[1u];
let _e520 = clamp((0.5f + _e518), 0f, 1f);
let _e522 = given.uMistFrom;
if (_e522 < 0f) {
phi_7182_ = mix(1f, (1f - _e520), -(_e522));
} else {
phi_7182_ = mix(1f, _e520, _e522);
}
let _e529 = phi_7182_;
let _e530 = (*c_5);
let _e532 = given.uMist;
(*c_5) = mix(_e530, _e532.xyz, vec3(clamp((_e515 * mix(1f, (1.4f * _e529), abs(_e522))), 0f, 1f)));
}
let _e541 = (*c_5);
let _e543 = given.uEdge;
let _e544 = (*p_1);
return (_e541 * (1f - (_e543 * smoothstep(0.3f, 1.05f, length((_e544 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e430 = (*light);
(*light) = max(_e430, vec3<f32>(0f, 0f, 0f));
let _e432 = (*light);
let _e433 = (*light);
let _e437 = (*light);
(*light) = ((_e432 * (vec3<f32>(1f, 1f, 1f) + (_e433 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e437));
let _e440 = (*light);
return pow(_e440, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hmOff_f(hi: ptr<function, f32>, lo: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e432 = (*lo);
let _e433 = (*hi);
let _e434 = (*x);
return (1f - smoothstep(_e432, _e433, _e434));
}
fn hmHump_f(c_6: ptr<function, f32>) -> f32 {
let _e430 = (*c_6);
let _e432 = (*c_6);
return ((4f * _e430) * (1f - _e432));
}
fn hmBell_f(x2_: ptr<function, f32>) -> f32 {
let _e430 = (*x2_);
(*x2_) = (1f / (1f + _e430));
let _e433 = (*x2_);
let _e434 = (*x2_);
return (_e433 * _e434);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_236_: bool;
var phi_243_: bool;
var phi_250_: bool;
let _e431 = (*uv)[0u];
let _e432 = (_e431 < 0f);
phi_236_ = _e432;
if !(_e432) {
let _e434 = (*uv)[0u];
phi_236_ = (_e434 > 1f);
}
let _e437 = phi_236_;
phi_243_ = _e437;
if !(_e437) {
let _e440 = (*uv)[1u];
phi_243_ = (_e440 < 0f);
}
let _e443 = phi_243_;
phi_250_ = _e443;
if !(_e443) {
let _e446 = (*uv)[1u];
phi_250_ = (_e446 > 1f);
}
let _e449 = phi_250_;
if _e449 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e450 = (*uv);
let _e451 = textureSample(uMapT, uMapS, _e450);
return _e451;
}
fn hmIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e434 = (*w);
(*w) = max(_e434, 0.00001f);
let _e436 = (*w);
let _e438 = (*w);
param_5 = _e438;
param_6 = -(_e436);
let _e439 = (*d);
param_7 = _e439;
let _e440 = hmOff_f((&param_5), (&param_6), (&param_7));
return _e440;
}
fn hmCrown_f(u: ptr<function, f32>) -> f32 {
let _e430 = (*u);
let _e433 = ((2f * fract(_e430)) - 1f);
let _e434 = (*u);
return ((0.5f + fract((floor(_e434) * 0.618f))) * (1f - (_e433 * _e433)));
}
fn hmNoise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f: vec2<f32>;
var m: vec2<f32>;
let _e433 = (*p_2);
i = floor(_e433);
let _e435 = (*p_2);
let _e436 = fract(_e435);
f = ((_e436 * _e436) * (vec2<f32>(3f, 3f) - (_e436 * 2f)));
let _e442 = i[0u];
let _e444 = i[1u];
let _e450 = fract(((vec4((_e442 + (57f * _e444))) + vec4<f32>(0f, 1f, 57f, 58f)) * 0.1031f));
let _e452 = (_e450 * (_e450 + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)));
let _e455 = fract((_e452 * (_e452 + _e452)));
let _e459 = f[0u];
m = mix(_e455.xz, _e455.yw, vec2(_e459));
let _e463 = m[0u];
let _e465 = m[1u];
let _e467 = f[1u];
return mix(_e463, _e465, _e467);
}
fn hmEnd_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var phi_6953_: f32;
var phi_6956_: vec3<f32>;
let _e447 = (*rd)[0u];
let _e449 = (*rd)[2u];
let _e451 = (_e447 / max(_e449, 0.1f));
let _e453 = (*rd)[1u];
let _e454 = (*rd)[2u];
let _e456 = (_e453 / max(_e454, 0.1f));
param_8 = vec2<f32>((_e451 * 60f), (_e456 * 90f));
let _e460 = hmNoise_f((&param_8));
let _e463 = given.uTime;
param_9 = vec2<f32>(((_e451 * 2.4f) + (_e463 * 0.004f)), (_e456 * 11f));
let _e468 = hmNoise_f((&param_9));
let _e469 = (*rd)[1u];
let _e470 = max(_e469, 0f);
let _e471 = (*rd);
let _e472 = hmSun;
let _e474 = clamp(dot(_e471, _e472), 0f, 1f);
let _e476 = (_e474 * (_e474 * _e474));
let _e484 = (1f - _e470);
let _e486 = hmRose;
let _e491 = hmNight;
let _e494 = hmSunC;
let _e498 = (((0.3f * _e476) * _e476) * _e476);
param_10 = vec2<f32>((_e451 * 2.6f), 1f);
let _e506 = hmNoise_f((&param_10));
param_11 = ((_e451 * 17f) + _e468);
let _e511 = hmCrown_f((&param_11));
let _e513 = ((0.085f + (0.07f * _e506)) + (0.022f * _e511));
let _e516 = given.uOwn[6i];
let _e517 = (_e516 < 0f);
phi_6953_ = _e513;
if _e517 {
param_12 = vec2<f32>((_e451 * 1.5f), 5f);
let _e520 = hmNoise_f((&param_12));
param_13 = vec2<f32>((_e451 * 0.7f), 2f);
let _e524 = hmNoise_f((&param_13));
param_14 = vec2<f32>((_e451 * 9f), 2f);
let _e529 = hmNoise_f((&param_14));
phi_6953_ = mix(_e513, ((0.03f + ((0.14f * _e520) * _e524)) + (0.012f * _e529)), max(-(_e516), 0f));
}
let _e536 = phi_6953_;
let _e537 = hmAmb;
let _e539 = hmSunC;
param_15 = 0.06f;
param_16 = 0f;
param_17 = (_e536 - _e456);
let _e542 = hmOff_f((&param_15), (&param_16), (&param_17));
let _e546 = max(-(_e516), 0f);
let _e547 = vec3(_e546);
let _e555 = hmHaze;
let _e557 = given.uSpace;
param_18 = (_e456 - _e536);
let _e563 = (*soft);
param_19 = _e563;
let _e564 = hmIn_f((&param_18), (&param_19));
let _e567 = (*rd)[2u];
let _e569 = (38f / max(_e567, 0.1f));
let _e571 = (*ro)[0u];
let _e572 = (*rd)[0u];
let _e576 = (*ro)[1u];
let _e577 = (*rd)[1u];
let _e579 = (_e576 + (_e577 * _e569));
let _e580 = (*soft);
let _e587 = abs(((fract((((_e571 + (_e572 * _e569)) * 0.22727272f) + 0.18f)) * 4.4f) - 2.2f));
let _e591 = length(vec2<f32>(_e587, max((_e579 - 1.7f), 0f)));
let _e602 = hmAmb;
let _e604 = hmSunC;
let _e611 = (((_e602 * vec3<f32>(0.04f, 0.07f, 0.04f)) + ((_e604 * vec3<f32>(0.014f, 0.013f, 0.005f)) * smoothstep(2.6f, 4.2f, _e579))) * (0.6f + (0.8f * _e460)));
phi_6956_ = _e611;
if _e517 {
let _e612 = hmAmb;
let _e614 = hmSunC;
let _e617 = hmRust;
phi_6956_ = mix(_e611, (((_e612 * 0.2f) + (_e614 * 0.1f)) * mix(vec3<f32>(0.6f, 0.5f, 0.38f), vec3<f32>(0.6f, 0.26f, 0.14f), vec3(_e617))), _e547);
}
let _e623 = phi_6956_;
let _e624 = hmHaze;
let _e629 = given.uOwn[4i];
param_20 = min(max((_e579 - 3.5f), (0.8f - _e591)), (length(vec2<f32>((_e587 - 2.2f), (_e579 - 3.9f))) - 0.5f));
param_21 = (_e580 * _e569);
let _e635 = hmIn_f((&param_20), (&param_21));
let _e638 = given.uOwn[7i];
return mix(mix((mix(mix(mix(vec3<f32>(1.5f, 1.25f, 1f), vec3<f32>(0.42f, 0.62f, 0.92f), vec3((smoothstep(0f, 0.5f, _e470) * (1f - (0.5f * smoothstep(0.45f, 0.8f, _e468)))))), (vec3<f32>(1.35f, 0.8f, 0.6f) * _e484), vec3((_e486 * 0.8f))), (vec3<f32>(0.05f, 0.075f, 0.13f) * _e484), vec3(_e491)) + (_e494 * (_e476 * (0.08f + _e498)))), mix(((((_e537 * 0.14f) + ((_e539 * 0.05f) * _e542)) * mix(vec3<f32>(0.9f, 1.1f, 0.8f), vec3<f32>(2.6f, 1.7f, 1.1f), _e547)) * (0.3f + mix(_e460, (0.5f + (0.2f * _e460)), _e546))), _e555, vec3((0.42f + (0.25f * _e557)))), vec3(_e564)), mix(_e623, _e624, vec3(clamp(((0.14f + (0.2f * _e557)) + (0.4f * _e629)), 0f, 1f))), vec3((_e635 * (1f - max(-(_e638), 0f)))));
}
fn hmBank_f(z: ptr<function, f32>) -> f32 {
let _e430 = (*z);
let _e435 = given.uOwn[7i];
return (mix((1.6f + (0.28f * _e430)), -1.35f, max(_e435, 0f)) + (2f * max(-(_e435), 0f)));
}
fn hmFar_f(x_1: ptr<function, f32>) -> f32 {
let _e430 = (*x_1);
(*x_1) = max(_e430, 0f);
let _e432 = (*x_1);
let _e433 = (*x_1);
return (_e432 / (1f + _e433));
}
fn hmLv_f(k: ptr<function, i32>) -> f32 {
var phi_6210_: f32;
var phi_6211_: f32;
var phi_6212_: f32;
let _e430 = (*k);
if (_e430 == 0i) {
let _e433 = given.uDrone;
phi_6212_ = _e433;
} else {
let _e434 = (*k);
if (_e434 == 1i) {
let _e437 = given.uPad;
phi_6211_ = _e437;
} else {
let _e438 = (*k);
if (_e438 == 2i) {
let _e441 = given.uTexture;
phi_6210_ = _e441;
} else {
let _e443 = given.uPhrase;
phi_6210_ = _e443;
}
let _e445 = phi_6210_;
phi_6211_ = _e445;
}
let _e447 = phi_6211_;
phi_6212_ = _e447;
}
let _e449 = phi_6212_;
return _e449;
}
fn hmLeaf_f(P: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, lit: ptr<function, f32>, t: ptr<function, f32>) -> vec3<f32> {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var phi_6228_: f32;
var phi_6229_: vec3<f32>;
let _e436 = (*t);
let _e438 = (*t);
let _e440 = (1f + ((0.004f * _e436) * _e438));
let _e441 = (1f / _e440);
let _e442 = (*P);
let _e446 = (*P)[1u];
param_22 = ((_e442.xz * 1.3f) + vec2((_e446 * 2f)));
let _e450 = hmNoise_f((&param_22));
let _e451 = (*P);
let _e454 = (*P)[1u];
param_23 = ((_e451.xz * 37f) + (vec2<f32>(-31f, 35f) * _e454));
let _e457 = hmNoise_f((&param_23));
let _e458 = (*P);
let _e461 = (*P)[1u];
param_24 = ((_e458.xz * 13f) + (vec2<f32>(9f, 11f) * _e461));
let _e464 = hmNoise_f((&param_24));
hmNap = (0.5f * (_e464 + _e457));
let _e469 = hmNap;
let _e472 = mix(0.5f, _e469, (0.25f + (0.75f / _e440)));
let _e475 = given.uOwn[6i];
let _e476 = (_e475 < 0f);
phi_6228_ = _e472;
if _e476 {
let _e478 = max(-(_e475), 0f);
let _e481 = hmNap;
hmNap = mix(_e481, 0.5f, (0.7f * _e478));
phi_6228_ = mix(_e472, 0.5f, (0.85f * _e478));
}
let _e485 = phi_6228_;
let _e486 = (*n);
let _e487 = hmNap;
let _e494 = max(-(_e475), 0f);
(*n) = normalize((_e486 + ((((vec3<f32>(_e485, 0.5f, (1f - _e487)) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.9f) * _e441) * (1f - (0.8f * _e494)))));
let _e509 = hmRust;
let _e511 = mix(mix(vec3<f32>(0.026f, 0.06f, 0.026f), vec3<f32>(0.06f, 0.1f, 0.034f), vec3(clamp((((_e450 * 0.7f) + (_e485 * 1.1f)) - 0.4f), 0f, 1f))), (vec3<f32>(0.26f, 0.085f, 0.02f) * (0.5f + _e485)), vec3(_e509));
phi_6229_ = _e511;
if _e476 {
let _e512 = hmRust;
let _e515 = hmSnow;
let _e521 = (*P)[1u];
phi_6229_ = mix(_e511, ((mix(mix(vec3<f32>(0.5f, 0.43f, 0.34f), vec3<f32>(0.5f, 0.2f, 0.1f), vec3(_e512)), vec3<f32>(0.72f, 0.72f, 0.72f), vec3(_e515)) * (0.7f + (0.3f * _e450))) * (0.86f + (0.14f * smoothstep(0.1f, 0.3f, abs((fract(((_e521 * 2.3f) + (0.2f * _e450))) - 0.5f)))))), vec3(_e494));
}
let _e535 = phi_6229_;
let _e536 = (1f - _e494);
let _e537 = hmSnow;
let _e540 = (*n)[1u];
let _e549 = mix(_e535, vec3<f32>(0.8f, 0.8f, 0.8f), vec3(((_e536 * _e537) * (0.1f + (0.9f * smoothstep(0.25f, 0.85f, ((_e540 + (_e485 * 0.8f)) - 0.4f)))))));
let _e550 = (*n);
let _e551 = hmSun;
let _e554 = (*lit);
let _e555 = (smoothstep(-0.02f, 0.95f, dot(_e550, _e551)) * _e554);
let _e556 = hmAmb;
let _e558 = (*n)[1u];
let _e565 = hmSnow;
let _e570 = hmSunC;
let _e582 = given.uTexture;
let _e585 = given.uKeys;
return (((((_e549 * _e556) * (0.5f + (0.5f * _e558))) * (0.5f + (0.9f * _e485))) + ((((_e549 + (vec3<f32>(0.04f, 0.034f, 0.012f) * (1f - max(_e565, _e494)))) * _e570) * _e555) * (0.3f + (1.5f * mix(_e485, 0.3f, _e494))))) + (vec3<f32>(1f, 0.93f, 0.78f) * ((((smoothstep(0.9f, 1f, _e457) * _e441) * _e536) * ((0.6f * _e582) + (4f * _e585))) * (0.15f + _e555))));
}
fn hmArc_f(x_2: ptr<function, f32>) -> f32 {
let _e430 = (*x_2);
let _e431 = (*x_2);
return sqrt(max((1f - (_e430 * _e431)), 0f));
}
fn hmBody_f(y: ptr<function, f32>, h_1: ptr<function, f32>, w_1: ptr<function, f32>, kind: ptr<function, i32>) -> f32 {
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var phi_6226_: f32;
var phi_6225_: f32;
var phi_6224_: f32;
var phi_6223_: f32;
var phi_6227_: f32;
let _e438 = (*y);
let _e439 = (*h_1);
let _e441 = clamp((_e438 / _e439), 0f, 1f);
let _e442 = (*kind);
let _e444 = (*kind);
if ((_e442 == 0i) || (_e444 == 2i)) {
let _e447 = (1f - _e441);
phi_6223_ = ((_e447 * (0.94f + (0.06f * _e441))) + (0.05f * sqrt(_e447)));
} else {
let _e454 = (*kind);
if (_e454 == 1i) {
let _e456 = (*y);
let _e457 = (*h_1);
let _e459 = (*w_1);
param_25 = (((_e456 - _e457) / _e459) + 1f);
let _e462 = hmArc_f((&param_25));
let _e463 = (*y);
let _e464 = (*h_1);
let _e465 = (*w_1);
phi_6224_ = max(_e462, select(0f, 0.16f, (_e463 < (_e464 - _e465))));
} else {
let _e470 = (*kind);
if (_e470 == 3i) {
let _e472 = (_e441 * 3f);
let _e474 = min(floor(_e472), 2f);
let _e477 = ((2f * (_e472 - _e474)) - 1f);
param_26 = (_e477 * _e477);
let _e481 = hmArc_f((&param_26));
phi_6225_ = max(((1f - (0.3f * _e474)) * _e481), select(0.14f, 0f, ((_e474 > 1.5f) && (_e477 > 0f))));
} else {
let _e488 = (*kind);
if (_e488 == 4i) {
param_27 = (((_e441 * _e441) * _e441) * _e441);
let _e499 = hmArc_f((&param_27));
phi_6226_ = (((0.56f + (0.4f * cos((_e441 * 6.6f)))) - (0.16f * _e441)) * _e499);
} else {
param_28 = _e441;
let _e501 = hmArc_f((&param_28));
phi_6226_ = _e501;
}
let _e503 = phi_6226_;
phi_6225_ = _e503;
}
let _e505 = phi_6225_;
phi_6224_ = _e505;
}
let _e507 = phi_6224_;
phi_6223_ = _e507;
}
let _e509 = phi_6223_;
param_29 = ((2f * _e441) - 1f);
let _e512 = hmArc_f((&param_29));
let _e513 = hmSq;
let _e517 = hmWind;
let _e519 = (*y);
let _e520 = (*h_1);
if (_e519 > _e520) {
phi_6227_ = 0f;
} else {
let _e522 = (*w_1);
phi_6227_ = (mix(mix(_e509, _e512, _e513), (0.75f * (1f - _e441)), _e517) * _e522);
}
let _e525 = phi_6227_;
return _e525;
}
fn hmPick_f(i_1: ptr<function, i32>) -> vec2<f32> {
var B: vec4<f32>;
var phi_6951_: i32;
var phi_6952_: i32;
let _e432 = (*i_1);
let _e434 = table_0[_e432];
B = _e434;
let _e436 = B[3u];
hmKind = i32((_e436 * 0.5f));
let _e439 = (*i_1);
hmK = (_e439 & 3i);
let _e442 = B[2u];
hmTall = _e442;
let _e443 = B[3u];
let _e444 = hmKind;
let _e450 = given.uOwn[5i];
let _e452 = (1f + (0.35f * _e450));
hmW = ((_e443 - (2f * f32(_e444))) * _e452);
let _e456 = given.uOwn[7i];
let _e458 = max(-(_e456), 0f);
let _e459 = (0.75f * _e458);
let _e461 = hmTall;
hmTall = (_e461 * (1f + _e459));
let _e465 = hmW;
hmW = (_e465 * (1f + (0.6f * _e458)));
if (_e456 > 0f) {
let _e468 = (*i_1);
let _e472 = (*i_1);
let _e475 = hmTall;
let _e476 = max(_e456, 0f);
hmTall = mix(_e475, 3.1f, _e476);
let _e478 = hmW;
hmW = mix(_e478, (0.95f * _e452), _e476);
if (_e476 > 0.5f) {
let _e482 = (*i_1);
if ((_e482 / 2i) == 0i) {
phi_6952_ = 0i;
} else {
let _e485 = (*i_1);
if ((_e485 / 2i) == 1i) {
phi_6951_ = 3i;
} else {
let _e488 = (*i_1);
phi_6951_ = select(2i, 4i, ((_e488 / 2i) == 2i));
}
let _e493 = phi_6951_;
phi_6952_ = _e493;
}
let _e495 = phi_6952_;
hmKind = _e495;
}
return mix(_e434.xy, vec2<f32>((select(1f, -1f, ((_e468 & 1i) < 1i)) * 2.75f), (4.6f + (3.7f * f32((_e472 / 2i))))), vec2(_e476));
}
let _e505 = B[0u];
return (_e434.xy * vec2<f32>((1f + (_e459 * step(0f, _e505))), (1f + (0.25f * _e458))));
}
fn hmOwn_f(o: ptr<function, f32>, lo_1: ptr<function, f32>, hi_1: ptr<function, f32>) -> f32 {
let _e432 = (*o);
let _e433 = (*o);
let _e435 = (*hi_1);
let _e436 = (*lo_1);
return (_e432 * select(_e436, _e435, (_e433 > 0f)));
}
fn hmCourt_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var rd_1: vec3<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: i32;
var to: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: i32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var side: vec2<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: i32;
var param_58: f32;
var P_1: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var rr: vec3<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var to_1: vec2<f32>;
var param_69: i32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: i32;
var param_74: f32;
var param_75: f32;
var param_76: i32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var to_2: vec2<f32>;
var param_84: i32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: i32;
var param_89: f32;
var param_90: f32;
var param_91: i32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var q_1: vec2<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var phi_6981_: vec3<f32>;
var phi_6958_: f32;
var phi_6957_: i32;
var phi_4124_: bool;
var phi_4135_: bool;
var phi_7059_: vec3<f32>;
var phi_7054_: f32;
var phi_7038_: i32;
var phi_7047_: f32;
var phi_7045_: f32;
var phi_7044_: f32;
var phi_7043_: f32;
var phi_7042_: i32;
var phi_7064_: f32;
var phi_7065_: f32;
var phi_7068_: f32;
var phi_7152_: f32;
var phi_7150_: f32;
var phi_7146_: f32;
var phi_7145_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var phi_7051_: f32;
var phi_7049_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var phi_4477_: bool;
var phi_6959_: f32;
var phi_6963_: f32;
var local_9: bool;
var phi_4534_: bool;
var phi_6989_: vec3<f32>;
var phi_6964_: i32;
var phi_7037_: f32;
var phi_7031_: vec3<f32>;
var phi_7030_: i32;
var local_10: vec3<f32>;
var phi_7032_: vec3<f32>;
var phi_7119_: vec3<f32>;
var local_11: bool;
var phi_6988_: vec3<f32>;
var phi_6969_: i32;
var phi_7015_: vec3<f32>;
var phi_7014_: f32;
var phi_7012_: i32;
var phi_5027_: bool;
var phi_5034_: bool;
var phi_7027_: vec3<f32>;
var phi_7021_: f32;
var phi_7020_: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: vec3<f32>;
var local_16: bool;
var phi_5200_: bool;
var phi_5206_: bool;
var phi_6985_: vec3<f32>;
var phi_6971_: i32;
var phi_7010_: vec3<f32>;
var phi_6995_: i32;
var phi_6997_: f32;
var phi_6999_: f32;
var phi_5301_: bool;
var phi_5307_: bool;
var phi_7005_: vec3<f32>;
var phi_7000_: i32;
var local_17: vec3<f32>;
var phi_7126_: vec3<f32>;
var local_18: vec3<f32>;
var local_19: f32;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: f32;
var local_23: vec3<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: bool;
var local_31: vec3<f32>;
var local_32: f32;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
var local_37: f32;
var local_38: vec3<f32>;
var local_39: f32;
var local_40: bool;
var local_41: vec3<f32>;
var local_42: vec3<f32>;
var local_43: vec3<f32>;
var local_44: vec3<f32>;
var local_45: vec3<f32>;
let _e514 = given.uTravel;
let _e520 = given.uOwn[3i];
param_30 = _e520;
param_31 = 1f;
param_32 = 3.2f;
let _e521 = hmOwn_f((&param_30), (&param_31), (&param_32));
let _e523 = vec3<f32>((0.12f * sin((_e514 * 0.02f))), (2.2f + _e521), 0f);
ro_1 = _e523;
let _e525 = (*p_3)[0u];
let _e527 = (*p_3)[1u];
param_33 = _e520;
param_34 = 0.02f;
param_35 = 0.12f;
let _e529 = hmOwn_f((&param_33), (&param_34), (&param_35));
let _e532 = normalize(vec3<f32>(_e525, ((_e527 - 0.12f) - _e529), 1.2f));
rd_1 = _e532;
let _e535 = given.uRes[1u];
hmPx = (0.83f / _e535);
let _e538 = given.uSpace;
let _e541 = hmFog;
let _e543 = ((0.012f + (0.014f * _e538)) + (0.07f * _e541));
phi_6981_ = vec3<f32>(0f, 0f, 0f);
phi_6958_ = 1f;
phi_6957_ = 0i;
loop {
let _e545 = phi_6981_;
let _e547 = phi_6958_;
let _e549 = phi_6957_;
local_19 = _e547;
local_20 = _e545;
let _e551 = (_e547 > 0.01f);
local_9 = _e551;
local_30 = _e551;
local_11 = _e551;
local_16 = _e551;
local_40 = _e551;
if ((_e549 < 7i) && _e551) {
param_36 = _e549;
let _e553 = hmPick_f((&param_36));
let _e555 = (_e553 - _e523.xz);
let _e556 = hmTall;
let _e557 = hmW;
let _e558 = length(_e555);
let _e560 = (_e555 / vec2(_e558));
to = _e560;
let _e562 = to[1u];
let _e564 = to[0u];
let _e566 = vec2<f32>(_e562, -(_e564));
let _e567 = _e532.xz;
let _e569 = max(dot(_e567, _e560), 0.05f);
let _e571 = rd_1[1u];
let _e573 = (-(_e571) / _e569);
let _e576 = ((dot(_e567, _e566) * _e558) / _e569);
let _e578 = ro_1[1u];
let _e579 = rd_1[1u];
let _e582 = (_e578 + ((_e579 * _e558) / _e569));
let _e583 = abs(_e576);
let _e585 = (_e583 < (_e557 * 1.12f));
phi_4124_ = _e585;
if _e585 {
phi_4124_ = (_e582 < (_e556 + 0.1f));
}
let _e589 = phi_4124_;
phi_4135_ = _e589;
if _e589 {
phi_4135_ = (_e582 > ((-(_e557) * max(_e573, 0f)) - 0.1f));
}
let _e596 = phi_4135_;
phi_7059_ = _e545;
phi_7054_ = _e547;
phi_7038_ = select(1i, 0i, _e596);
loop {
let _e599 = phi_7059_;
let _e601 = phi_7054_;
let _e603 = phi_7038_;
local_21 = _e599;
local_22 = _e601;
if (_e603 < 1i) {
phi_7047_ = 0f;
phi_7045_ = min(_e582, (_e556 * 0.9f));
phi_7044_ = 0f;
phi_7043_ = 0f;
phi_7042_ = 0i;
loop {
let _e608 = phi_7047_;
let _e610 = phi_7045_;
let _e612 = phi_7044_;
let _e614 = phi_7043_;
let _e616 = phi_7042_;
local = _e614;
local_1 = _e612;
local_2 = _e610;
local_3 = _e612;
local_29 = _e612;
local_4 = _e608;
local_5 = _e610;
local_6 = _e608;
local_7 = _e610;
local_8 = _e610;
if (_e616 < 5i) {
let _e618 = (_e616 < 3i);
if _e618 {
phi_7065_ = _e610;
} else {
if (_e616 < 4i) {
phi_7064_ = (_e610 + 0.03f);
} else {
phi_7064_ = (_e610 - 0.03f);
}
let _e623 = phi_7064_;
phi_7065_ = _e623;
}
let _e625 = phi_7065_;
param_37 = max(_e625, 0f);
param_38 = _e556;
param_39 = _e557;
let _e627 = hmKind;
param_40 = _e627;
let _e628 = hmBody_f((&param_37), (&param_38), (&param_39), (&param_40));
if _e618 {
param_41 = (_e576 / max(_e628, 0.001f));
let _e631 = hmArc_f((&param_41));
let _e632 = (_e628 * _e631);
phi_7152_ = _e632;
phi_7150_ = min(mix(_e610, (_e582 + (_e632 * _e573)), 0.75f), (_e556 * 0.998f));
phi_7146_ = _e628;
phi_7145_ = _e614;
} else {
if (_e616 < 4i) {
phi_7068_ = _e628;
} else {
phi_7068_ = -(_e628);
}
let _e641 = phi_7068_;
phi_7152_ = _e608;
phi_7150_ = _e610;
phi_7146_ = _e612;
phi_7145_ = (_e614 + (_e641 * 16.666668f));
}
let _e645 = phi_7152_;
let _e647 = phi_7150_;
let _e649 = phi_7146_;
let _e651 = phi_7145_;
local_25 = _e645;
local_26 = _e647;
local_27 = _e649;
local_28 = _e651;
continue;
} else {
break;
}
continuing {
let _e1453 = local_25;
phi_7047_ = _e1453;
let _e1456 = local_26;
phi_7045_ = _e1456;
let _e1459 = local_27;
phi_7044_ = _e1459;
let _e1462 = local_28;
phi_7043_ = _e1462;
phi_7042_ = (_e616 + 1i);
}
}
let _e654 = local;
let _e655 = clamp(_e654, -3f, 3f);
let _e657 = local_1;
let _e662 = hmKind;
phi_7051_ = 0f;
let _e1478 = local_29;
phi_7049_ = _e1478;
if (_e662 == 2i) {
let _e666 = given.uOwn[2i];
let _e669 = (1f - (0.7f * abs(_e666)));
let _e671 = local_2;
let _e676 = fract((((_e671 / _e556) * 4.5f) - (asin(clamp((_e576 / max(_e657, 0.001f)), -1f, 1f)) * 0.15915494f)));
param_42 = 1f;
param_43 = 0.45f;
param_44 = _e676;
let _e679 = hmOff_f((&param_42), (&param_43), (&param_44));
let _e685 = local_3;
phi_7051_ = (((0.55f - _e676) * 1.6f) * _e669);
phi_7049_ = (_e685 * (1f - ((0.34f * _e669) * (1f - (smoothstep(0f, 0.14f, _e676) * _e679)))));
}
let _e691 = phi_7051_;
let _e693 = phi_7049_;
let _e695 = local_4;
let _e697 = ((_e558 - _e695) / _e569);
let _e698 = hmPx;
param_45 = (_e583 - _e693);
param_46 = (((_e698 * _e697) * sqrt((1f + (_e655 * _e655)))) + 0.011f);
let _e706 = hmIn_f((&param_45), (&param_46));
let _e707 = hmPx;
let _e711 = local_5;
let _e715 = local_6;
param_47 = (((_e582 + (_e715 * _e573)) - _e556) - 0.03f);
param_48 = 0.03f;
let _e720 = hmIn_f((&param_47), (&param_48));
let _e721 = ((_e706 * smoothstep(-0.01f, (0.02f + (_e707 * _e697)), _e711)) * _e720);
let _e724 = clamp((_e576 / max(_e693, 0.001f)), -1f, 1f);
param_49 = _e724;
let _e726 = hmArc_f((&param_49));
side = ((_e566 * _e724) - (_e560 * _e726));
let _e730 = side[0u];
let _e733 = side[1u];
let _e735 = normalize(vec3<f32>(_e730, (_e691 - _e655), _e733));
param_50 = (_e523 + (_e532 * _e697));
param_51 = _e735;
param_52 = 1f;
param_53 = _e697;
let _e738 = hmLeaf_f((&param_50), (&param_51), (&param_52), (&param_53));
let _e740 = local_7;
let _e745 = hmAmb;
param_54 = 1f;
param_55 = 0f;
let _e748 = local_8;
param_56 = _e748;
let _e749 = hmOff_f((&param_54), (&param_55), (&param_56));
let _e751 = hmNap;
let _e755 = hmK;
let _e758 = given.uKind[_e755];
let _e759 = hmK;
let _e762 = given.uKind[_e759];
let _e764 = hmK;
param_57 = _e764;
let _e765 = hmLv_f((&param_57));
let _e767 = hmNap;
let _e769 = hmSun;
let _e776 = given.uEnergy;
let _e781 = hmHaze;
let _e783 = hmFog;
param_58 = ((((_e697 - 6f) + (5f * _e783)) * _e543) * 1.3f);
let _e788 = hmFar_f((&param_58));
local_23 = (_e599 + (mix((((_e738 * (0.5f + (0.5f * smoothstep(0f, 0.7f, _e740)))) + (((_e745 * vec3<f32>(0.05f, 0.045f, 0.03f)) * _e749) * (0.5f + _e751))) + ((((_e758 * _e762) * _e765) * (0.05f + ((0.2f * _e767) * smoothstep(-0.4f, 0.7f, dot(_e735, _e769))))) * (0.5f + _e776))), _e781, vec3(_e788)) * (_e601 * _e721)));
local_24 = (_e601 * (1f - _e721));
continue;
} else {
break;
}
continuing {
let _e1446 = local_23;
phi_7059_ = _e1446;
let _e1449 = local_24;
phi_7054_ = _e1449;
phi_7038_ = (_e603 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1437 = local_21;
phi_6981_ = _e1437;
let _e1440 = local_22;
phi_6958_ = _e1440;
phi_6957_ = (_e549 + 1i);
}
}
let _e798 = ro_1[1u];
let _e800 = rd_1[1u];
let _e803 = (_e798 / max(-(_e800), 0.001f));
let _e805 = (_e523 + (_e532 * _e803));
P_1 = _e805;
let _e807 = P_1[0u];
let _e809 = P_1[2u];
param_59 = _e809;
let _e810 = hmBank_f((&param_59));
let _e811 = (_e807 - _e810);
let _e812 = hmPx;
let _e815 = (0.02f + ((_e812 * _e803) * 2f));
let _e816 = rd_1[1u];
let _e817 = (_e816 < 0f);
phi_4477_ = _e817;
if _e817 {
let _e818 = P_1[2u];
phi_4477_ = (_e818 < 38f);
}
let _e821 = phi_4477_;
if _e821 {
param_60 = 35.5f;
param_61 = 35f;
let _e825 = P_1[2u];
param_62 = _e825;
let _e826 = hmOff_f((&param_60), (&param_61), (&param_62));
phi_6959_ = (smoothstep(0f, _e815, min(_e811, (2.7f - _e811))) * _e826);
} else {
phi_6959_ = 0f;
}
let _e829 = phi_6959_;
let _e832 = given.uOwn[6i];
let _e833 = (_e832 > 0f);
phi_6963_ = _e829;
if (_e833 && _e821) {
param_63 = ((_e805.xz * vec2<f32>(0.5f, 0.35f)) + vec2<f32>(4f, 4f));
let _e841 = hmNoise_f((&param_63));
phi_6963_ = max(_e829, smoothstep(0f, 0.03f, (((max(_e832, 0f) * 1.2f) - 0.1f) - _e841)));
}
let _e846 = phi_6963_;
let _e848 = local_9;
let _e1490 = local_30;
phi_4534_ = _e1490;
if _e848 {
phi_4534_ = (!(_e821) || (_e846 > 0f));
}
let _e853 = phi_4534_;
phi_6989_ = vec3<f32>(0f, 0f, 0f);
phi_6964_ = select(1i, 0i, _e853);
loop {
let _e856 = phi_6989_;
let _e858 = phi_6964_;
local_34 = _e856;
if (_e858 < 1i) {
rr = _e532;
let _e860 = P_1[0u];
let _e862 = P_1[2u];
let _e865 = given.uTime;
param_64 = vec2<f32>((_e860 * 3f), ((_e862 * 1.6f) - (_e865 * 0.16f)));
let _e869 = hmNoise_f((&param_64));
let _e871 = P_1[0u];
let _e875 = P_1[2u];
param_65 = vec2<f32>(((_e871 * 9f) + (_e865 * 0.1f)), (_e875 * 4f));
let _e878 = hmNoise_f((&param_65));
let _e881 = ((_e869 - 0.5f) + (0.6f * (_e878 - 0.5f)));
if _e821 {
let _e882 = rd_1[1u];
let _e886 = given.uMid;
rr[1u] = (abs(_e882) + ((_e881 * 0.05f) * (0.4f + _e886)));
let _e893 = rr[0u];
rr[0u] = (_e893 + (_e881 * 0.02f));
}
let _e895 = hmPx;
param_66 = _e523;
let _e898 = rr;
param_67 = _e898;
param_68 = (_e895 * select(1.5f, 6f, _e821));
let _e899 = hmEnd_f((&param_66), (&param_67), (&param_68));
phi_7119_ = _e899;
if _e821 {
let _e900 = hmAmb;
let _e902 = rd_1[1u];
let _e910 = mix((vec3<f32>(0.05f, 0.09f, 0.09f) * _e900), _e899, vec3((0.5f + (0.35f * clamp((1f - (2f * abs(_e902))), 0f, 1f)))));
phi_7032_ = _e910;
if _e833 {
phi_7037_ = 1f;
phi_7031_ = _e910;
phi_7030_ = 0i;
loop {
let _e912 = phi_7037_;
let _e914 = phi_7031_;
let _e916 = phi_7030_;
local_10 = _e914;
if (_e916 < 7i) {
param_69 = _e916;
let _e918 = hmPick_f((&param_69));
let _e920 = (_e918 - _e805.xz);
let _e922 = (length(_e920) + 0.001f);
let _e924 = (_e920 / vec2(_e922));
to_1 = _e924;
let _e925 = rr;
let _e926 = _e925.xz;
let _e928 = max(dot(_e926, _e924), 0.05f);
let _e930 = to_1[1u];
let _e932 = to_1[0u];
let _e937 = ((dot(_e926, vec2<f32>(_e930, -(_e932))) * _e922) / _e928);
let _e939 = rr[1u];
param_70 = ((_e939 * _e922) / _e928);
let _e943 = hmTall;
param_71 = _e943;
let _e944 = hmW;
param_72 = _e944;
let _e945 = hmKind;
param_73 = _e945;
let _e946 = hmBody_f((&param_70), (&param_71), (&param_72), (&param_73));
let _e948 = hmPx;
param_74 = (abs(_e937) - _e946);
param_75 = (0.03f + (_e948 * (_e803 + _e922)));
let _e952 = hmIn_f((&param_74), (&param_75));
let _e953 = (_e952 * _e912);
let _e954 = hmRust;
let _e957 = hmSnow;
let _e960 = hmAmb;
let _e962 = hmSunC;
let _e965 = hmW;
let _e969 = hmSun[0u];
let _e977 = hmK;
let _e980 = given.uKind[_e977];
let _e981 = hmK;
let _e984 = given.uKind[_e981];
let _e986 = hmK;
param_76 = _e986;
let _e987 = hmLv_f((&param_76));
let _e991 = given.uEnergy;
local_32 = (_e912 * (1f - _e953));
local_33 = mix(_e914, (((mix(mix(vec3<f32>(0.05f, 0.085f, 0.035f), vec3<f32>(0.24f, 0.08f, 0.02f), vec3(_e954)), vec3<f32>(0.5f, 0.5f, 0.5f), vec3(_e957)) * ((_e960 * 0.5f) + ((_e962 * 0.35f) * clamp((0.5f + (((0.6f * _e937) / max(_e965, 0.1f)) * sign(_e969))), 0f, 1f)))) + ((((_e980 * _e984) * _e987) * 0.12f) * (0.5f + _e991))) * 0.85f), vec3(_e953));
continue;
} else {
break;
}
continuing {
let _e1497 = local_32;
phi_7037_ = _e1497;
let _e1500 = local_33;
phi_7031_ = _e1500;
phi_7030_ = (_e916 + 1i);
}
}
let _e1001 = P_1[0u];
let _e1004 = P_1[2u];
param_77 = vec2<f32>((0.5f + (_e1001 * 0.0625f)), (1.07f - (_e1004 * 0.033333335f)));
let _e1008 = piece_f((&param_77));
let _e1011 = given.uEnergy;
let _e1018 = local_10;
let _e1024 = given.uHits;
let _e1027 = (length((_e805.xz - vec2<f32>(0.8f, 6.5f))) - (7f * (1f - _e1024)));
let _e1028 = hmAmb;
let _e1029 = hmSunC;
param_78 = ((_e1027 * _e1027) * 30f);
let _e1035 = hmBell_f((&param_78));
phi_7032_ = ((_e1018 + ((_e1008.xyz * (0.12f + (0.3f * _e1011))) * max(_e832, 0f))) + ((((_e1028 + (_e1029 * 0.2f)) * _e1024) * _e1035) * 0.5f));
}
let _e1040 = phi_7032_;
let _e1041 = P_1[2u];
let _e1044 = given.uLoop;
let _e1048 = ((_e1041 - 16f) + (9f * cos((6.2831855f * _e1044))));
let _e1051 = given.uKind[0i];
let _e1053 = given.uDrone;
let _e1058 = hmSunC;
param_79 = ((_e1048 * _e1048) * 0.2f);
let _e1062 = hmBell_f((&param_79));
let _e1064 = given.uKeys;
phi_7119_ = (_e1040 + ((((_e1051 * _e1053) * 0.12f) * (0.6f + _e881)) + (((_e1058 * 0.5f) * (_e1062 + _e1064)) * smoothstep(0.1f, 0.5f, _e881))));
}
let _e1072 = phi_7119_;
local_31 = _e1072;
continue;
} else {
break;
}
continuing {
let _e1493 = local_31;
phi_6989_ = _e1493;
phi_6964_ = (_e858 + 1i);
}
}
let _e1075 = local_11;
let _e1508 = local_34;
phi_6988_ = _e1508;
phi_6969_ = select(1i, 0i, ((_e1075 && _e821) && (_e846 < 1f)));
loop {
let _e1081 = phi_6988_;
let _e1083 = phi_6969_;
local_41 = _e1081;
if (_e1083 < 1i) {
let _e1085 = _e805.xz;
param_80 = (_e1085 * vec2<f32>(1.3f, 0.8f));
let _e1087 = hmNoise_f((&param_80));
param_81 = (_e1085 * 34f);
let _e1089 = hmNoise_f((&param_81));
let _e1094 = mix(0.5f, _e1089, (1f / (1f + ((0.02f * _e803) * _e803))));
let _e1095 = (0.2f * _e1087);
let _e1100 = hmRust;
let _e1108 = max(-(_e832), 0f);
let _e1109 = hmDry;
let _e1114 = P_1[0u];
let _e1122 = hmDry;
param_82 = max((-0.32f - _e811), (_e811 - 3.02f));
param_83 = _e815;
let _e1128 = hmIn_f((&param_82), (&param_83));
let _e1133 = hmSnow;
let _e1134 = hmDry;
let _e1140 = hmSun;
let _e1142 = normalize(_e1140.xz);
to_2 = _e1142;
let _e1144 = hmSun[1u];
let _e1145 = hmSun;
let _e1148 = (_e1144 / length(_e1145.xz));
phi_7015_ = vec3<f32>(0f, 0f, 0f);
phi_7014_ = 1f;
phi_7012_ = 0i;
loop {
let _e1150 = phi_7015_;
let _e1152 = phi_7014_;
let _e1154 = phi_7012_;
local_13 = _e1152;
local_14 = _e1152;
local_15 = _e1150;
if (_e1154 < 7i) {
param_84 = _e1154;
let _e1156 = hmPick_f((&param_84));
let _e1157 = (_e1156 - _e1085);
let _e1158 = dot(_e1157, _e1142);
let _e1160 = to_2[1u];
let _e1162 = to_2[0u];
let _e1166 = abs(dot(_e1157, vec2<f32>(_e1160, -(_e1162))));
let _e1167 = hmW;
let _e1169 = (_e1158 > -(_e1167));
phi_5027_ = _e1169;
if _e1169 {
let _e1171 = hmTall;
phi_5027_ = ((_e1158 * _e1148) < _e1171);
}
let _e1174 = phi_5027_;
phi_5034_ = _e1174;
if _e1174 {
let _e1175 = hmW;
phi_5034_ = (_e1166 < (_e1175 * 1.2f));
}
let _e1179 = phi_5034_;
phi_7027_ = _e1150;
phi_7021_ = _e1152;
phi_7020_ = select(1i, 0i, _e1179);
loop {
let _e1182 = phi_7027_;
let _e1184 = phi_7021_;
let _e1186 = phi_7020_;
local_36 = _e1182;
local_12 = _e1184;
if (_e1186 < 1i) {
let _e1191 = hmFog;
param_85 = max((_e1158 * _e1148), 0f);
let _e1197 = hmTall;
param_86 = _e1197;
let _e1198 = hmW;
param_87 = _e1198;
let _e1199 = hmKind;
param_88 = _e1199;
let _e1200 = hmBody_f((&param_85), (&param_86), (&param_87), (&param_88));
param_89 = (_e1166 - _e1200);
param_90 = ((0.015f + (0.03f * max(_e1158, 0f))) * (1f + (4f * _e1191)));
let _e1202 = hmIn_f((&param_89), (&param_90));
let _e1203 = hmW;
let _e1206 = (_e1202 * smoothstep(-(_e1203), 0f, _e1158));
let _e1209 = hmK;
let _e1212 = given.uKind[_e1209];
let _e1213 = hmK;
param_91 = _e1213;
let _e1214 = hmLv_f((&param_91));
local_38 = (_e1182 + ((_e1212 * _e1214) * _e1206));
local_39 = (_e1184 * (1f - _e1206));
continue;
} else {
break;
}
continuing {
let _e1523 = local_38;
phi_7027_ = _e1523;
let _e1526 = local_39;
phi_7021_ = _e1526;
phi_7020_ = (_e1186 + 1i);
}
}
let _e1220 = hmW;
let _e1221 = hmW;
param_92 = (2f * max(((dot(_e1157, _e1157) / (_e1220 * _e1221)) - 0.8f), 0f));
let _e1227 = hmBell_f((&param_92));
let _e1231 = local_12;
local_37 = (_e1231 * (1f - (0.45f * _e1227)));
continue;
} else {
break;
}
continuing {
let _e1514 = local_36;
phi_7015_ = _e1514;
let _e1517 = local_37;
phi_7014_ = _e1517;
phi_7012_ = (_e1154 + 1i);
}
}
let _e1234 = P_1[0u];
let _e1237 = P_1[2u];
param_93 = vec2<f32>((0.5f + (_e1234 * 0.0625f)), (1.07f - (_e1237 * 0.033333335f)));
let _e1241 = piece_f((&param_93));
let _e1243 = hmAmb;
let _e1244 = hmFog;
let _e1248 = hmSunC;
let _e1250 = local_13;
let _e1255 = local_14;
let _e1260 = local_15;
let _e1263 = given.uEnergy;
let _e1269 = P_1[2u];
let _e1271 = given.uCue;
let _e1273 = (_e1269 - mix(34f, 2f, _e1271));
param_94 = ((_e1273 * _e1273) * 0.03f);
let _e1277 = hmBell_f((&param_94));
let _e1281 = hmHaze;
param_95 = (((_e803 - 6f) * _e543) * 1.3f);
let _e1285 = hmFar_f((&param_95));
local_35 = mix(mix(((mix(mix(mix(mix((vec3<f32>(0.62f, 0.54f, 0.43f) * ((0.78f + _e1095) + (0.3f * _e1094))), (mix(vec3<f32>(0.6f, 0.4f, 0.24f), vec3<f32>(0.6f, 0.24f, 0.12f), vec3(_e1100)) * ((0.8f + _e1095) + (0.12f * _e1094))), vec3((_e1108 * (1f - _e1109)))), (vec3<f32>(0.13f, 0.19f, 0.06f) * (0.9f + (0.5f * clamp((4f * sin((_e1114 * 2.6f))), 0f, 1f)))), vec3(_e1122)), vec3<f32>(0.75f, 0.72f, 0.66f), vec3(_e1128)), (vec3<f32>(0.85f, 0.87f, 0.9f) * (0.85f + _e1095)), vec3((_e1133 * (1f - (_e1108 * _e1134))))) * (((_e1243 * (0.3f + (0.2f * _e1244))) + ((_e1248 * _e1250) * 0.52f)) + ((_e1260 + (_e1241.xyz * (0.4f + (0.6f * _e1255)))) * (0.25f + (0.5f * _e1263))))) * (1f + ((0.8f * _e1271) * _e1277))), _e1281, vec3(_e1285)), _e1081, vec3(_e846));
continue;
} else {
break;
}
continuing {
let _e1510 = local_35;
phi_6988_ = _e1510;
phi_6969_ = (_e1083 + 1i);
}
}
let _e1292 = local_16;
let _e1535 = local_40;
phi_5200_ = _e1535;
if _e1292 {
let _e1293 = (*p_3)[0u];
let _e1296 = given.uOwn[7i];
phi_5200_ = (_e1293 > (0.05f - (0.3f * max(_e1296, 0f))));
}
let _e1302 = phi_5200_;
phi_5206_ = _e1302;
if _e1302 {
let _e1303 = (*p_3)[1u];
phi_5206_ = (_e1303 < 0.4f);
}
let _e1306 = phi_5206_;
let _e1539 = local_41;
phi_6985_ = _e1539;
phi_6971_ = select(1i, 0i, _e1306);
loop {
let _e1309 = phi_6985_;
let _e1311 = phi_6971_;
local_18 = _e1309;
if (_e1311 < 1i) {
let _e1313 = (*p_3)[0u];
let _e1315 = (*p_3)[1u];
let _e1318 = given.uTime;
param_96 = vec2<f32>((_e1313 * 150f), ((_e1315 * 60f) - (_e1318 * 0.6f)));
let _e1322 = hmNoise_f((&param_96));
phi_7010_ = _e1309;
phi_6995_ = 0i;
loop {
let _e1326 = phi_7010_;
let _e1328 = phi_6995_;
local_42 = _e1326;
if (_e1328 < 17i) {
let _e1330 = (_e1328 == 16i);
if _e1330 {
phi_6997_ = 34f;
} else {
phi_6997_ = (32f - (1.55f * f32(_e1328)));
}
let _e1335 = phi_6997_;
if _e1330 {
let _e1337 = given.uCue;
param_97 = _e1337;
let _e1338 = hmHump_f((&param_97));
phi_6999_ = (5.2f + (2.5f * _e1338));
} else {
let _e1343 = given.uBands[_e1328];
phi_6999_ = (0.35f + (1.5f * _e1343));
}
let _e1347 = phi_6999_;
let _e1349 = rd_1[2u];
param_98 = _e1335;
let _e1354 = hmBank_f((&param_98));
let _e1357 = ((_e523 + (_e532 * (_e1335 / _e1349))).xy - vec2<f32>((_e1354 + 1.35f), 0f));
q_1 = _e1357;
let _e1359 = q_1[0u];
let _e1361 = (abs(_e1359) < 1.3f);
phi_5301_ = _e1361;
if _e1361 {
let _e1363 = q_1[1u];
phi_5301_ = (_e1363 < _e1347);
}
let _e1366 = phi_5301_;
phi_5307_ = _e1366;
if _e1366 {
let _e1368 = q_1[1u];
phi_5307_ = (_e1368 > 0f);
}
let _e1371 = phi_5307_;
phi_7005_ = _e1326;
phi_7000_ = select(1i, 0i, _e1371);
loop {
let _e1374 = phi_7005_;
let _e1376 = phi_7000_;
local_17 = _e1374;
local_45 = _e1374;
if (_e1376 < 1i) {
let _e1379 = q_1[1u];
let _e1380 = (_e1379 / _e1347);
let _e1385 = hmPx;
let _e1388 = ((select(0.035f, 0.12f, _e1330) * (1f + (2f * _e1380))) + ((_e1385 * _e1335) * 0.7f));
let _e1389 = q_1[0u];
let _e1390 = q_1[0u];
param_99 = ((_e1389 * _e1390) / (_e1388 * _e1388));
let _e1394 = hmBell_f((&param_99));
param_100 = 1f;
param_101 = 0.75f;
param_102 = _e1380;
let _e1395 = hmOff_f((&param_100), (&param_101), (&param_102));
let _e1398 = hmAmb;
let _e1400 = hmSunC;
local_44 = mix(_e1374, ((_e1398 * 0.75f) + (_e1400 * 0.35f)), vec3(clamp(((_e1394 * _e1395) * (0.6f + (0.6f * _e1322))), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e1553 = local_44;
phi_7005_ = _e1553;
phi_7000_ = (_e1376 + 1i);
}
}
let _e1558 = local_45;
phi_7126_ = _e1558;
if (_e1328 == 12i) {
let _e1410 = given.uKind[4i];
let _e1413 = given.uHits;
param_103 = (dot(_e1357, _e1357) * 0.5f);
let _e1417 = hmBell_f((&param_103));
let _e1421 = local_17;
phi_7126_ = (_e1421 + (((mix(vec3<f32>(1f, 1f, 1f), _e1410, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1413) * _e1417) * 2.4f));
}
let _e1424 = phi_7126_;
local_43 = _e1424;
continue;
} else {
break;
}
continuing {
let _e1545 = local_43;
phi_7010_ = _e1545;
phi_6995_ = (_e1328 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1541 = local_42;
phi_6985_ = _e1541;
phi_6971_ = (_e1311 + 1i);
}
}
let _e1428 = local_18;
let _e1430 = local_19;
let _e1433 = local_20;
return (_e1433 + (_e1428 * _e1430));
}
fn hmPavilion_f(u_1: ptr<function, f32>, v: ptr<function, f32>, px: ptr<function, f32>) -> vec4<f32> {
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var phi_6233_: f32;
var phi_6232_: vec3<f32>;
var phi_6231_: i32;
var local_46: vec3<f32>;
var local_47: f32;
var local_48: f32;
var local_49: vec3<f32>;
let _e441 = (*u_1);
let _e442 = abs(_e441);
let _e443 = (*v);
let _e445 = (*v);
param_104 = max((_e443 - 1.5f), (0.2f - _e445));
let _e448 = (*px);
param_105 = _e448;
let _e449 = hmIn_f((&param_104), (&param_105));
param_106 = (_e442 - 0.86f);
let _e451 = (*px);
param_107 = _e451;
let _e452 = hmIn_f((&param_106), (&param_107));
let _e454 = hmAmb;
let _e457 = given.uMic;
let _e461 = given.uCue;
let _e464 = hmNight;
let _e468 = (*u_1);
let _e469 = (*u_1);
let _e471 = (*v);
let _e473 = (*v);
param_108 = ((_e468 * _e469) + ((_e471 - 0.8f) * (_e473 - 0.8f)));
let _e477 = hmBell_f((&param_108));
phi_6233_ = (_e452 * _e449);
phi_6232_ = ((_e454 * 0.13f) + ((vec3<f32>(1f, 0.6f, 0.25f) * (((0.12f + (0.8f * _e457)) + (0.7f * _e461)) + (0.9f * _e464))) * _e477));
phi_6231_ = 0i;
loop {
let _e481 = phi_6233_;
let _e483 = phi_6232_;
let _e485 = phi_6231_;
local_46 = _e483;
local_47 = _e481;
if (_e485 < 6i) {
let _e487 = (*u_1);
let _e493 = (_e487 - (0.95f * sin(((f32(_e485) - 2.5f) * 0.52f))));
param_109 = (abs(_e493) - 0.085f);
let _e496 = (*px);
param_110 = _e496;
let _e497 = hmIn_f((&param_109), (&param_110));
let _e498 = (_e497 * _e449);
let _e499 = hmAmb;
let _e501 = hmSunC;
local_48 = max(_e481, _e498);
local_49 = mix(_e483, (vec3<f32>(0.9f, 0.85f, 0.76f) * ((_e499 * 0.42f) + ((_e501 * 0.5f) * smoothstep(-0.06f, 0.08f, -(_e493))))), vec3(_e498));
continue;
} else {
break;
}
continuing {
let _e575 = local_48;
phi_6233_ = _e575;
let _e578 = local_49;
phi_6232_ = _e578;
phi_6231_ = (_e485 + 1i);
}
}
let _e513 = (*v);
let _e519 = (*v);
let _e525 = (*u_1);
let _e526 = (*v);
let _e532 = (*v);
let _e535 = (*u_1);
let _e536 = (*v);
param_111 = min(min(max((_e442 - 1.15f), (abs((_e513 - 0.04f)) - 0.16f)), max((_e442 - 1.08f), (abs((_e519 - 1.6f)) - 0.12f))), min(max((length(vec2<f32>(_e525, ((_e526 - 1.72f) * 1.18f))) - 0.97f), (1.7f - _e532)), (length(vec2<f32>(_e535, ((_e536 - 2.6f) * 0.6f))) - 0.09f)));
let _e544 = (*px);
param_112 = _e544;
let _e545 = hmIn_f((&param_111), (&param_112));
let _e546 = hmAmb;
let _e548 = hmSunC;
let _e550 = (*u_1);
let _e557 = (*v);
let _e564 = local_46;
let _e565 = mix(_e564, ((vec3<f32>(0.9f, 0.85f, 0.76f) * ((_e546 * 0.42f) + ((_e548 * 0.7f) * smoothstep(-0.35f, 1f, (_e550 * -0.9f))))) * select(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.86f, 0.92f), vec3((_e557 > 1.72f)))), vec3(_e545));
let _e567 = local_47;
return vec4<f32>(_e565.x, _e565.y, _e565.z, max(_e567, _e545));
}
fn hmAngle_f(v_1: ptr<function, vec2<f32>>) -> f32 {
var b: vec2<f32>;
var phi_6215_: f32;
var phi_6216_: f32;
var phi_6217_: f32;
let _e431 = (*v_1);
b = abs(_e431);
let _e434 = b[0u];
let _e436 = b[1u];
let _e438 = b[0u];
let _e439 = b[1u];
let _e442 = (min(_e434, _e436) / max(max(_e438, _e439), 0.0001f));
let _e443 = (_e442 * _e442);
let _e450 = (((((((-0.046496473f * _e443) + 0.15931422f) * _e443) - 0.32762277f) * _e443) * _e442) + _e442);
let _e451 = b[1u];
let _e452 = b[0u];
if (_e451 > _e452) {
phi_6215_ = (1.5707964f - _e450);
} else {
phi_6215_ = _e450;
}
let _e456 = phi_6215_;
let _e458 = (*v_1)[0u];
if (_e458 < 0f) {
phi_6216_ = (3.1415927f - _e456);
} else {
phi_6216_ = _e456;
}
let _e462 = phi_6216_;
let _e464 = (*v_1)[1u];
if (_e464 < 0f) {
phi_6217_ = -(_e462);
} else {
phi_6217_ = _e462;
}
let _e468 = phi_6217_;
return _e468;
}
fn hmGate_f(k_1: ptr<function, f32>) -> f32 {
let _e430 = (*k_1);
let _e435 = (*k_1);
return (select(1.5f, -1.5f, (fract((_e430 * 0.5f)) < 0.25f)) / _e435);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e430 = (*a);
let _e431 = cos(_e430);
let _e432 = (*a);
let _e433 = sin(_e432);
return mat2x2<f32>(vec2<f32>(_e431, -(_e433)), vec2<f32>(_e433, _e431));
}
fn hmShape_f(d_1: ptr<function, vec2<f32>>, a_1: ptr<function, f32>) -> f32 {
var m_1: vec2<f32>;
var param_113: f32;
var phi_6214_: f32;
var phi_6213_: i32;
var local_50: f32;
var local_51: f32;
let _e435 = given.uOwn[2i];
phi_6214_ = 1f;
phi_6213_ = select(1i, 0i, (_e435 != 0f));
loop {
let _e439 = phi_6214_;
let _e441 = phi_6213_;
local_50 = _e439;
if (_e441 < 1i) {
param_113 = 0.5f;
let _e443 = rot_f((&param_113));
let _e444 = (*d_1);
let _e445 = (_e443 * _e444);
let _e446 = (_e445 * _e445);
m_1 = (_e446 * _e446);
let _e449 = m_1[0u];
let _e451 = m_1[1u];
let _e456 = hmSq;
let _e458 = hmWind;
let _e460 = (*a_1);
local_51 = (mix(1f, (1.12f * sqrt(sqrt((_e449 + _e451)))), _e456) * (1f + ((0.085f * _e458) * cos((_e460 * 7f)))));
continue;
} else {
break;
}
continuing {
let _e471 = local_51;
phi_6214_ = _e471;
phi_6213_ = (_e441 + 1i);
}
}
let _e468 = local_50;
return _e468;
}
fn hmPlan_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: f32;
var w_2: vec4<f32>;
var param_117: f32;
var m_2: vec2<f32>;
var phi_6218_: f32;
var phi_6219_: f32;
var phi_6220_: f32;
var phi_794_: bool;
var phi_6222_: f32;
let _e436 = (*q_2);
let _e438 = (length(_e436) + 0.0001f);
let _e440 = (*q_2)[1u];
let _e443 = (*q_2)[0u];
param_114 = vec2<f32>(-(_e440), _e443);
let _e445 = hmAngle_f((&param_114));
let _e446 = (*q_2);
param_115 = (_e446 / vec2(_e438));
param_116 = _e445;
let _e449 = hmShape_f((&param_115), (&param_116));
let _e450 = (_e438 * _e449);
let _e453 = given.uOwn[7i];
let _e454 = (_e453 == 0f);
if _e454 {
phi_6218_ = 2.3f;
} else {
phi_6218_ = (16.1f / floor((7.5f + (select(3f, 5f, (_e453 > 0f)) * _e453))));
}
let _e462 = phi_6218_;
let _e470 = floor((7.5f + (select(3f, 5f, (_e453 > 0f)) * _e453)));
let _e471 = clamp(floor(((_e450 / _e462) + 0.5f)), 2f, _e470);
if _e454 {
phi_6219_ = 2.3f;
} else {
phi_6219_ = (16.1f / _e470);
}
let _e474 = phi_6219_;
let _e477 = max(floor((_e450 / _e474)), 1f);
let _e481 = select(-1f, 1f, (fract((_e477 * 0.5f)) < 0.25f));
param_117 = _e471;
let _e482 = hmGate_f((&param_117));
let _e497 = (vec4<f32>(_e482, (0.9f + (2f * fract((_e471 * 0.618f)))), (_e481 * (0.45f + (1f / _e477))), (-(_e481) * (2f + fract((_e477 * 0.618f))))) - vec4(_e445));
w_2 = (abs((_e497 - (floor(((_e497 * vec4<f32>(0.15915494f, 0.15915494f, 0.15915494f, 0.15915494f)) + vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f))) * 6.2831855f))) * _e450);
if _e454 {
phi_6220_ = 2.3f;
} else {
phi_6220_ = (16.1f / _e470);
}
let _e507 = phi_6220_;
let _e511 = hmThick;
let _e514 = w_2[0u];
let _e516 = w_2[1u];
let _e520 = (vec2<f32>((abs((_e450 - (_e471 * _e507))) - _e511), (0.85f - min(_e514, _e516))) + vec2<f32>(0.14f, 0.14f));
m_2 = _e520;
let _e522 = m_2[0u];
let _e524 = m_2[1u];
let _e529 = (min(max(_e522, _e524), 0f) + length(max(_e520, vec2<f32>(0f, 0f))));
let _e530 = (_e477 > 1.5f);
phi_794_ = _e530;
if _e530 {
phi_794_ = (_e477 < _e470);
}
let _e533 = phi_794_;
phi_6222_ = _e529;
if _e533 {
let _e535 = w_2[2u];
let _e537 = w_2[3u];
let _e539 = hmThick;
phi_6222_ = min(_e529, ((min(_e535, _e537) - _e539) + 0.14f));
}
let _e544 = phi_6222_;
return (_e544 - 0.14f);
}
fn hmMaze_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var rd_2: vec3<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var C: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var lan: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var P_2: vec3<f32>;
var g: vec2<f32>;
var qm: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var dir: vec2<f32>;
var at: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var e: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: i32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var toC: vec2<f32>;
var pq: vec2<f32>;
var pv: vec4<f32>;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var phi_6264_: vec3<f32>;
var phi_6234_: i32;
var phi_6514_: vec3<f32>;
var phi_6513_: i32;
var phi_6518_: f32;
var phi_6516_: f32;
var local_52: vec3<f32>;
var phi_6235_: f32;
var phi_6236_: f32;
var phi_6444_: f32;
var phi_6419_: f32;
var phi_6415_: f32;
var phi_6397_: vec3<f32>;
var phi_6386_: f32;
var phi_6376_: f32;
var phi_6346_: bool;
var phi_6331_: vec2<f32>;
var phi_6315_: f32;
var phi_6308_: f32;
var phi_6297_: f32;
var phi_6293_: f32;
var phi_6252_: f32;
var phi_6243_: f32;
var phi_6241_: f32;
var phi_6238_: f32;
var phi_6237_: i32;
var phi_6469_: f32;
var phi_6457_: bool;
var phi_6443_: f32;
var phi_6441_: f32;
var phi_6440_: f32;
var phi_6439_: i32;
var phi_6508_: f32;
var phi_6933_: f32;
var phi_6925_: bool;
var phi_2164_: bool;
var local_53: f32;
var local_54: f32;
var phi_2174_: bool;
var phi_6525_: f32;
var local_55: f32;
var phi_6493_: f32;
var phi_6452_: i32;
var local_56: bool;
var phi_2250_: bool;
var phi_2251_: bool;
var phi_6487_: vec2<f32>;
var phi_6488_: vec2<f32>;
var local_57: f32;
var phi_6948_: f32;
var local_58: bool;
var phi_6461_: f32;
var local_59: bool;
var local_60: f32;
var phi_6471_: f32;
var local_61: f32;
var phi_6402_: f32;
var phi_6399_: vec3<f32>;
var phi_6277_: f32;
var phi_6246_: f32;
var phi_6239_: i32;
var phi_6428_: f32;
var phi_6429_: f32;
var phi_6432_: f32;
var local_62: f32;
var phi_2583_: bool;
var phi_6897_: f32;
var phi_6874_: vec3<f32>;
var phi_6640_: f32;
var phi_6564_: f32;
var local_63: f32;
var local_64: f32;
var phi_6336_: vec3<f32>;
var phi_6270_: vec3<f32>;
var phi_6244_: i32;
var local_65: f32;
var local_66: f32;
var local_67: vec3<f32>;
var local_68: f32;
var local_69: vec3<f32>;
var local_70: f32;
var local_71: f32;
var local_72: f32;
var local_73: f32;
var local_74: f32;
var phi_6410_: vec3<f32>;
var phi_6409_: vec3<f32>;
var local_75: bool;
var local_76: f32;
var local_77: f32;
var local_78: f32;
var local_79: vec2<f32>;
var local_80: bool;
var local_81: f32;
var local_82: f32;
var local_83: f32;
var phi_6420_: f32;
var local_84: f32;
var local_85: bool;
var phi_6424_: f32;
var phi_6793_: vec3<f32>;
var phi_6616_: vec3<f32>;
var phi_6335_: vec3<f32>;
var phi_6258_: vec3<f32>;
var phi_6248_: i32;
var local_86: f32;
var local_87: f32;
var local_88: f32;
var phi_6334_: vec3<f32>;
var local_89: f32;
var local_90: f32;
var local_91: f32;
var phi_6302_: f32;
var phi_6301_: vec3<f32>;
var phi_6300_: i32;
var local_92: f32;
var local_93: f32;
var local_94: f32;
var local_95: f32;
var local_96: vec3<f32>;
var local_97: f32;
var local_98: f32;
var local_99: f32;
var local_100: f32;
var local_101: f32;
var phi_6321_: f32;
var phi_6320_: f32;
var phi_6319_: i32;
var local_102: vec2<f32>;
var local_103: f32;
var local_104: f32;
var local_105: f32;
var local_106: f32;
var local_107: vec2<f32>;
var local_108: vec2<f32>;
var phi_6348_: vec3<f32>;
var local_109: vec2<f32>;
var local_110: bool;
var local_111: f32;
var local_112: f32;
var local_113: f32;
var phi_3216_: bool;
var local_114: vec2<f32>;
var phi_6388_: vec3<f32>;
var local_115: f32;
var local_116: f32;
var local_117: f32;
var local_118: f32;
var local_119: f32;
var local_120: f32;
var phi_3344_: bool;
var phi_3351_: bool;
var phi_3358_: bool;
var phi_6254_: vec3<f32>;
var phi_6253_: i32;
var local_121: f32;
var local_122: vec3<f32>;
var local_123: f32;
var local_124: f32;
var local_125: f32;
var local_126: vec3<f32>;
var local_127: f32;
var local_128: vec3<f32>;
var local_129: vec3<f32>;
var local_130: f32;
var local_131: f32;
var local_132: f32;
var local_133: vec3<f32>;
var local_134: f32;
var local_135: f32;
var local_136: bool;
var local_137: vec2<f32>;
var local_138: f32;
var local_139: f32;
var local_140: f32;
var local_141: f32;
var local_142: f32;
var local_143: f32;
var local_144: f32;
var local_145: f32;
var local_146: f32;
var local_147: bool;
var local_148: f32;
var local_149: f32;
var local_150: f32;
var local_151: f32;
var local_152: f32;
var local_153: f32;
var local_154: vec3<f32>;
var local_155: f32;
var local_156: f32;
var local_157: vec3<f32>;
var local_158: vec3<f32>;
var local_159: vec3<f32>;
var local_160: vec3<f32>;
var local_161: vec3<f32>;
var local_162: vec3<f32>;
var local_163: vec3<f32>;
var local_164: f32;
var local_165: vec3<f32>;
var local_166: f32;
var local_167: f32;
var local_168: vec3<f32>;
var local_169: vec3<f32>;
let _e543 = given.uOwn[3i];
param_118 = _e543;
param_119 = 2.1f;
param_120 = 7f;
let _e544 = hmOwn_f((&param_118), (&param_119), (&param_120));
let _e546 = vec3<f32>(0f, (6f + _e544), 0f);
ro_2 = _e546;
let _e547 = (*p_4);
rd_2 = normalize(vec3<f32>(_e547.x, _e547.y, 1.1f));
param_121 = _e543;
param_122 = 0.12f;
param_123 = 0.24f;
let _e552 = hmOwn_f((&param_121), (&param_122), (&param_123));
param_124 = (-0.335f - _e552);
let _e554 = rot_f((&param_124));
let _e555 = rd_2;
let _e557 = (_e554 * _e555.yz);
rd_2[1u] = _e557.x;
rd_2[2u] = _e557.y;
let _e563 = given.uTravel;
let _e568 = given.uTime;
param_125 = ((0.05f * sin((_e563 * 0.025f))) + (0.02f * sin((_e568 * 0.02f))));
let _e573 = rot_f((&param_125));
let _e574 = rd_2;
let _e576 = (_e573 * _e574.xz);
rd_2[0u] = _e576.x;
rd_2[2u] = _e576.y;
C = vec2<f32>(3.3f, 15.6f);
let _e582 = given.uRes[1u];
hmPx = (0.91f / _e582);
let _e586 = given.uOwn[5i];
param_126 = _e586;
param_127 = 0.16f;
param_128 = 0.24f;
let _e587 = hmOwn_f((&param_126), (&param_127), (&param_128));
hmThick = (0.4f + _e587);
let _e589 = hmHaze;
let _e591 = given.uPad;
let _e595 = hmSunC;
param_129 = 0.35f;
param_130 = -0.75f;
let _e597 = rd_2[0u];
param_131 = _e597;
let _e598 = hmOff_f((&param_129), (&param_130), (&param_131));
let _e600 = ((_e589 * (0.8f + (0.2f * _e591))) + ((_e595 * 0.32f) * _e598));
let _e602 = given.uSpace;
let _e607 = given.uOwn[4i];
let _e609 = ((0.01f + (0.02f * _e602)) + (0.008f * _e607));
let _e610 = rd_2;
let _e612 = length(_e610.xz);
let _e613 = rd_2[1u];
let _e614 = (_e613 / _e612);
phi_6264_ = _e600;
phi_6234_ = select(1i, 0i, (_e614 > -0.065f));
loop {
let _e618 = phi_6264_;
let _e620 = phi_6234_;
local_162 = _e618;
if (_e620 < 1i) {
let _e622 = hmAmb;
phi_6514_ = mix(_e600, (_e622 * vec3<f32>(0.6f, 0.72f, 0.9f)), vec3((0.6f * smoothstep(0.03f, 0.5f, _e614))));
phi_6513_ = 0i;
loop {
let _e629 = phi_6514_;
let _e631 = phi_6513_;
local_52 = _e629;
if (_e631 < 3i) {
let _e633 = f32(_e631);
let _e634 = rd_2[0u];
let _e635 = rd_2[2u];
let _e641 = (((_e634 / _e635) * (26f - (6f * _e633))) + (_e633 * 13.3f));
let _e643 = (0.09f - (0.045f * _e633));
param_132 = vec2<f32>((_e641 * 6f), (_e614 * 130f));
let _e647 = hmNoise_f((&param_132));
param_133 = vec2<f32>((_e641 * 0.8f), _e633);
let _e650 = hmNoise_f((&param_133));
param_134 = (_e641 + _e650);
let _e654 = hmCrown_f((&param_134));
let _e656 = ((_e643 + (0.02f * _e650)) + (0.02f * _e654));
let _e659 = given.uOwn[6i];
phi_6518_ = _e656;
phi_6516_ = _e647;
if (_e659 < 0f) {
param_135 = vec2<f32>((_e641 * 0.35f), (_e633 + 4f));
let _e665 = hmNoise_f((&param_135));
let _e670 = max(-(_e659), 0f);
phi_6518_ = mix(_e656, (((_e643 * 0.7f) + (0.09f * _e665)) - 0.03f), _e670);
phi_6516_ = mix(_e647, 0.5f, (0.8f * _e670));
}
let _e675 = phi_6518_;
let _e677 = phi_6516_;
let _e678 = hmAmb;
param_136 = 0f;
param_137 = -0.06f;
param_138 = (_e614 - _e643);
let _e692 = hmOff_f((&param_136), (&param_137), (&param_138));
let _e696 = hmPx;
param_139 = (_e614 - _e675);
param_140 = (_e696 * 2f);
let _e698 = hmIn_f((&param_139), (&param_140));
local_129 = mix(_e629, mix(mix(((_e678 * mix(vec3<f32>(0.1f, 0.14f, 0.13f), vec3<f32>(0.3f, 0.2f, 0.13f), vec3(max(-(_e659), 0f)))) * (0.4f + (0.9f * _e677))), _e600, vec3((0.62f - (0.17f * _e633)))), _e600, vec3(_e692)), vec3(_e698));
continue;
} else {
break;
}
continuing {
let _e1857 = local_129;
phi_6514_ = _e1857;
phi_6513_ = (_e631 + 1i);
}
}
param_141 = -0.03f;
param_142 = -0.06f;
param_143 = _e614;
let _e702 = hmOff_f((&param_141), (&param_142), (&param_143));
let _e705 = local_52;
local_128 = mix(_e705, _e600, vec3(_e702));
continue;
} else {
break;
}
continuing {
let _e1853 = local_128;
phi_6264_ = _e1853;
phi_6234_ = (_e620 + 1i);
}
}
let _e710 = given.uOwn[7i];
let _e715 = floor((7.5f + (select(3f, 5f, (_e710 > 0f)) * _e710)));
let _e719 = given.uLoop;
let _e723 = ((0.5f * (_e715 - 1f)) * (1f - cos((6.2831855f * _e719))));
let _e726 = min(floor(_e723), (_e715 - 2f));
let _e727 = (_e723 - _e726);
let _e728 = (_e715 - _e726);
if (_e728 > (_e715 - 0.5f)) {
phi_6235_ = 0f;
} else {
param_144 = (_e728 + 1f);
let _e732 = hmGate_f((&param_144));
phi_6235_ = _e732;
}
let _e734 = phi_6235_;
param_145 = _e728;
let _e735 = hmGate_f((&param_145));
let _e737 = mix(_e734, _e735, smoothstep(0f, 0.8f, _e727));
lan = vec2<f32>(sin(_e737), -(cos(_e737)));
let _e745 = (_e710 == 0f);
if _e745 {
phi_6236_ = 2.3f;
} else {
phi_6236_ = (16.1f / _e715);
}
let _e748 = phi_6236_;
let _e750 = lan;
param_146 = _e750;
param_147 = _e737;
let _e751 = hmShape_f((&param_146), (&param_147));
let _e753 = lan;
lan = (_e753 * ((((_e728 + 0.5f) - smoothstep(0.8f, 1f, _e727)) * _e748) / _e751));
let _e756 = given.uEnergy;
let _e760 = given.uLevel;
let _e763 = hmNight;
let _e766 = (vec3<f32>(1.5f, 0.66f, 0.16f) * (((0.4f + (0.35f * _e756)) + (0.5f * _e760)) + (1.3f * _e763)));
let _e767 = rd_2[1u];
let _e769 = max(-(_e767), 0.05f);
let _e771 = ro_2[1u];
let _e773 = exp2((-0.8f * _e710));
let _e774 = (1.5f * _e773);
let _e776 = ((_e771 - _e774) / _e769);
let _e777 = _e546.xz;
let _e778 = rd_2;
let _e782 = ((_e777 + (_e778.xz * _e776)) - vec2<f32>(3.3f, 15.6f));
let _e783 = hmSun;
let _e785 = normalize(_e783.xz);
let _e787 = given.uDrone;
let _e794 = hmFog;
let _e797 = ((((0.66f + (0.26f * _e787)) + (0.06f * sin((_e568 * 0.13f)))) + (0.34f * _e794)) * _e773);
let _e801 = given.uCue;
param_148 = _e801;
let _e802 = hmHump_f((&param_148));
param_149 = _e607;
param_150 = 0.97f;
param_151 = 0.6f;
let _e806 = hmOwn_f((&param_149), (&param_150), (&param_151));
let _e811 = given.uOwn[6i];
let _e812 = max(_e811, 0f);
let _e815 = ((((1.7f + (1.2f * _e787)) * (1f - (0.5f * _e802))) * (1f + _e806)) * (1f - (0.985f * _e812)));
P_2 = _e546;
g = vec2<f32>(0f, 0f);
let _e816 = rd_2;
let _e820 = vec2(_e769);
let _e822 = (_e782 + ((_e816.xz * (_e774 - _e797)) / _e820));
qm = _e822;
let _e823 = rd_2[1u];
let _e825 = select(1i, 0i, (_e823 < -0.06f));
phi_6444_ = 1f;
phi_6419_ = 0f;
phi_6415_ = 1f;
phi_6397_ = vec3<f32>(0f, 1f, 0f);
phi_6386_ = _e797;
phi_6376_ = _e776;
phi_6346_ = false;
phi_6331_ = _e782;
phi_6315_ = 0f;
phi_6308_ = 0f;
phi_6297_ = 1f;
phi_6293_ = 0f;
phi_6252_ = 1000f;
phi_6243_ = 0f;
phi_6241_ = 0f;
phi_6238_ = 1f;
phi_6237_ = _e825;
loop {
let _e827 = phi_6444_;
let _e829 = phi_6419_;
let _e831 = phi_6415_;
let _e833 = phi_6397_;
let _e835 = phi_6386_;
let _e837 = phi_6376_;
let _e839 = phi_6346_;
let _e841 = phi_6331_;
let _e843 = phi_6315_;
let _e845 = phi_6308_;
let _e847 = phi_6297_;
let _e849 = phi_6293_;
let _e851 = phi_6252_;
let _e853 = phi_6243_;
let _e855 = phi_6241_;
let _e857 = phi_6238_;
let _e859 = phi_6237_;
local_61 = _e857;
local_62 = _e851;
local_63 = _e855;
local_64 = _e853;
local_159 = _e833;
local_75 = _e839;
local_76 = _e847;
local_78 = _e837;
local_79 = _e841;
local_80 = _e839;
local_81 = _e829;
local_82 = _e831;
local_83 = _e847;
local_84 = _e831;
local_85 = _e839;
local_86 = _e855;
local_87 = _e849;
local_88 = _e847;
local_89 = _e849;
local_90 = _e847;
local_91 = _e849;
local_92 = _e845;
local_98 = _e845;
local_99 = _e843;
local_100 = _e845;
local_101 = _e849;
local_102 = _e841;
local_106 = _e843;
local_107 = _e841;
local_108 = _e841;
local_109 = _e841;
local_110 = _e839;
local_111 = _e853;
local_112 = _e853;
local_113 = _e853;
local_114 = _e841;
local_115 = _e857;
local_116 = _e837;
local_117 = _e835;
local_118 = _e837;
local_119 = _e837;
local_120 = _e851;
local_127 = _e851;
if (_e859 < 1i) {
let _e861 = (vec2<f32>(0.035f, 0.02f) * _e568);
let _e862 = length(_e822);
param_152 = ((_e822 * 0.45f) + _e861);
let _e865 = hmNoise_f((&param_152));
param_153 = (((_e822 * 1.3f) - (_e861 * 1.4f)) + (sin(_e822.yx) * 0.8f));
let _e874 = hmNoise_f((&param_153));
let _e876 = ((0.6f * _e865) + (0.4f * _e874));
let _e878 = given.uPhrase;
let _e885 = (_e878 * (0.5f + (0.5f * sin(((_e862 * 0.75f) - (_e568 * 0.55f))))));
param_154 = _e801;
let _e890 = hmHump_f((&param_154));
let _e893 = (_e835 + ((((_e876 - 0.5f) * 0.5f) + (0.2f * _e885)) - (0.3f * _e890)));
let _e898 = max(0f, (_e893 - ((4.5f * _e769) / max(_e815, 0.02f))));
let _e902 = (_e776 + max(((_e774 - _e898) / _e769), 0.01f));
local_134 = _e893;
local_138 = _e885;
local_139 = _e862;
local_141 = _e876;
phi_6469_ = _e857;
phi_6457_ = _e839;
phi_6443_ = _e827;
phi_6441_ = _e837;
phi_6440_ = _e855;
phi_6439_ = 0i;
loop {
let _e904 = phi_6469_;
let _e906 = phi_6457_;
let _e908 = phi_6443_;
let _e910 = phi_6441_;
let _e912 = phi_6440_;
let _e914 = phi_6439_;
local_130 = _e908;
local_136 = _e906;
local_145 = _e904;
local_53 = _e908;
local_54 = _e910;
local_151 = _e912;
local_55 = _e910;
local_56 = _e906;
local_57 = _e908;
local_58 = _e906;
local_59 = _e906;
local_60 = _e904;
if (((_e914 < 18i) && (_e912 < 0.5f)) && (_e910 < _e902)) {
phi_6508_ = _e910;
if (_e914 > 0i) {
phi_6508_ = (_e910 + ((max(_e908, 0.04f) * 0.9f) / _e612));
}
let _e926 = phi_6508_;
let _e927 = rd_2;
param_155 = ((_e777 + (_e927.xz * _e926)) - vec2<f32>(3.3f, 15.6f));
let _e932 = hmPlan_f((&param_155));
local_148 = _e932;
local_149 = _e926;
phi_6933_ = _e904;
phi_6925_ = _e906;
if (_e914 < 1i) {
phi_6933_ = _e932;
phi_6925_ = (_e932 <= 0f);
}
let _e936 = phi_6933_;
let _e938 = phi_6925_;
local_146 = _e936;
local_147 = _e938;
local_150 = select(0f, 1f, ((_e932 < 0.015f) && (_e926 < _e902)));
continue;
} else {
break;
}
continuing {
let _e1915 = local_146;
phi_6469_ = _e1915;
let _e1918 = local_147;
phi_6457_ = _e1918;
let _e1921 = local_148;
phi_6443_ = _e1921;
let _e1924 = local_149;
phi_6441_ = _e1924;
let _e1927 = local_150;
phi_6440_ = _e1927;
phi_6439_ = (_e914 + 1i);
}
}
let _e944 = (_e811 > 0f);
phi_2164_ = _e944;
if !(_e944) {
phi_2164_ = (_e710 != 0f);
}
let _e948 = phi_2164_;
let _e950 = local_53;
let _e952 = (_e948 && (_e950 < 0.3f));
phi_2174_ = _e952;
if _e952 {
let _e955 = local_54;
phi_2174_ = (_e955 < (_e902 - 0.05f));
}
let _e958 = phi_2174_;
let _e1938 = local_151;
phi_6525_ = _e1938;
if _e958 {
phi_6525_ = 1f;
}
let _e960 = phi_6525_;
let _e962 = local_55;
let _e963 = min(_e962, _e902);
let _e964 = rd_2;
let _e966 = (_e546 + (_e964 * _e963));
P_2 = _e966;
let _e968 = (_e966.xz - vec2<f32>(3.3f, 15.6f));
let _e971 = P_2[1u];
let _e975 = (max(((_e893 + 0.1f) - max(_e971, _e898)), 0f) / _e769);
param_156 = ((((0.5f * _e815) * _e975) * _e975) / (_e975 + 0.3f));
let _e981 = hmBell_f((&param_156));
let _e982 = (1f - _e981);
let _e984 = (0.05f + (0.002f * _e963));
let _e985 = P_2[1u];
local_135 = _e963;
local_137 = _e968;
local_142 = _e963;
local_143 = _e982;
local_144 = _e960;
phi_6493_ = _e847;
phi_6452_ = 0i;
loop {
let _e990 = phi_6493_;
let _e992 = phi_6452_;
local_140 = _e990;
let _e993 = (_e992 < 6i);
phi_2251_ = _e993;
if _e993 {
let _e994 = (_e992 < 2i);
phi_2250_ = _e994;
if !(_e994) {
let _e998 = local_56;
phi_2250_ = !((_e998 || (_e963 > 42f)));
}
let _e1002 = phi_2250_;
phi_2251_ = _e1002;
}
let _e1004 = phi_2251_;
if _e1004 {
let _e1006 = f32((_e992 - 1i));
let _e1008 = (0.13f * _e1006);
let _e1011 = (_e1006 * (0.28f + _e1008));
if (_e992 < 1i) {
phi_6488_ = (_e968 + vec2<f32>(_e984, 0f));
} else {
if (_e992 < 2i) {
phi_6487_ = (_e968 + vec2<f32>(0f, _e984));
} else {
phi_6487_ = (mix(_e968, _e822, vec2(_e982)) + (_e785 * _e1011));
}
let _e1021 = phi_6487_;
phi_6488_ = _e1021;
}
let _e1023 = phi_6488_;
param_157 = _e1023;
let _e1024 = hmPlan_f((&param_157));
if (_e992 < 2i) {
let _e1027 = local_57;
g[_e992] = (_e1024 - _e1027);
phi_6948_ = _e990;
} else {
let _e1031 = hmSun[1u];
let _e1033 = hmSun;
param_158 = 0.08f;
param_159 = -0.16f;
param_160 = ((mix(_e985, _e893, _e982) + ((_e1011 * _e1031) / length(_e1033.xz))) - _e774);
let _e1039 = hmOff_f((&param_158), (&param_159), (&param_160));
param_161 = 0.1f;
param_162 = -0.18f;
param_163 = _e1024;
let _e1040 = hmOff_f((&param_161), (&param_162), (&param_163));
phi_6948_ = (_e990 * (1f - (_e1039 * _e1040)));
}
let _e1045 = phi_6948_;
local_152 = _e1045;
continue;
} else {
break;
}
continuing {
let _e1942 = local_152;
phi_6493_ = _e1942;
phi_6452_ = (_e992 + 1i);
}
}
let _e1047 = g;
g = (_e1047 / vec2((length(_e1047) + 0.0001f)));
let _e1053 = local_58;
if _e1053 {
phi_6461_ = 1f;
} else {
let _e1054 = P_2[1u];
param_164 = 0.35f;
param_165 = 0f;
param_166 = (_e774 - _e1054);
let _e1056 = hmOff_f((&param_164), (&param_165), (&param_166));
phi_6461_ = _e1056;
}
let _e1058 = phi_6461_;
let _e1060 = local_59;
local_132 = _e1058;
if _e1060 {
param_167 = 0f;
param_168 = -0.26f;
let _e1062 = local_60;
param_169 = _e1062;
let _e1063 = hmOff_f((&param_167), (&param_168), (&param_169));
phi_6471_ = _e1063;
} else {
phi_6471_ = 0f;
}
let _e1065 = phi_6471_;
let _e1067 = g[0u];
let _e1068 = (1f - _e1065);
let _e1076 = g[1u];
local_131 = _e1065;
local_133 = normalize(vec3<f32>((_e1067 * _e1068), ((0.15f + ((0.75f * _e1058) * _e1058)) + (2f * _e1065)), (_e1076 * _e1068)));
continue;
} else {
break;
}
continuing {
let _e1866 = local_130;
phi_6444_ = _e1866;
let _e1869 = local_131;
phi_6419_ = _e1869;
let _e1872 = local_132;
phi_6415_ = _e1872;
let _e1875 = local_133;
phi_6397_ = _e1875;
let _e1878 = local_134;
phi_6386_ = _e1878;
let _e1881 = local_135;
phi_6376_ = _e1881;
let _e1884 = local_136;
phi_6346_ = _e1884;
let _e1887 = local_137;
phi_6331_ = _e1887;
let _e1890 = local_138;
phi_6315_ = _e1890;
let _e1893 = local_139;
phi_6308_ = _e1893;
let _e1896 = local_140;
phi_6297_ = _e1896;
let _e1899 = local_141;
phi_6293_ = _e1899;
let _e1902 = local_142;
phi_6252_ = _e1902;
let _e1905 = local_143;
phi_6243_ = _e1905;
let _e1908 = local_144;
phi_6241_ = _e1908;
let _e1911 = local_145;
phi_6238_ = _e1911;
phi_6237_ = (_e859 + 1i);
}
}
let _e1082 = local_61;
let _e1083 = fwidth(_e1082);
dir = vec2<f32>(0.1275f, 0.9918f);
phi_6402_ = 1f;
phi_6399_ = vec3<f32>(0f, 0f, 0f);
phi_6277_ = 0f;
phi_6246_ = 0f;
phi_6239_ = 0i;
loop {
let _e1086 = phi_6402_;
let _e1088 = phi_6399_;
let _e1090 = phi_6277_;
let _e1092 = phi_6246_;
let _e1094 = phi_6239_;
local_65 = _e1092;
local_66 = _e1086;
local_67 = _e1088;
local_68 = _e1086;
local_69 = _e1088;
local_70 = _e1086;
local_71 = _e1086;
local_72 = _e1086;
local_73 = _e1090;
local_74 = _e1086;
local_77 = _e1090;
local_121 = _e1090;
local_123 = _e1092;
local_124 = _e1092;
local_125 = _e1092;
if (_e1094 < 16i) {
let _e1096 = dir;
if _e745 {
phi_6428_ = (6f - (2f * f32((_e1094 - (i32(floor((f32(_e1094) / f32(3i)))) * 3i)))));
} else {
phi_6428_ = max(2f, floor(((((6f - (2f * f32((_e1094 - (i32(floor((f32(_e1094) / f32(3i)))) * 3i))))) * 0.14285715f) * _e715) + 0.5f)));
}
let _e1123 = phi_6428_;
if _e745 {
phi_6429_ = 2.3f;
} else {
phi_6429_ = (16.1f / _e715);
}
let _e1127 = phi_6429_;
let _e1130 = dir[1u];
let _e1133 = dir[0u];
param_170 = vec2<f32>(-(_e1130), _e1133);
let _e1135 = hmAngle_f((&param_170));
let _e1136 = dir;
param_171 = _e1136;
param_172 = _e1135;
let _e1137 = hmShape_f((&param_171), (&param_172));
at = (vec2<f32>(3.3f, 15.6f) + (((_e1096 * _e1123) * _e1127) / vec2(_e1137)));
param_173 = 0.18264f;
let _e1141 = rot_f((&param_173));
let _e1142 = dir[0u];
let _e1144 = dir[1u];
e = (_e1141 * vec2<f32>(abs(_e1142), _e1144));
if ((_e1094 & 1i) < 1i) {
let _e1150 = e[0u];
phi_6432_ = -(_e1150);
} else {
let _e1153 = e[0u];
phi_6432_ = _e1153;
}
let _e1155 = phi_6432_;
let _e1157 = e[1u];
dir = vec2<f32>(_e1155, _e1157);
let _e1161 = given.uBands[_e1094];
let _e1174 = (((0.45f + (0.34f * _e1161)) * (1f + (0.2f * _e586))) * ((1f - (0.35f * max(_e710, 0f))) + (0.5f * max(-(_e710), 0f))));
let _e1176 = at[0u];
let _e1180 = at[1u];
let _e1182 = (vec3<f32>(_e1176, (_e774 + (0.7f * _e1174)), _e1180) - _e546);
let _e1183 = rd_2;
let _e1184 = dot(_e1182, _e1183);
let _e1185 = hmPx;
let _e1189 = ((_e1183 * _e1184) - _e1182);
param_174 = (length(_e1189) - _e1174);
param_175 = ((_e1185 * _e1184) * 1.2f);
let _e1192 = hmIn_f((&param_174), (&param_175));
let _e1195 = ((_e1192 > 0.01f) && (_e1184 > 1f));
phi_2583_ = _e1195;
if _e1195 {
let _e1197 = local_62;
phi_2583_ = (_e1184 < (_e1197 + 0.9f));
}
let _e1201 = phi_2583_;
phi_6897_ = _e1086;
phi_6874_ = _e1088;
phi_6640_ = _e1090;
phi_6564_ = _e1092;
if _e1201 {
phi_6897_ = _e1174;
phi_6874_ = _e1189;
phi_6640_ = _e1184;
phi_6564_ = _e1192;
}
let _e1203 = phi_6897_;
let _e1205 = phi_6874_;
let _e1207 = phi_6640_;
let _e1209 = phi_6564_;
local_153 = _e1203;
local_154 = _e1205;
local_155 = _e1207;
local_156 = _e1209;
continue;
} else {
break;
}
continuing {
let _e1959 = local_153;
phi_6402_ = _e1959;
let _e1962 = local_154;
phi_6399_ = _e1962;
let _e1965 = local_155;
phi_6277_ = _e1965;
let _e1968 = local_156;
phi_6246_ = _e1968;
phi_6239_ = (_e1094 + 1i);
}
}
let _e1212 = local_63;
let _e1215 = local_64;
phi_6336_ = vec3<f32>(0f, 0f, 0f);
phi_6270_ = vec3<f32>(0f, 0f, 0f);
phi_6244_ = select(1i, 0i, ((_e1212 > 0.5f) && (_e1215 < 0.98f)));
loop {
let _e1220 = phi_6336_;
let _e1222 = phi_6270_;
let _e1224 = phi_6244_;
local_160 = _e1220;
local_122 = _e1222;
let _e1226 = local_65;
if (_e1224 < select(1i, 2i, (_e1226 > 0.01f))) {
let _e1230 = P_2;
let _e1231 = (_e1224 > 0i);
let _e2000 = local_159;
phi_6410_ = _e2000;
phi_6409_ = _e1230;
if _e1231 {
let _e1232 = rd_2;
let _e1234 = local_66;
let _e1237 = local_67;
let _e1240 = local_68;
param_176 = (length(_e1237) / _e1240);
let _e1242 = hmArc_f((&param_176));
let _e1245 = local_69;
let _e1248 = local_70;
let _e1250 = local_71;
let _e1252 = local_72;
let _e1254 = ((_e1245 - ((_e1232 * _e1234) * _e1242)) / vec3<f32>(_e1248, _e1250, _e1252));
let _e1255 = rd_2;
let _e1257 = local_73;
let _e1261 = local_74;
phi_6410_ = _e1254;
phi_6409_ = ((_e546 + (_e1255 * _e1257)) + ((_e1254 * _e1261) * 2f));
}
let _e1266 = phi_6410_;
let _e1268 = phi_6409_;
let _e1270 = local_75;
let _e1273 = local_76;
let _e1276 = local_77;
let _e1278 = local_78;
param_177 = _e1268;
param_178 = _e1266;
param_179 = select(_e1273, 1f, (_e1231 || _e1270));
param_180 = select(_e1278, _e1276, _e1231);
let _e1280 = hmLeaf_f((&param_177), (&param_178), (&param_179), (&param_180));
if _e1231 {
phi_6793_ = _e1220;
phi_6616_ = _e1280;
} else {
let _e1281 = g;
let _e1286 = local_79;
let _e1289 = (length(_e1286) - (13f * _e801));
let _e1290 = hmSunC;
let _e1294 = local_80;
if _e1294 {
let _e1296 = local_81;
phi_6420_ = (1f - _e1296);
} else {
let _e1299 = local_82;
let _e1303 = local_83;
phi_6420_ = (_e1303 * (0.35f + (0.65f * _e1299)));
}
let _e1306 = phi_6420_;
let _e1308 = hmNap;
let _e1312 = hmSunC;
param_181 = ((0.2f * _e1289) * _e1289);
let _e1316 = hmBell_f((&param_181));
let _e1319 = hmNap;
let _e1322 = local_84;
let _e1326 = local_85;
if _e1326 {
phi_6424_ = 1f;
} else {
let _e1328 = P_2[1u];
phi_6424_ = mix(0.4f, 1f, smoothstep(0.1f, _e774, _e1328));
}
let _e1332 = phi_6424_;
phi_6793_ = (((_e1280 + ((((_e1290 * vec3<f32>(0.2f, 0.15f, 0.05f)) * clamp((dot(_e1281, _e785) + 0.15f), 0f, 1f)) * _e1306) * (0.25f + _e1308))) + (((((_e1312 * _e801) * _e1316) * 0.25f) * _e1319) * _e1322)) * _e1332);
phi_6616_ = _e1222;
}
let _e1335 = phi_6793_;
let _e1337 = phi_6616_;
local_157 = _e1335;
local_158 = _e1337;
continue;
} else {
break;
}
continuing {
let _e1983 = local_157;
phi_6336_ = _e1983;
let _e1986 = local_158;
phi_6270_ = _e1986;
phi_6244_ = (_e1224 + 1i);
}
}
let _e2019 = local_160;
phi_6335_ = _e2019;
let _e2024 = local_162;
phi_6258_ = _e2024;
phi_6248_ = _e825;
loop {
let _e1340 = phi_6335_;
let _e1342 = phi_6258_;
let _e1344 = phi_6248_;
local_168 = _e1342;
if (_e1344 < 1i) {
let _e1347 = local_86;
let _e1348 = (_e1347 < 0.5f);
phi_6334_ = _e1340;
if _e1348 {
let _e1349 = hmRust;
let _e1356 = hmSnow;
let _e1360 = local_87;
let _e1364 = hmAmb;
let _e1366 = hmSunC;
let _e1368 = local_88;
phi_6334_ = ((mix(mix(vec3<f32>(0.4f, 0.34f, 0.26f), mix(vec3<f32>(0.52f, 0.36f, 0.22f), vec3<f32>(0.6f, 0.25f, 0.12f), vec3(_e1349)), vec3(max(-(_e811), 0f))), vec3<f32>(0.75f, 0.75f, 0.75f), vec3(_e1356)) * (0.7f + (0.5f * _e1360))) * ((_e1364 * 0.7f) + ((_e1366 * _e1368) * 0.4f)));
}
let _e1374 = phi_6334_;
let _e1375 = hmAmb;
let _e1378 = local_89;
let _e1382 = hmSunC;
let _e1384 = local_90;
let _e1389 = local_91;
phi_6302_ = 0.001f;
phi_6301_ = vec3<f32>(0f, 0f, 0f);
phi_6300_ = 0i;
loop {
let _e1395 = phi_6302_;
let _e1397 = phi_6301_;
let _e1399 = phi_6300_;
local_93 = _e1395;
local_94 = _e1395;
local_95 = _e1395;
local_96 = _e1397;
local_97 = _e1395;
local_105 = _e1395;
if (_e1399 < 4i) {
let _e1402 = local_92;
let _e1415 = clamp((0.25f + dot((_e822 / vec2((_e1402 + 0.1f))), vec2<f32>(select(0.7f, -0.7f, ((_e1399 == 0i) || (_e1399 == 3i))), select(0.7f, -0.7f, (_e1399 < 2i))))), 0f, 1f);
param_182 = _e1399;
let _e1417 = hmLv_f((&param_182));
let _e1418 = ((_e1415 * _e1415) * _e1417);
let _e1421 = given.uKind[_e1399];
local_164 = (_e1395 + _e1418);
local_165 = (_e1397 + (_e1421 * _e1418));
continue;
} else {
break;
}
continuing {
let _e2037 = local_164;
phi_6302_ = _e2037;
let _e2040 = local_165;
phi_6301_ = _e2040;
phi_6300_ = (_e1399 + 1i);
}
}
let _e1427 = local_93;
let _e1429 = local_94;
let _e1431 = local_95;
let _e1434 = local_96;
let _e1435 = (_e1434 / vec3<f32>(_e1427, _e1429, _e1431));
let _e1439 = local_97;
param_183 = 17.5f;
param_184 = 14f;
let _e1443 = local_98;
param_185 = _e1443;
let _e1444 = hmOff_f((&param_183), (&param_184), (&param_185));
let _e1450 = qm[0u];
let _e1454 = qm[1u];
param_186 = vec2<f32>((0.5f + (_e1450 * 0.033333335f)), (0.5f - (_e1454 * 0.03125f)));
let _e1458 = piece_f((&param_186));
let _e1459 = _e1458.xyz;
let _e1466 = hmSunC;
let _e1468 = local_99;
let _e1479 = length((_e822 - vec2<f32>((-4.6f + (2.5f * sin((_e568 * 0.037f)))), -8.2f)));
let _e1482 = given.uKind[4i];
let _e1483 = mix(vec3<f32>(1.4f, 1f, 0.6f), _e1482, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e1485 = given.uHits;
param_187 = ((_e1479 * _e1479) * 0.2f);
let _e1489 = hmBell_f((&param_187));
let _e1495 = local_100;
let _e1496 = (_e1495 - (13f * _e801));
let _e1497 = lan;
let _e1498 = (_e822 - _e1497);
param_188 = ((0.25f * _e1496) * _e1496);
let _e1502 = hmBell_f((&param_188));
param_189 = (dot(_e1498, _e1498) * 0.9f);
let _e1507 = hmBell_f((&param_189));
phi_6348_ = _e1374;
if ((_e811 > 0f) && _e1348) {
let _e1514 = local_101;
let _e1517 = (_e769 / _e612);
let _e1518 = rd_2;
phi_6321_ = 0.12f;
phi_6320_ = 1f;
phi_6319_ = 0i;
loop {
let _e1525 = phi_6321_;
let _e1527 = phi_6320_;
let _e1529 = phi_6319_;
local_103 = _e1527;
local_104 = _e1525;
if (_e1529 < 6i) {
let _e1533 = local_102;
param_190 = (_e1533 + (((_e1518.xz / vec2(_e612)) + vec2<f32>((0.04f * (_e1514 - 0.5f)), 0f)) * _e1525));
let _e1535 = hmPlan_f((&param_190));
local_166 = (_e1525 + max(_e1535, 0.03f));
local_167 = _e1535;
continue;
} else {
break;
}
continuing {
let _e2054 = local_166;
phi_6321_ = _e2054;
let _e2057 = local_167;
phi_6320_ = _e2057;
phi_6319_ = (_e1529 + 1i);
}
}
let _e1540 = local_103;
let _e1543 = local_104;
let _e1548 = rd_2;
param_191 = (((_e777 + ((_e1548.xz / _e820) * 14f)) * 0.12f) + vec2((_e568 * 0.012f)));
let _e1557 = hmNoise_f((&param_191));
let _e1558 = hmAmb;
let _e1568 = hmSunC;
let _e1571 = hmRust;
let _e1574 = hmAmb;
let _e1575 = hmSunC;
let _e1581 = hmAmb;
let _e1593 = local_105;
let _e1602 = hmAmb;
let _e1605 = hmAmb;
let _e1606 = hmSunC;
let _e1610 = local_106;
let _e1615 = lan;
let _e1617 = local_107;
let _e1618 = (_e1617 - _e1615);
param_192 = (dot(_e1618, _e1618) * 2f);
let _e1621 = hmBell_f((&param_192));
let _e1625 = local_108;
let _e1632 = hmAmb;
let _e1633 = hmSunC;
param_193 = 0.3f;
param_194 = 0f;
param_195 = abs((length((_e1625 - vec2<f32>(-4.6f, -8.2f))) - (6f * (1f - _e1485))));
let _e1637 = hmOff_f((&param_193), (&param_194), (&param_195));
phi_6348_ = mix(_e1374, (((((mix((vec3<f32>(0.02f, 0.045f, 0.05f) * _e1581), mix((mix(vec3<f32>(0.025f, 0.045f, 0.02f), vec3<f32>(0.1f, 0.06f, 0.015f), vec3(_e1571)) * (_e1574 + (_e1575 * 0.4f))), ((mix(_e600, (_e1558 * vec3<f32>(0.55f, 0.68f, 0.9f)), vec3((0.35f + (0.5f * smoothstep(0.1f, 0.6f, _e1517))))) * (0.72f + (0.35f * _e1557))) + (_e1568 * 0.05f)), vec3(max(smoothstep(0.02f, 0.3f, _e1540), smoothstep(-0.2f, 0.1f, ((_e1543 * _e1517) - _e774))))), vec3((0.34f + (0.6f * clamp((1f - (1.7f * _e1517)), 0f, 1f))))) * mix(vec3<f32>(1f, 1f, 1f), ((_e1435 * 1.1f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((0.6f * clamp(_e1593, 0f, 1f))))) + ((_e1459 * (0.1f + (0.3f * _e756))) * _e1602)) + (((_e1605 + (_e1606 * 0.2f)) * _e1610) * 0.12f)) + ((_e766 * 0.5f) * _e1621)) + ((((_e1632 + (_e1633 * 0.3f)) * _e1485) * _e1637) * 0.5f)), vec3(_e812));
}
let _e1644 = phi_6348_;
let _e1646 = lan;
let _e1648 = local_109;
let _e1649 = (_e1648 - _e1646);
param_196 = (0.4f * dot(_e1649, _e1649));
let _e1652 = hmBell_f((&param_196));
let _e1655 = local_110;
let _e1658 = (_e1644 + (((_e766 * 0.16f) * _e1652) * select(1f, 0.3f, _e1655)));
let _e1660 = local_111;
let _e1662 = local_112;
let _e1664 = local_113;
let _e1666 = mix(_e1658, (((((((vec3<f32>(0.7f, 0.76f, 0.88f) * _e1375) * (0.6f + (0.35f * _e1378))) + ((_e1382 * (0.02f + (0.55f * _e1384))) * (0.55f + (0.6f * _e1389)))) * mix(vec3<f32>(1f, 1f, 1f), ((_e1435 * 1.2f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((clamp((_e1439 * 0.85f), 0f, 1f) * _e1444)))) + (((_e1459 * (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e1459 * 0.3f))) * (0.35f + (0.9f * _e756))) + ((_e1466 * _e1468) * 0.12f))) + (((_e1483 * _e1485) * _e1489) * 1.5f)) + (((vec3<f32>(1f, 0.6f, 0.2f) * _e801) * _e1502) + ((_e766 * 1.5f) * _e1507))), vec3<f32>(_e1660, _e1662, _e1664));
let _e1667 = (_e543 > 0f);
local_161 = _e1658;
phi_3216_ = _e1667;
if !(_e1667) {
phi_3216_ = (_e607 < 0f);
}
let _e1671 = phi_3216_;
phi_6388_ = _e1666;
if _e1671 {
let _e1673 = local_114;
let _e1674 = (_e1673 - vec2<f32>(-1.2f, -5.2f));
let _e1675 = hmAmb;
param_197 = (dot(_e1674, _e1674) * 0.12f);
let _e1682 = hmBell_f((&param_197));
phi_6388_ = (_e1666 + ((((_e1483 * ((_e1675 * 0.3f) + _e1666)) * _e1485) * _e1682) * 1.2f));
}
let _e1687 = phi_6388_;
param_198 = clamp(_e1083, 0.002f, 0.3f);
param_199 = 0f;
let _e1689 = local_115;
param_200 = _e1689;
let _e1690 = hmOff_f((&param_198), (&param_199), (&param_200));
let _e1692 = local_116;
let _e1697 = local_117;
param_201 = 0.1f;
param_202 = -0.3f;
param_203 = (_e1697 - _e774);
let _e1699 = hmOff_f((&param_201), (&param_202), (&param_203));
let _e1701 = hmAmb;
let _e1702 = hmSunC;
let _e1709 = local_118;
param_204 = ((_e1709 - 9f) * _e609);
let _e1712 = hmFar_f((&param_204));
let _e1715 = local_119;
local_163 = mix(mix(_e1687, ((_e1701 + _e1702) * vec3<f32>(0.04f, 0.048f, 0.025f)), vec3((((_e1690 * smoothstep(0.05f, 0.3f, (_e1692 - _e776))) * _e1699) * 0.8f))), _e600, vec3(max((0.9f * _e1712), smoothstep(32f, 46f, _e1715))));
continue;
} else {
break;
}
continuing {
let _e2021 = local_161;
phi_6335_ = _e2021;
let _e2026 = local_163;
phi_6258_ = _e2026;
phi_6248_ = (_e1344 + 1i);
}
}
let _e1721 = normalize(vec2<f32>(3.3f, 15.6f));
toC = _e1721;
let _e1723 = rd_2;
let _e1724 = _e1723.xz;
let _e1727 = (length(vec2<f32>(3.3f, 15.6f)) / max(dot(_e1724, _e1721), 0.001f));
let _e1729 = toC[1u];
let _e1731 = toC[0u];
let _e1736 = ro_2[1u];
let _e1737 = rd_2[1u];
pq = (vec2<f32>((dot(_e1724, vec2<f32>(_e1729, -(_e1731))) * _e1727), (_e1736 + (_e1737 * _e1727))) * vec2<f32>(0.89285713f, 0.89285713f));
let _e1743 = local_120;
let _e1745 = (_e1727 < (_e1743 + 2.5f));
phi_3344_ = _e1745;
if _e1745 {
let _e1747 = pq[0u];
phi_3344_ = (abs(_e1747) < 1.3f);
}
let _e1751 = phi_3344_;
phi_3351_ = _e1751;
if _e1751 {
let _e1753 = pq[1u];
phi_3351_ = (_e1753 > -0.1f);
}
let _e1756 = phi_3351_;
phi_3358_ = _e1756;
if _e1756 {
let _e1758 = pq[1u];
phi_3358_ = (_e1758 < 3.2f);
}
let _e1761 = phi_3358_;
let _e2086 = local_168;
phi_6254_ = _e2086;
phi_6253_ = select(1i, 0i, _e1761);
loop {
let _e1764 = phi_6254_;
let _e1766 = phi_6253_;
local_126 = _e1764;
if (_e1766 < 1i) {
let _e1769 = pq[1u];
let _e1771 = hmPx;
let _e1774 = pq[0u];
param_205 = _e1774;
param_206 = (_e1769 - 0.15f);
param_207 = (_e1771 * _e1727);
let _e1775 = hmPavilion_f((&param_205), (&param_206), (&param_207));
pv = _e1775;
param_208 = 0.75f;
param_209 = 0.05f;
let _e1778 = pq[1u];
param_210 = _e1778;
let _e1779 = hmOff_f((&param_208), (&param_209), (&param_210));
let _e1788 = pv[3u];
local_169 = mix(_e1764, mix(_e1775.xyz, (_e600 * 0.9f), vec3((0.04f + ((_e1779 * 0.75f) * (1f + min(_e607, 0f)))))), vec3(_e1788));
continue;
} else {
break;
}
continuing {
let _e2088 = local_169;
phi_6254_ = _e2088;
phi_6253_ = (_e1766 + 1i);
}
}
let _e1793 = local_121;
param_211 = ((_e1793 - 9f) * _e609);
let _e1796 = hmFar_f((&param_211));
let _e1800 = local_122;
let _e1803 = local_123;
let _e1805 = local_124;
let _e1807 = local_125;
let _e1810 = local_126;
let _e1813 = lan[0u];
let _e1815 = C[0u];
let _e1819 = lan[1u];
let _e1821 = C[1u];
let _e1824 = (vec3<f32>((_e1813 + _e1815), (_e774 - 0.15f), (_e1819 + _e1821)) - _e546);
let _e1825 = rd_2;
let _e1826 = dot(_e1824, _e1825);
let _e1829 = length((_e1824 - (_e1825 * _e1826)));
let _e1831 = local_127;
let _e1834 = smoothstep(-0.2f, 0.5f, ((_e1831 - _e1826) + 0.6f));
param_212 = ((_e1829 * _e1829) * 3f);
let _e1837 = hmBell_f((&param_212));
let _e1842 = hmPx;
param_213 = (0.12f + (_e1842 * _e1826));
param_214 = 0.05f;
param_215 = _e1829;
let _e1845 = hmOff_f((&param_213), (&param_214), (&param_215));
return (mix(_e1810, mix(_e1800, _e600, vec3((0.9f * _e1796))), vec3<f32>(_e1803, _e1805, _e1807)) + (_e766 * (((0.3f * _e1837) * (0.35f + (0.65f * _e1834))) + ((3f * _e1845) * _e1834))));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var q_3: vec2<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec3<f32>;
var phi_7168_: vec3<f32>;
var phi_7176_: vec3<f32>;
var phi_7169_: i32;
var phi_5505_: bool;
var phi_7174_: vec3<f32>;
var phi_7170_: i32;
var phi_5524_: bool;
var phi_7171_: vec2<f32>;
var local_170: vec3<f32>;
var local_171: vec3<f32>;
var local_172: vec3<f32>;
var local_173: vec3<f32>;
let _e442 = given.uOwn[0i];
hmSnow = max(-(_e442), 0f);
hmRust = max(_e442, 0f);
let _e448 = given.uOwn[1i];
hmNight = max(-(_e448), 0f);
hmRose = max(_e448, 0f);
let _e454 = given.uOwn[2i];
hmSq = max(-(_e454), 0f);
hmWind = max(_e454, 0f);
let _e460 = given.uOwn[4i];
hmDry = max(-(_e460), 0f);
hmFog = max(_e460, 0f);
let _e465 = given.uVar;
let _e466 = (_e465 < 0.5f);
if _e466 {
let _e467 = hmRose;
phi_7168_ = vec3<f32>(-0.9f, (0.27f - (0.07f * _e467)), -0.05f);
} else {
let _e471 = hmRose;
phi_7168_ = vec3<f32>(0.85f, (0.42f - (0.2f * _e471)), 0.3f);
}
let _e476 = phi_7168_;
hmSun = normalize(_e476);
let _e478 = hmRose;
let _e482 = given.uPad;
let _e486 = given.uTone;
let _e490 = hmNight;
hmSunC = mix((mix(vec3<f32>(3.4f, 2.35f, 1.2f), vec3<f32>(3.5f, 1.5f, 0.6f), vec3(_e478)) * ((0.7f + (0.3f * _e482)) + (0.25f * _e486))), vec3<f32>(0.36f, 0.46f, 0.62f), vec3(_e490));
let _e493 = hmRose;
hmAmb = mix(vec3<f32>(0.78f, 0.92f, 1.12f), vec3<f32>(0.8f, 0.72f, 0.85f), vec3(_e493));
let _e496 = hmAmb;
let _e497 = hmSnow;
let _e500 = hmNight;
hmAmb = mix(mix(_e496, vec3<f32>(0.8f, 0.92f, 1.15f), vec3(_e497)), vec3<f32>(0.07f, 0.1f, 0.17f), vec3(_e500));
let _e503 = hmRose;
let _e506 = hmNight;
hmHaze = mix(mix(vec3<f32>(1.12f, 1.07f, 1.02f), vec3<f32>(1.3f, 0.85f, 0.68f), vec3(_e503)), vec3<f32>(0.06f, 0.085f, 0.13f), vec3(_e506));
phi_7176_ = vec3<f32>(0f, 0f, 0f);
phi_7169_ = 0i;
loop {
let _e510 = phi_7176_;
let _e512 = phi_7169_;
local_172 = _e510;
let _e513 = (_e512 < 1i);
phi_5505_ = _e513;
if _e513 {
phi_5505_ = _e466;
}
let _e515 = phi_5505_;
if _e515 {
let _e516 = (*p_5);
param_216 = _e516;
let _e517 = hmMaze_f((&param_216));
local_171 = _e517;
continue;
} else {
break;
}
continuing {
let _e585 = local_171;
phi_7176_ = _e585;
phi_7169_ = (_e512 + 1i);
}
}
let _e590 = local_172;
phi_7174_ = _e590;
phi_7170_ = 0i;
loop {
let _e520 = phi_7174_;
let _e522 = phi_7170_;
local_170 = _e520;
let _e523 = (_e522 < 1i);
phi_5524_ = _e523;
if _e523 {
phi_5524_ = (_e465 >= 0.5f);
}
let _e526 = phi_5524_;
if _e526 {
let _e527 = (*p_5);
param_217 = _e527;
let _e528 = hmCourt_f((&param_217));
local_173 = _e528;
continue;
} else {
break;
}
continuing {
let _e592 = local_173;
phi_7174_ = _e592;
phi_7170_ = (_e522 + 1i);
}
}
let _e531 = given.uHits;
let _e532 = (1f - _e531);
let _e536 = (*p_5);
if _e466 {
let _e538 = given.uTime;
phi_7171_ = vec2<f32>((-0.2f + (0.1f * sin((_e538 * 0.037f)))), -0.07f);
} else {
phi_7171_ = vec2<f32>(0.2f, 0.15f);
}
let _e545 = phi_7171_;
q_3 = ((_e536 - _e545) - (vec2<f32>(select(-0.2f, 0.16f, _e466), 0.3f) * _e532));
let _e552 = q_3[0u];
q_3[0u] = abs(_e552);
let _e554 = hmPx;
let _e557 = q_3[1u];
let _e558 = q_3[0u];
let _e561 = q_3[0u];
let _e563 = q_3[0u];
param_218 = (0.0045f + _e554);
param_219 = 0.0015f;
param_220 = abs(((_e557 - ((0.75f * sin((_e532 * 16f))) * _e558)) + ((18f * _e561) * _e563)));
let _e567 = hmOff_f((&param_218), (&param_219), (&param_220));
param_221 = 0.03f;
param_222 = 0.016f;
let _e568 = q_3[0u];
param_223 = _e568;
let _e569 = hmOff_f((&param_221), (&param_222), (&param_223));
let _e574 = hmAmb;
let _e579 = local_170;
param_224 = mix(_e579, (_e574 * 0.04f), vec3((((_e567 * _e569) * clamp((_e531 * 5f), 0f, 1f)) * 0.9f)));
let _e581 = screenOf_f((&param_224));
return _e581;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_225: f32;
var phi_7179_: f32;
let _e433 = given.uStand[0u];
param_225 = _e433;
let _e434 = rot_f((&param_225));
let _e435 = (*p_6);
(*p_6) = (_e434 * _e435);
let _e439 = given.uBend[0u];
if (_e439 > 1.5f) {
let _e441 = (6.2831855f / _e439);
let _e442 = (*p_6);
let _e443 = length(_e442);
if (_e443 > 0.00001f) {
let _e446 = (*p_6)[1u];
let _e448 = (*p_6)[0u];
phi_7179_ = atan2(_e446, _e448);
} else {
phi_7179_ = 0f;
}
let _e451 = phi_7179_;
let _e458 = abs(((_e451 - (floor((_e451 / _e441)) * _e441)) - (3.1415927f / _e439)));
(*p_6) = (vec2<f32>(cos(_e458), sin(_e458)) * _e443);
}
let _e465 = given.uBend[1u];
let _e467 = (*p_6);
let _e468 = (*p_6);
let _e473 = (*p_6);
(*p_6) = (_e473 * max(0.2f, (1f + ((0.55f * _e465) * dot(_e467, _e468)))));
let _e477 = given.uBend[2u];
let _e480 = (*p_6)[1u];
let _e483 = given.uTime;
let _e487 = (*p_6)[1u];
let _e495 = (*p_6)[0u];
let _e500 = (*p_6)[0u];
let _e509 = (*p_6);
(*p_6) = (_e509 + (vec2<f32>((sin(((_e480 * 9f) + (_e483 * 0.53f))) + (0.6f * sin(((_e487 * 21f) - (_e483 * 0.71f))))), (sin(((_e495 * 8f) - (_e483 * 0.47f))) + (0.6f * sin(((_e500 * 19f) + (_e483 * 0.67f)))))) * (0.02f * _e477)));
let _e511 = (*p_6);
let _e514 = given.uStand[3u];
let _e518 = given.uStand;
return ((_e511 / vec2(_e514)) + _e518.yz);
}
fn main_1() {
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: vec3<f32>;
var param_229: vec2<f32>;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: vec3<f32>;
var param_233: vec2<f32>;
var phi_6208_: vec2<f32>;
var phi_6209_: vec3<f32>;
let _e438 = gl_FragCoord_1[0u];
let _e441 = given.uRes[1u];
let _e443 = gl_FragCoord_1[1u];
let _e445 = gl_FragCoord_1;
let _e450 = vec4<f32>(_e438, (_e441 - _e443), _e445.z, _e445.w).xy;
let _e452 = given.uRes;
let _e456 = ((_e450 - (_e452 * 0.5f)) / vec2(_e441));
let _e458 = given.uSize;
let _e461 = (_e456 / vec2((0.5f + _e458)));
let _e463 = given.uWorld;
let _e464 = (_e463 > 0.5f);
phi_6208_ = _e461;
if _e464 {
param_226 = _e461;
let _e465 = worldStand_f((&param_226));
phi_6208_ = _e465;
}
let _e467 = phi_6208_;
param_227 = _e467;
let _e468 = render_f((&param_227));
let _e469 = max(_e468, vec3<f32>(0f, 0f, 0f));
phi_6209_ = _e469;
if _e464 {
param_228 = _e469;
param_229 = _e456;
let _e470 = worldColour_f((&param_228), (&param_229));
phi_6209_ = _e470;
}
let _e472 = phi_6209_;
param_230 = _e472;
let _e474 = given.uHue;
param_231 = _e474;
let _e475 = hueShift_f((&param_230), (&param_231));
param_232 = _e475;
let _e476 = grade_f((&param_232));
let _e478 = given.uTime;
param_233 = (_e450 + vec2((fract(_e478) * 91.7f)));
let _e483 = hash21_f((&param_233));
let _e488 = clamp((_e476 + vec3(((_e483 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e488.x, _e488.y, _e488.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
