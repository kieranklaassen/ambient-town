const table_0: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0.86f, 0.76f, 0.55f), vec3<f32>(0.52f, 0.073f, 0.036f), vec3<f32>(0.76f, 0.41f, 0.05f), vec3<f32>(0.25f, 0.36f, 0.18f), vec3<f32>(0.115f, 0.24f, 0.385f), vec3<f32>(0.8f, 0.68f, 0.45f), vec3<f32>(0.72f, 0.3f, 0.22f), vec3<f32>(0.06f, 0.08f, 0.115f));
struct BgMet {
t: f32,
cv: f32,
k: f32,
key: f32,
c: vec2<f32>,
}
struct BgSeen {
pos: vec3<f32>,
n: vec3<f32>,
alb: vec3<f32>,
glow: vec3<f32>,
sun: f32,
}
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
var<private> bgD0_: vec4<f32>;
var<private> bgD1_: vec4<f32>;
var<private> bgF1_: vec4<f32>;
var<private> bgKi: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> bgPx: f32;
var<private> bgMid: vec2<f32>;
var<private> bgH: vec4<f32>;
var<private> bgSf: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> bgB: bool;
var<private> bgPeg: bool;
var<private> bgTr: bool;
var<private> bgHo: bool;
var<private> bgLm: bool;
var<private> bgHt: vec2<f32>;
var<private> bgDye: f32;
var<private> bgStrict: f32;
var<private> bgAny: bool;
var<private> bgM: vec4<f32>;
var<private> bgCs: vec2<f32>;
var<private> bgAr: bool;
var<private> bgFt: f32;
var<private> bgIn0_: vec3<f32>;
var<private> bgIn1_: vec3<f32>;
var<private> bgL: vec3<f32>;
var<private> bgLn: f32;
var<private> bgDraw: f32;
var<private> bgNight: f32;
var<private> bgSun: vec3<f32>;
var<private> bgSky: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e415 = (*p);
(*p) = fract((_e415 * vec2<f32>(105.354f, 406.228f)));
let _e418 = (*p);
let _e419 = (*p);
let _e422 = (*p);
(*p) = (_e422 + vec2(dot(_e418, (_e419 + vec2<f32>(47.04f, 47.04f)))));
let _e426 = (*p)[0u];
let _e428 = (*p)[1u];
return fract((_e426 * _e428));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e415 = (*c);
let _e423 = (*c)[2u];
let _e427 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e415.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e427)) * _e423);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e417 = (*c_1);
let _e422 = (*c_1);
let _e428 = (*c_1)[2u];
let _e430 = (*c_1)[1u];
let _e433 = mix(vec4<f32>(_e417.z, _e417.y, -1f, 0.6666667f), vec4<f32>(_e422.y, _e422.z, 0f, -0.33333334f), vec4(step(_e428, _e430)));
q = _e433;
let _e436 = (*c_1)[0u];
let _e441 = (*c_1)[0u];
let _e446 = q[0u];
let _e447 = (*c_1)[0u];
r = mix(vec4<f32>(_e433.x, _e433.y, _e433.w, _e436), vec4<f32>(_e441, _e433.y, _e433.z, _e433.x), vec4(step(_e446, _e447)));
let _e452 = r[0u];
let _e454 = r[3u];
let _e456 = r[1u];
let _e458 = (_e452 - min(_e454, _e456));
let _e460 = r[2u];
let _e461 = r[3u];
let _e462 = r[1u];
let _e469 = r[0u];
let _e472 = r[0u];
return vec3<f32>(abs((_e460 + ((_e461 - _e462) / ((6f * _e458) + 0.000001f)))), (_e458 / (_e469 + 0.000001f)), _e472);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5785_: bool;
let _e419 = given.uCalm;
let _e420 = (_e419 <= 0f);
phi_5785_ = _e420;
if _e420 {
let _e422 = given.uPull;
phi_5785_ = (_e422 <= 0f);
}
let _e425 = phi_5785_;
if _e425 {
let _e426 = (*c_2);
return _e426;
}
let _e427 = (*c_2);
param = _e427;
let _e428 = gradeToHsv_f((&param));
h = _e428;
let _e430 = given.uArcMid;
let _e432 = given.uArcWide;
let _e434 = h[0u];
let _e442 = h[1u];
let _e445 = h[2u];
param_1 = vec3<f32>(fract((_e430 + (_e432 * sin((6.2831855f * (_e434 - 0.32f)))))), (_e442 * 0.9f), _e445);
let _e447 = gradeToRgb_f((&param_1));
let _e448 = (*c_2);
let _e450 = given.uPull;
(*c_2) = mix(_e448, _e447, vec3(_e450));
let _e453 = (*c_2);
let _e455 = (*c_2);
(*c_2) = mix(_e455, vec3(dot(_e453, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e419));
let _e459 = min(_e419, 0.5f);
let _e460 = (*c_2);
return ((_e460 * (1f - (0.2f * _e459))) + vec3((0.024f * _e459)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e416 = (*turn);
let _e417 = (_e416 * 6.2831855f);
let _e418 = cos(_e417);
let _e419 = (*c_3);
let _e421 = (*c_3);
let _e426 = (*c_3);
return (((_e419 * _e418) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e421) * sin(_e417))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e426)) * (1f - _e418)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e415 = (*c_4);
return dot(_e415, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6670_: f32;
var phi_6671_: vec3<f32>;
var phi_6672_: f32;
let _e419 = (*c_5);
let _e423 = given.uTouch[0u];
(*c_5) = (min(_e419, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e423)));
let _e427 = (*c_5);
let _e430 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e427, vec3((1f + (select(1.1f, 0.7f, (_e430 < 0f)) * _e430)))), vec3<f32>(0f, 0f, 0f));
let _e438 = (*c_5);
param_2 = _e438;
let _e439 = worldLight_f((&param_2));
let _e442 = given.uTouch[3u];
phi_6670_ = _e439;
if (_e442 > 0f) {
let _e444 = (*c_5);
(*c_5) = max((_e444 + vec3((_e442 * (1f - (2f * min(_e439, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e452 = (*c_5);
param_3 = _e452;
let _e453 = worldLight_f((&param_3));
phi_6670_ = _e453;
}
let _e455 = phi_6670_;
let _e457 = given.uToned;
if (_e457 > 0f) {
let _e459 = clamp(_e455, 0f, 1f);
if (_e459 < 0.5f) {
let _e463 = given.uTones[0i];
let _e466 = given.uTones[1i];
phi_6671_ = mix(_e463, _e466, vec3(smoothstep(0f, 0.5f, _e459)));
} else {
let _e472 = given.uTones[1i];
let _e475 = given.uTones[2i];
phi_6671_ = mix(_e472, _e475, vec3(smoothstep(0.5f, 1f, _e459)));
}
let _e480 = phi_6671_;
let _e481 = (*c_5);
(*c_5) = mix(_e481, _e480, vec3(_e457));
}
let _e484 = (*c_5);
param_4 = _e484;
let _e485 = worldLight_f((&param_4));
let _e487 = (*c_5);
let _e490 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e485), _e487, vec3((1f + (select(1.2f, 1f, (_e490 < 0f)) * _e490)))), vec3<f32>(0f, 0f, 0f));
let _e500 = given.uMist[3u];
if (_e500 > 0f) {
let _e503 = (*p_1)[1u];
let _e505 = clamp((0.5f + _e503), 0f, 1f);
let _e507 = given.uMistFrom;
if (_e507 < 0f) {
phi_6672_ = mix(1f, (1f - _e505), -(_e507));
} else {
phi_6672_ = mix(1f, _e505, _e507);
}
let _e514 = phi_6672_;
let _e515 = (*c_5);
let _e517 = given.uMist;
(*c_5) = mix(_e515, _e517.xyz, vec3(clamp((_e500 * mix(1f, (1.4f * _e514), abs(_e507))), 0f, 1f)));
}
let _e526 = (*c_5);
let _e528 = given.uEdge;
let _e529 = (*p_1);
return (_e526 * (1f - (_e528 * smoothstep(0.3f, 1.05f, length((_e529 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e415 = (*light);
(*light) = max(_e415, vec3<f32>(0f, 0f, 0f));
let _e417 = (*light);
let _e418 = (*light);
let _e422 = (*light);
(*light) = ((_e417 * (vec3<f32>(1f, 1f, 1f) + (_e418 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e422));
let _e425 = (*light);
return pow(_e425, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bgLit_f(x: ptr<function, f32>) -> f32 {
let _e415 = (*x);
let _e417 = (*x);
let _e420 = given.uCue;
return (smoothstep((_e415 - 0.3f), (_e417 - 0.05f), (1.45f - (1.3f * _e420))) * smoothstep(0f, 0.35f, _e420));
}
fn bgOr_f(c_6: ptr<function, vec2<f32>>) -> f32 {
var phi_6353_: f32;
let _e415 = bgB;
if _e415 {
let _e417 = (*c_6)[0u];
phi_6353_ = ((_e417 * 0.07f) + 0.5f);
} else {
let _e421 = (*c_6)[1u];
phi_6353_ = ((_e421 * 0.1f) + 0.5f);
}
let _e425 = phi_6353_;
return (clamp(_e425, 0f, 1f) * 0.8f);
}
fn bgMute_f(c_7: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e416 = (*c_7);
let _e419 = (*c_7);
let _e420 = (*k);
(*c_7) = max(mix(vec3(dot(_e416, vec3<f32>(0.3f, 0.59f, 0.11f))), _e419, vec3(_e420)), vec3<f32>(0f, 0f, 0f));
let _e424 = (*c_7);
let _e425 = (*c_7);
return (_e424 * _e425);
}
fn bgLight_f(s: ptr<function, BgSeen>, sh: ptr<function, vec2<f32>>, pane: ptr<function, f32>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: f32;
var param_7: vec2<f32>;
var param_8: f32;
var phi_6472_: vec3<f32>;
var phi_6473_: vec3<f32>;
let _e421 = bgSun;
let _e423 = (*sh)[0u];
let _e425 = (*pane);
let _e428 = (*s).n;
let _e429 = bgL;
let _e434 = (*s).sun;
let _e436 = bgSky;
let _e438 = (*sh)[1u];
let _e442 = (*s).n[1u];
let _e447 = bgSun;
let _e449 = (*s).n[1u];
let _e456 = (*s).pos[1u];
let _e457 = max(_e456, 0f);
let _e462 = (*pane);
let _e466 = (*s).sun;
let _e470 = bgHt[0u];
let _e473 = bgHt[1u];
let _e474 = bgB;
let _e479 = (*s).pos;
let _e480 = (vec3<f32>((_e470 + 0.5f), 0.9f, (_e473 + select(0.5f, 0.4f, _e474))) - _e479);
let _e483 = given.uKind[4i];
param_5 = _e483;
param_6 = 1.2f;
let _e484 = bgMute_f((&param_5), (&param_6));
let _e486 = given.uHits;
let _e488 = bgSf;
let _e493 = dot(_e480, _e480);
let _e498 = (((((((_e421 * _e423) * _e425) * clamp(dot(_e428, _e429), 0f, 1f)) * _e434) + ((_e436 * _e438) * (0.66f + (0.34f * _e442)))) + (((((_e447 * vec3<f32>(0.17f, 0.145f, 0.11f)) * clamp((0.6f - (0.6f * _e449)), 0f, 1f)) * exp2((_e457 * -1.7f))) * (0.3f + (0.7f * _e462))) * _e466)) + (((_e484 * _e486) * select(0f, 2f, (abs(_e488) < 0.5f))) * exp2((_e493 * -0.7f))));
let _e499 = bgNight;
phi_6472_ = _e498;
if (_e499 > 0f) {
let _e501 = bgNight;
let _e503 = bgLn;
phi_6472_ = (_e498 + (((vec3<f32>(1f, 0.58f, 0.2f) * _e501) * _e503) * 1.8f));
}
let _e508 = phi_6472_;
let _e511 = given.uOwn[7i];
phi_6473_ = _e508;
if (_e511 > 0f) {
let _e514 = bgLn;
let _e517 = given.uLevel;
phi_6473_ = (_e508 + (((vec3<f32>(1f, 0.66f, 0.36f) * _e511) * _e514) * (0.5f + _e517)));
}
let _e522 = phi_6473_;
let _e523 = bgLn;
let _e525 = (*s).pos[1u];
let _e526 = max(_e525, 0f);
let _e533 = (*s).pos;
param_7 = _e533.xz;
let _e535 = bgOr_f((&param_7));
param_8 = _e535;
let _e536 = bgLit_f((&param_8));
let _e540 = (*s).alb;
let _e543 = (*s).glow;
return ((_e540 * (_e522 + ((vec3<f32>(1f, 0.58f, 0.2f) * ((_e523 * 2.2f) + (0.28f * exp2((_e526 * -0.8f))))) * _e536))) + _e543);
}
fn bgTu_f(v: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e416 = bgCs[0u];
let _e418 = (*v)[0u];
let _e421 = bgCs[1u];
let _e423 = (*v)[1u];
let _e426 = bgCs[0u];
let _e427 = (*v)[1u];
let _e429 = bgCs[1u];
let _e430 = (*v)[0u];
return vec2<f32>(((_e416 * _e418) + (_e421 * _e423)), ((_e426 * _e427) - (_e429 * _e430)));
}
fn bgMeet_f(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, a0_: ptr<function, f32>, sun: ptr<function, bool>, lid: ptr<function, f32>) {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var lo: vec2<f32>;
var hi: vec2<f32>;
var l4_: vec4<f32>;
var h4_: vec4<f32>;
var phi_6249_: f32;
var phi_6252_: f32;
var phi_6253_: vec3<f32>;
var phi_6246_: f32;
let _e425 = (*o);
let _e427 = bgMid;
param_9 = (_e425.xz - _e427);
let _e429 = bgTu_f((&param_9));
(*o)[0u] = _e429.x;
(*o)[2u] = _e429.y;
let _e434 = (*d);
param_10 = _e434.xz;
let _e436 = bgTu_f((&param_10));
(*d)[0u] = _e436.x;
(*d)[2u] = _e436.y;
let _e441 = (*d);
let _e444 = (vec2<f32>(1f, 1f) / (_e441.xz + vec2<f32>(0.000001f, 0.000001f)));
let _e445 = (*o);
let _e448 = (-(_e445.xz) * _e444);
let _e450 = bgD0_;
let _e452 = (abs(_e444) * _e450.xy);
lo = (_e448 - _e452);
hi = (_e448 + _e452);
let _e456 = (*d)[1u];
let _e458 = (1f / (_e456 + 0.000001f));
let _e459 = (*o);
let _e461 = (*d);
let _e463 = dot(_e459.xz, _e461.xz);
let _e464 = (*o);
let _e466 = (*o);
let _e468 = dot(_e464.xz, _e466.xz);
let _e470 = (*a0_);
let _e472 = bgD0_[3u];
let _e473 = bgD0_[3u];
let _e477 = ((_e463 * _e463) - (_e470 * (_e468 - (_e472 * _e473))));
let _e479 = sqrt(max(_e477, 0f));
let _e480 = (*a0_);
let _e481 = (1f / _e480);
let _e483 = bgD0_[2u];
let _e485 = (*o)[1u];
let _e487 = ((_e483 - _e485) * _e458);
let _e489 = lo[0u];
let _e491 = lo[1u];
let _e493 = -(_e463);
let _e496 = max(max(_e489, _e491), ((_e493 - _e479) * _e481));
let _e498 = hi[0u];
let _e500 = hi[1u];
let _e504 = min(min(_e498, _e500), ((_e493 + _e479) * _e481));
let _e505 = (*o)[1u];
let _e506 = bgD0_[2u];
let _e507 = (_e505 - _e506);
let _e508 = bgF1_;
let _e510 = (*d)[1u];
let _e511 = (_e508.xy * _e510);
let _e512 = bgF1_;
let _e515 = bgD1_;
let _e517 = ((_e512.xy * _e507) - _e515.xy);
let _e518 = (*d);
let _e520 = (_e518.xz + _e511);
let _e521 = (*d);
let _e523 = (_e511 - _e521.xz);
let _e529 = (vec4<f32>(_e520.x, _e520.y, _e523.x, _e523.y) + vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f));
let _e530 = (*o);
let _e532 = (_e517 + _e530.xz);
let _e533 = (*o);
let _e535 = (_e517 - _e533.xz);
let _e542 = (-(vec4<f32>(_e532.x, _e532.y, _e535.x, _e535.y)) / _e529);
let _e543 = (_e529 < vec4<f32>(0f, 0f, 0f, 0f));
l4_ = select(vec4<f32>(-10000f, -10000f, -10000f, -10000f), _e542, _e543);
h4_ = select(_e542, vec4<f32>(10000f, 10000f, 10000f, 10000f), _e543);
let _e547 = l4_[0u];
let _e549 = l4_[1u];
let _e552 = l4_[2u];
let _e554 = l4_[3u];
let _e556 = max(max(_e547, _e549), max(_e552, _e554));
let _e558 = h4_[0u];
let _e560 = h4_[1u];
let _e563 = h4_[2u];
let _e565 = h4_[3u];
let _e567 = min(min(_e558, _e560), min(_e563, _e565));
let _e568 = bgFt;
let _e569 = (_e507 + _e568);
let _e570 = (*a0_);
let _e572 = bgF1_[2u];
let _e573 = (*d)[1u];
let _e575 = (*d)[1u];
let _e578 = max((_e570 + ((_e572 * _e573) * _e575)), 0.001f);
let _e579 = bgF1_[2u];
let _e582 = bgF1_[3u];
let _e584 = (*d)[1u];
let _e586 = (_e463 + (((_e579 * _e569) + _e582) * _e584));
let _e587 = bgF1_[2u];
let _e589 = bgF1_[3u];
let _e595 = bgD1_[3u];
let _e596 = bgD1_[3u];
let _e601 = ((_e586 * _e586) - (_e578 * ((_e468 + (((_e587 * _e569) + (2f * _e589)) * _e569)) - (_e595 * _e596))));
let _e603 = sqrt(max(_e601, 0f));
let _e604 = bgFt;
let _e606 = ((_e604 - _e569) * _e458);
let _e608 = bgD1_[2u];
let _e610 = ((_e608 - _e569) * _e458);
let _e611 = (*sun);
if _e611 {
let _e613 = bgF1_[0u];
let _e614 = (_e613 > 0f);
let _e615 = bgTr;
let _e616 = bgLm;
let _e617 = (_e615 || _e616);
let _e618 = bgD0_[2u];
let _e619 = (*lid);
let _e621 = bgD1_[2u];
let _e624 = (*o)[1u];
if _e617 {
let _e627 = -(_e586);
phi_6253_ = vec3<f32>(((_e627 - _e603) / _e578), ((_e627 + _e603) / _e578), _e601);
} else {
if _e614 {
phi_6249_ = max(_e496, _e556);
} else {
phi_6249_ = _e496;
}
let _e635 = phi_6249_;
if _e614 {
phi_6252_ = min(_e504, _e567);
} else {
phi_6252_ = _e504;
}
let _e638 = phi_6252_;
phi_6253_ = vec3<f32>(_e635, min(_e638, (((_e618 + (select(_e619, 1f, _e614) * _e621)) - _e624) * _e458)), _e477);
}
let _e642 = phi_6253_;
bgIn0_ = _e642;
if _e617 {
let _e644 = bgIn0_[1u];
bgIn0_[1u] = min(_e644, _e610);
}
} else {
let _e646 = (*d)[1u];
let _e649 = max(_e496, select(-10000f, _e487, (_e646 < 0f)));
let _e650 = (*d)[1u];
let _e653 = min(_e504, select(_e487, 10000f, (_e650 < 0f)));
let _e660 = bgD0_[3u];
let _e663 = bgPx;
bgIn0_ = vec3<f32>(_e649, select(-10000f, _e653, (_e477 > 0f)), clamp((min(((_e653 - _e649) * 0.37f), (((_e477 * _e481) * 0.5f) / _e660)) / _e663), 0f, 1f));
let _e669 = -(_e586);
let _e672 = max(max(_e556, min(_e606, _e610)), ((_e669 - _e603) / _e578));
let _e677 = min(min(_e567, max(_e606, _e610)), ((_e669 + _e603) / _e578));
let _e678 = (*d)[1u];
let _e680 = (_e569 + (_e678 * _e672));
let _e681 = bgF1_[2u];
if (_e681 < 0f) {
let _e683 = bgD1_[3u];
let _e684 = bgD1_[3u];
let _e686 = bgF1_[2u];
let _e688 = bgF1_[3u];
phi_6246_ = sqrt(max(((_e683 * _e684) - (((_e686 * _e680) + (2f * _e688)) * _e680)), 0.0001f));
} else {
let _e695 = bgD1_[3u];
phi_6246_ = _e695;
}
let _e697 = phi_6246_;
let _e706 = bgPx;
bgIn1_ = vec3<f32>(_e672, select(-10000f, _e677, (_e601 > 0f)), clamp((min(((_e677 - _e672) * 0.37f), (_e601 / ((2f * _e578) * _e697))) / _e706), 0f, 1f));
}
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_283_: bool;
var phi_290_: bool;
var phi_297_: bool;
let _e416 = (*uv)[0u];
let _e417 = (_e416 < 0f);
phi_283_ = _e417;
if !(_e417) {
let _e419 = (*uv)[0u];
phi_283_ = (_e419 > 1f);
}
let _e422 = phi_283_;
phi_290_ = _e422;
if !(_e422) {
let _e425 = (*uv)[1u];
phi_290_ = (_e425 < 0f);
}
let _e428 = phi_290_;
phi_297_ = _e428;
if !(_e428) {
let _e431 = (*uv)[1u];
phi_297_ = (_e431 > 1f);
}
let _e434 = phi_297_;
if _e434 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e435 = (*uv);
let _e436 = textureSample(uMapT, uMapS, _e435);
return _e436;
}
fn bgHash_f(p_2: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e415 = (*p_2);
let _e418 = fract((_e415.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
let _e423 = (_e418 + vec4(dot(_e418, (_e418.wzxy + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)))));
return fract(((_e423.xxyz + _e423.yzzw) * _e423.zywx));
}
fn bgFe_f(c_8: ptr<function, vec2<f32>>) {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var hf: vec2<f32>;
var phi_516_: bool;
var phi_531_: bool;
var phi_5974_: f32;
var phi_557_: bool;
var phi_5975_: f32;
var phi_618_: bool;
var phi_5955_: f32;
var phi_658_: bool;
var phi_678_: bool;
var phi_5956_: bool;
var phi_699_: bool;
var phi_717_: bool;
var phi_5957_: bool;
var phi_728_: bool;
var phi_5961_: f32;
var phi_6086_: bool;
var phi_6062_: f32;
var phi_6029_: vec2<f32>;
var phi_6013_: f32;
var phi_5999_: f32;
var phi_818_: bool;
var phi_827_: bool;
var phi_841_: bool;
var phi_848_: bool;
var phi_862_: bool;
var phi_6133_: f32;
var phi_6115_: f32;
var phi_6055_: f32;
var phi_920_: bool;
var phi_921_: bool;
var phi_6052_: vec4<f32>;
var phi_6057_: f32;
var phi_6073_: f32;
var phi_6074_: f32;
var phi_6072_: f32;
var phi_6075_: f32;
var phi_6076_: f32;
var phi_6103_: f32;
var phi_6104_: f32;
var phi_6105_: f32;
var phi_6106_: f32;
var phi_1115_: bool;
var phi_1138_: bool;
var phi_6121_: bool;
var phi_1149_: bool;
var phi_6140_: f32;
var phi_6141_: f32;
var phi_6142_: f32;
var phi_6185_: f32;
var phi_6155_: f32;
var phi_1210_: bool;
var phi_1222_: bool;
var phi_6156_: f32;
var phi_6157_: f32;
var phi_6158_: f32;
var phi_6162_: f32;
var phi_6163_: f32;
var phi_6165_: f32;
var phi_6237_: f32;
var phi_6193_: f32;
var phi_6172_: f32;
var phi_6229_: f32;
var phi_6189_: vec2<f32>;
var phi_6190_: vec2<f32>;
var phi_6195_: f32;
var phi_6202_: vec2<f32>;
var phi_6242_: f32;
var phi_6244_: f32;
var phi_6239_: f32;
var phi_6241_: f32;
var phi_6245_: vec4<f32>;
let _e418 = (*c_8);
bgMid = (_e418 + vec2<f32>(0.5f, 0.5f));
let _e420 = (*c_8);
let _e422 = bgSf;
param_11 = ((_e420 + vec2<f32>(61f, 61f)) + vec2((_e422 * 17f)));
let _e426 = bgHash_f((&param_11));
bgH = _e426;
let _e428 = bgH[2u];
let _e431 = bgH[0u];
let _e434 = fract(((_e428 * 7.7f) + (_e431 * 3.1f)));
let _e436 = given.uTime;
let _e438 = bgH[0u];
let _e442 = abs((fract(((_e436 * 0.021f) + _e438)) - 0.5f));
let _e443 = (_e442 * 2f);
let _e445 = bgH[3u];
let _e447 = ((_e445 - 0.5f) * 0.2f);
let _e453 = (*c_8)[0u];
let _e458 = (*c_8)[1u];
let _e459 = (_e458 > 0.5f);
let _e460 = bgB;
if _e460 {
let _e461 = bgSf;
let _e462 = (_e461 < 0.5f);
let _e463 = (*c_8)[1u];
let _e467 = bgSf;
let _e469 = ((abs((_e463 - 0.5f)) < 1f) && (_e467 > -0.5f));
let _e470 = (*c_8)[0u];
let _e473 = bgSf;
let _e476 = (*c_8)[1u];
let _e481 = ((_e469 && _e462) && _e459);
phi_516_ = _e481;
if _e481 {
let _e482 = (*c_8)[0u];
phi_516_ = (abs((_e482 - 3.5f)) < 3f);
}
let _e487 = phi_516_;
bgPeg = _e487;
let _e491 = ((_e469 && !(_e459)) && (_e434 < 0.22f));
phi_531_ = _e491;
if _e491 {
let _e492 = bgH[0u];
phi_531_ = (_e492 < 0.5f);
}
let _e495 = phi_531_;
bgTr = _e495;
let _e496 = bgTr;
let _e499 = bgPeg;
let _e501 = ((_e469 && !(_e496)) && !(_e499));
phi_557_ = _e501;
if _e501 {
let _e503 = bgH[1u];
if _e462 {
phi_5974_ = select(0.36f, 0.5f, _e459);
} else {
phi_5974_ = select(0.5f, 0.9f, _e459);
}
let _e507 = phi_5974_;
phi_557_ = (_e503 < _e507);
}
let _e510 = phi_557_;
bgHo = _e510;
bgLm = false;
let _e511 = bgH[0u];
if _e459 {
let _e514 = bgH[0u];
phi_5975_ = (0.35f + (0.15f * _e514));
} else {
phi_5975_ = 0f;
}
let _e518 = phi_5975_;
phi_6086_ = false;
phi_6062_ = ((0.4f + (0.4f * _e511)) + _e518);
phi_6029_ = vec2<f32>(((_e470 + 8f) * 0.0625f), ((0.4f + (0.5f * _e473)) - (0.2f * _e476)));
phi_6013_ = 1f;
phi_5999_ = _e447;
} else {
let _e520 = bgMid;
let _e521 = bgMid;
let _e523 = dot((_e520 * _e521), vec2<f32>(0.74f, 1f));
let _e524 = bgH[0u];
let _e528 = bgH[3u];
let _e531 = given.uOwn[2i];
let _e532 = (_e528 >= _e531);
phi_618_ = _e532;
if _e532 {
let _e533 = (*c_8)[0u];
let _e537 = (*c_8)[1u];
phi_618_ = (min(fract(((_e533 * 0.25f) + 0.25f)), (fract(((_e537 * 0.3333334f) + 0.01f)) - 0.1f)) < 0.1f);
}
let _e545 = phi_618_;
if (_e531 > 0f) {
phi_5955_ = (24f * exp2((4f * _e531)));
} else {
phi_5955_ = 24f;
}
let _e551 = phi_5955_;
let _e552 = ((_e523 + ((_e524 - 0.5f) * 17f)) < _e551);
let _e553 = (*c_8)[0u];
let _e556 = (*c_8)[1u];
let _e560 = (*c_8)[1u];
let _e561 = (_e560 == 3f);
phi_658_ = _e561;
if _e561 {
let _e563 = bgMid[0u];
phi_658_ = (abs(_e563) < 5f);
}
let _e567 = phi_658_;
bgPeg = _e567;
let _e569 = bgPeg;
let _e571 = ((_e552 && _e545) && !(_e569));
phi_678_ = _e571;
if _e571 {
let _e572 = (*c_8)[0u];
let _e573 = (*c_8)[1u];
phi_678_ = (fract((((_e572 + (_e573 * 2f)) * 0.3333334f) + 0.01f)) < 0.3f);
}
let _e581 = phi_678_;
bgLm = _e581;
let _e582 = !(_e545);
let _e583 = bgPeg;
let _e585 = (_e582 && !(_e583));
phi_699_ = _e585;
if _e585 {
if _e552 {
let _e587 = bgH[1u];
phi_5956_ = (_e587 < 0.15f);
} else {
let _e590 = bgH[1u];
phi_5956_ = (_e590 < 0.07f);
}
let _e593 = phi_5956_;
phi_699_ = _e593;
}
let _e595 = phi_699_;
bgTr = _e595;
let _e596 = !(_e552);
let _e597 = bgPeg;
let _e598 = !(_e597);
phi_728_ = _e598;
if _e598 {
if _e552 {
phi_717_ = _e582;
if _e582 {
let _e600 = bgH[1u];
phi_717_ = (_e600 > 0.2f);
}
let _e603 = phi_717_;
phi_5957_ = _e603;
} else {
let _e605 = bgH[1u];
phi_5957_ = ((_e605 > 0.955f) && (_e523 > 30f));
}
let _e610 = phi_5957_;
phi_728_ = _e610;
}
let _e612 = phi_728_;
bgHo = _e612;
if _e596 {
phi_5961_ = 0.3f;
} else {
let _e613 = bgH[0u];
let _e615 = bgH[3u];
let _e621 = bgH[2u];
phi_5961_ = ((0.3f + ((0.35f * _e613) * _e615)) + (max((0.5f - (0.02f * _e523)), 0f) * _e621));
}
let _e625 = phi_5961_;
phi_6086_ = _e596;
phi_6062_ = _e625;
phi_6029_ = vec2<f32>(((_e553 + 6f) * 0.0833333f), (0.5f - (_e556 * 0.1f)));
phi_6013_ = select(1f, 0.7f, _e596);
phi_5999_ = (_e447 * select(1f, 13f, _e596));
}
let _e630 = phi_6086_;
let _e632 = phi_6062_;
let _e634 = phi_6029_;
let _e636 = phi_6013_;
let _e638 = phi_5999_;
let _e639 = (*c_8);
let _e640 = bgHt;
let _e643 = bgSf;
let _e645 = (all((_e639 == _e640)) && (_e643 < 0.5f));
let _e646 = bgHo;
bgHo = (_e646 || _e645);
let _e648 = bgTr;
let _e649 = !(_e645);
bgTr = (_e648 && _e649);
let _e651 = bgLm;
bgLm = (_e651 && _e649);
let _e653 = select(_e434, 0.1f, _e645);
let _e656 = given.uOwn[1i];
let _e658 = max(-(_e656), 0f);
let _e661 = given.uOwn[6i];
let _e662 = max(_e661, 0f);
let _e663 = bgH[0u];
let _e666 = bgH[1u];
let _e669 = fract(((_e663 * 41f) + (_e666 * 17f)));
let _e670 = bgDye;
phi_6133_ = _e636;
phi_6115_ = _e653;
phi_6055_ = _e638;
if (_e670 > 0f) {
phi_818_ = _e649;
if _e649 {
let _e674 = given.uOwn[2i];
phi_818_ = (_e669 < (-0.9f * _e674));
}
let _e678 = phi_818_;
if _e678 {
bgPeg = false;
bgLm = false;
bgTr = false;
bgHo = false;
}
let _e679 = bgB;
phi_827_ = _e679;
if _e679 {
let _e682 = given.uOwn[2i];
phi_827_ = (_e682 > 0f);
}
let _e685 = phi_827_;
let _e686 = bgPeg;
let _e689 = bgTr;
let _e691 = ((_e685 && !(_e686)) && !(_e689));
phi_841_ = _e691;
if _e691 {
let _e692 = (*c_8)[1u];
phi_841_ = (abs((_e692 - 0.5f)) < 1f);
}
let _e697 = phi_841_;
phi_848_ = _e697;
if _e697 {
let _e700 = given.uOwn[2i];
phi_848_ = (_e669 < _e700);
}
let _e703 = phi_848_;
if _e703 {
bgHo = true;
}
let _e704 = bgHo;
let _e705 = (_e704 && _e649);
phi_862_ = _e705;
if _e705 {
phi_862_ = (_e669 < _e656);
}
let _e708 = phi_862_;
if _e708 {
bgHo = false;
bgTr = true;
}
let _e709 = bgH[1u];
let _e714 = bgStrict;
let _e718 = bgH[3u];
let _e723 = bgH;
let _e728 = bgMid;
bgMid = (_e728 + (((_e723.zx - vec2<f32>(0.5f, 0.5f)) * 0.22f) * _e662));
let _e730 = bgStrict;
phi_6133_ = (_e636 * mix(1f, (0.45f + (0.4f * _e718)), _e662));
phi_6115_ = mix(_e653, 0.3f, _e730);
phi_6055_ = ((_e638 + (((_e709 - 0.5f) * 1.5f) * _e662)) * (1f - max(_e658, _e714)));
}
let _e733 = phi_6133_;
let _e735 = phi_6115_;
let _e737 = phi_6055_;
let _e738 = bgHo;
let _e739 = bgTr;
let _e741 = bgPeg;
let _e743 = bgLm;
bgAny = (((_e738 || _e739) || _e741) || _e743);
let _e745 = bgHo;
phi_921_ = _e745;
if !(_e745) {
let _e747 = bgTr;
phi_920_ = _e747;
if _e747 {
phi_920_ = (_e656 > 0f);
}
let _e750 = phi_920_;
phi_921_ = _e750;
}
let _e752 = phi_921_;
if _e752 {
param_12 = _e634;
let _e753 = piece_f((&param_12));
phi_6052_ = _e753;
} else {
phi_6052_ = vec4<f32>(0f, 0f, 0f, 0f);
}
let _e755 = phi_6052_;
bgM = _e755;
let _e756 = bgPeg;
bgCs = vec2<f32>(1f, select(_e737, 0f, _e756));
let _e760 = bgCs[1u];
let _e761 = bgCs[1u];
let _e765 = bgCs;
bgCs = (_e765 * inverseSqrt((1f + (_e760 * _e761))));
let _e767 = bgPeg;
if _e767 {
let _e768 = (*c_8)[0u];
phi_6057_ = (fract((_e768 * 0.25f)) * 4f);
} else {
let _e772 = bgH[2u];
phi_6057_ = floor((_e772 * 3.99f));
}
let _e776 = phi_6057_;
bgKi = _e776;
let _e778 = bgM[3u];
let _e783 = bgPeg;
if _e783 {
let _e784 = bgB;
if _e784 {
let _e785 = (*c_8)[0u];
phi_6073_ = (0.06f * _e785);
} else {
let _e787 = bgH[0u];
phi_6073_ = (0.2f * _e787);
}
let _e790 = phi_6073_;
let _e792 = bgB;
if _e792 {
let _e793 = (*c_8)[0u];
phi_6074_ = ((_e793 * 2.6f) - 2f);
} else {
let _e796 = (*c_8)[0u];
phi_6074_ = ((_e796 * 1.6f) + 8f);
}
let _e800 = phi_6074_;
let _e805 = given.uBands[i32(clamp(_e800, 0f, 15f))];
phi_6075_ = ((0.42f + _e790) + (0.75f * _e805));
} else {
if _e645 {
let _e808 = bgM[3u];
let _e812 = given.uHits;
phi_6072_ = ((1f + (0.15f * _e808)) + ((0.4f * _e812) * (1f - _e812)));
} else {
phi_6072_ = (_e632 + ((0.65f * _e778) * (1.7f - _e632)));
}
let _e818 = phi_6072_;
phi_6075_ = _e818;
}
let _e820 = phi_6075_;
let _e821 = bgDye;
phi_6103_ = _e820;
if (_e821 > 0f) {
let _e823 = bgM[3u];
let _e826 = bgB;
let _e830 = bgPeg;
let _e832 = bgStrict;
let _e837 = given.uOwn[0i];
if (_e837 < 0f) {
phi_6076_ = 1.7f;
} else {
let _e839 = bgB;
phi_6076_ = select(1.1f, 0.75f, _e839);
}
let _e842 = phi_6076_;
let _e845 = bgH[2u];
phi_6103_ = (mix(_e820, ((0.55f + (0.6f * _e823)) * select(1f, 1.5f, (_e826 && _e459))), select(_e832, 0f, (_e830 || _e645))) * (exp2((_e837 * _e842)) * mix(1f, (0.5f + _e845), _e662)));
}
let _e851 = phi_6103_;
let _e852 = bgTr;
if _e852 {
phi_6106_ = 0.2f;
} else {
let _e853 = bgLm;
if _e853 {
phi_6105_ = 0.56f;
} else {
if _e630 {
phi_6104_ = _e851;
} else {
phi_6104_ = (_e851 + ((_e443 * _e443) * (0.39f - (_e442 * 0.52f))));
}
let _e856 = phi_6104_;
phi_6105_ = _e856;
}
let _e858 = phi_6105_;
phi_6106_ = _e858;
}
let _e860 = phi_6106_;
let _e862 = bgPeg;
let _e863 = ((_e735 < 0.2f) || _e862);
phi_1115_ = _e863;
if _e863 {
phi_1115_ = (_e656 > -0.5f);
}
let _e866 = phi_1115_;
let _e867 = bgTr;
let _e869 = bgLm;
let _e870 = ((_e866 || _e867) || _e869);
let _e871 = bgPeg;
if _e871 {
phi_6121_ = (fract((_e453 * 0.5f)) < 0.25f);
} else {
let _e872 = bgLm;
let _e873 = !(_e872);
phi_1138_ = _e873;
if _e873 {
let _e874 = bgH[3u];
phi_1138_ = ((fract((_e874 * 5f)) < 0.6f) || _e645);
}
let _e880 = phi_1138_;
phi_6121_ = _e880;
}
let _e882 = phi_6121_;
let _e883 = bgLm;
phi_1149_ = _e883;
if !(_e883) {
let _e885 = bgTr;
phi_1149_ = (_e885 && !(_e882));
}
let _e889 = phi_1149_;
let _e890 = bgPeg;
if _e890 {
phi_6142_ = 0.3f;
} else {
let _e891 = bgTr;
if _e891 {
phi_6141_ = 0.055f;
} else {
let _e892 = bgLm;
if _e892 {
phi_6140_ = 0.03f;
} else {
let _e893 = bgH[2u];
phi_6140_ = ((0.34f + (0.07f * _e893)) * _e733);
}
let _e898 = phi_6140_;
phi_6141_ = _e898;
}
let _e900 = phi_6141_;
phi_6142_ = _e900;
}
let _e902 = phi_6142_;
let _e903 = bgH[3u];
let _e906 = (_e902 * (0.82f + (0.18f * _e903)));
let _e907 = bgHo;
let _e908 = bgPeg;
phi_6185_ = _e906;
phi_6155_ = _e902;
if (_e907 || _e908) {
let _e910 = bgStrict;
let _e913 = bgStrict;
phi_6185_ = mix(mix(_e906, 0.36f, _e913), 0.495f, _e658);
phi_6155_ = mix(mix(_e902, 0.36f, _e910), 0.495f, _e658);
}
let _e917 = phi_6185_;
let _e919 = phi_6155_;
let _e920 = (_e735 < 0.5f);
phi_1210_ = _e920;
if _e920 {
phi_1210_ = !((_e658 > 0.5f));
}
let _e924 = phi_1210_;
let _e927 = ((_e735 < 0.7f) && !(_e924));
phi_1222_ = _e927;
if _e927 {
phi_1222_ = !((_e658 > 0.5f));
}
let _e931 = phi_1222_;
let _e932 = (_e924 || _e931);
let _e933 = bgHo;
bgAr = (((_e933 && (_e735 > 0.7f)) && (_e735 < 0.84f)) && (_e658 < 0.5f));
let _e940 = bgTr;
if _e940 {
phi_6157_ = 0.3f;
} else {
let _e941 = bgLm;
if _e941 {
phi_6156_ = 0.1f;
} else {
phi_6156_ = (_e919 * 1.12f);
}
let _e944 = phi_6156_;
phi_6157_ = _e944;
}
let _e946 = phi_6157_;
if _e882 {
let _e947 = bgTr;
phi_6158_ = select(1.7f, 2.9f, _e947);
} else {
phi_6158_ = 1f;
}
let _e950 = phi_6158_;
if _e870 {
phi_6165_ = (_e946 * _e950);
} else {
if _e924 {
phi_6163_ = _e919;
} else {
if _e931 {
phi_6162_ = (_e919 * 1.25f);
} else {
let _e953 = bgAr;
phi_6162_ = select(0.3f, 0.18f, _e953);
}
let _e956 = phi_6162_;
phi_6163_ = _e956;
}
let _e958 = phi_6163_;
phi_6165_ = _e958;
}
let _e960 = phi_6165_;
let _e961 = bgTr;
let _e962 = bgDye;
phi_6237_ = _e950;
phi_6193_ = _e946;
phi_6172_ = _e960;
if (_e961 && (_e962 > 0f)) {
let _e970 = bgH[3u];
let _e974 = bgM[3u];
let _e978 = (_e946 * (((1f + ((0.4f * _e669) * max(_e656, 0f))) * (1f - ((0.3f * _e662) * _e970))) * (1f + (0.3f * _e974))));
let _e981 = given.uOwn[0i];
let _e984 = (_e950 * exp2((0.5f * _e981)));
phi_6237_ = _e984;
phi_6193_ = _e978;
phi_6172_ = (_e978 * _e984);
}
let _e987 = phi_6237_;
let _e989 = phi_6193_;
let _e991 = phi_6172_;
let _e993 = bgTr;
let _e996 = bgLm;
phi_6229_ = _e991;
if (((_e658 > 0f) && !(_e993)) && !(_e996)) {
phi_6229_ = (_e991 * (1f - (0.97f * _e658)));
}
let _e1003 = phi_6229_;
if _e932 {
phi_6190_ = (vec2<f32>(_e919, _e917) + vec2<f32>(0.035f, 0.035f));
} else {
let _e1006 = bgAr;
if _e1006 {
phi_6189_ = vec2<f32>((_e919 * 0.5f), (_e917 * 0.97f));
} else {
phi_6189_ = (vec2<f32>(_e919, _e917) * mix(0.62f, -0.1f, _e658));
}
let _e1014 = phi_6189_;
phi_6190_ = _e1014;
}
let _e1016 = phi_6190_;
hf = _e1016;
if _e889 {
phi_6195_ = -(_e989);
} else {
phi_6195_ = 0f;
}
let _e1019 = phi_6195_;
bgFt = _e1019;
if _e870 {
phi_6202_ = vec2<f32>(99f, 99f);
} else {
phi_6202_ = vec2<f32>(_e919, _e917);
}
let _e1022 = phi_6202_;
bgD0_ = vec4<f32>(_e1022.x, _e1022.y, _e860, select(99f, _e919, _e870));
let _e1028 = select(_e1016, vec2<f32>(99f, 99f), vec2(_e870));
bgD1_ = vec4<f32>(_e1028.x, _e1028.y, _e1003, select(99f, _e989, _e870));
let _e1033 = (1f / _e987);
if _e870 {
if _e882 {
phi_6242_ = ((-1f / _e987) * _e1033);
} else {
phi_6242_ = 1f;
}
let _e1037 = phi_6242_;
if _e882 {
phi_6244_ = (_e1033 * _e989);
} else {
phi_6244_ = 0f;
}
let _e1040 = phi_6244_;
phi_6245_ = vec4<f32>(0f, 0f, _e1037, _e1040);
} else {
if _e932 {
let _e1043 = hf[0u];
phi_6239_ = (_e1043 / _e1003);
} else {
phi_6239_ = 0f;
}
let _e1046 = phi_6239_;
if _e931 {
let _e1048 = hf[1u];
phi_6241_ = (_e1048 / _e1003);
} else {
phi_6241_ = 0f;
}
let _e1051 = phi_6241_;
phi_6245_ = vec4<f32>(_e1046, _e1051, 0f, 0f);
}
let _e1054 = phi_6245_;
bgF1_ = _e1054;
return;
}
fn bgHigh_f(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
var phi_2008_: bool;
var phi_6254_: f32;
let _e416 = (*a);
(*a) = (_e416 * vec2<f32>(0.8f, 1f));
let _e418 = (*b);
(*b) = (_e418 * vec2<f32>(0.8f, 1f));
let _e420 = bgDye;
if (_e420 > 0f) {
let _e424 = given.uOwn[0i];
phi_6254_ = (1.96f + (1.7f * max(_e424, 0f)));
} else {
let _e428 = bgB;
let _e429 = !(_e428);
phi_2008_ = _e429;
if _e429 {
let _e430 = (*a);
let _e431 = (*a);
let _e433 = (*b);
let _e434 = (*b);
phi_2008_ = (min(dot(_e430, _e431), dot(_e433, _e434)) > 38f);
}
let _e439 = phi_2008_;
phi_6254_ = select(1.96f, 1.1f, _e439);
}
let _e442 = phi_6254_;
return _e442;
}
fn bgShade_f(o_1: ptr<function, vec3<f32>>, face: ptr<function, f32>, sun_1: ptr<function, bool>) -> vec2<f32> {
var d_1: vec3<f32>;
var c_9: vec2<f32>;
var st: vec2<f32>;
var id: vec2<f32>;
var tm: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: bool;
var param_20: f32;
var param_21: vec2<f32>;
var phi_6271_: f32;
var phi_6264_: f32;
var phi_6255_: i32;
var phi_6324_: vec2<f32>;
var phi_6308_: bool;
var phi_6293_: vec2<f32>;
var phi_2112_: bool;
var phi_2120_: bool;
var phi_6256_: i32;
var phi_2162_: bool;
var phi_2169_: bool;
var phi_6257_: f32;
var phi_6278_: vec2<f32>;
var phi_2235_: bool;
var phi_6328_: vec2<f32>;
var phi_6312_: bool;
var phi_6297_: vec2<f32>;
var phi_6283_: f32;
var phi_2289_: bool;
var phi_2302_: bool;
var phi_2303_: bool;
var phi_6348_: f32;
var phi_6338_: f32;
var phi_6323_: vec2<f32>;
var phi_6307_: bool;
var phi_6292_: vec2<f32>;
var phi_6320_: f32;
var phi_6351_: f32;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: bool;
var local_4: vec2<f32>;
let _e431 = bgL;
d_1 = _e431;
let _e432 = (*o_1);
let _e434 = floor(_e432.xz);
c_9 = _e434;
let _e435 = _e431.xz;
let _e436 = sign(_e435);
st = _e436;
let _e438 = (vec2<f32>(1f, 1f) / abs(_e435));
id = _e438;
let _e440 = (*o_1);
tm = (((_e436 * ((_e434 + vec2<f32>(0.5f, 0.5f)) - _e440.xz)) + vec2<f32>(0.5f, 0.5f)) * _e438);
let _e447 = given.uTone;
let _e449 = bgPx;
let _e452 = d_1[1u];
let _e454 = (_e435 / vec2(_e452));
let _e456 = (*o_1);
let _e459 = (*o_1)[1u];
let _e464 = (*o_1);
let _e466 = (*o_1)[1u];
param_13 = (_e456.xz + (_e454 * max((1f - _e459), 0f)));
param_14 = (_e464.xz + (_e454 * max((1.96f - _e466), 0f)));
let _e471 = bgHigh_f((&param_13), (&param_14));
phi_6271_ = 1f;
phi_6264_ = 1f;
phi_6255_ = 0i;
phi_6324_ = vec2<f32>(-9f, -9f);
phi_6308_ = false;
phi_6293_ = vec2<f32>(0f, 0f);
loop {
let _e473 = phi_6271_;
let _e475 = phi_6264_;
let _e477 = phi_6255_;
let _e479 = phi_6324_;
let _e481 = phi_6308_;
let _e483 = phi_6293_;
phi_6348_ = _e475;
phi_6338_ = _e473;
phi_6323_ = _e479;
phi_6307_ = _e481;
phi_6292_ = _e483;
if (_e477 < 20i) {
let _e485 = (_e477 > 9i);
phi_2112_ = _e485;
if _e485 {
let _e488 = given.uOwn[0i];
phi_2112_ = (_e488 < 0.5f);
}
let _e491 = phi_2112_;
phi_2120_ = _e491;
if _e491 {
let _e494 = given.uOwn[4i];
phi_2120_ = (_e494 > -0.3f);
}
let _e497 = phi_2120_;
if _e497 {
phi_6348_ = _e475;
phi_6338_ = _e473;
phi_6323_ = _e479;
phi_6307_ = _e481;
phi_6292_ = _e483;
break;
}
let _e498 = c_9;
param_15 = _e498;
bgFe_f((&param_15));
phi_6256_ = 0i;
loop {
let _e500 = phi_6256_;
let _e502 = bgAny;
if ((_e500 < 1i) && _e502) {
let _e506 = (*o_1);
param_16 = _e506;
param_17 = _e431;
param_18 = dot(_e435, _e435);
param_19 = true;
param_20 = select(0.55f, 0f, (_e477 == 0i));
bgMeet_f((&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
continue;
} else {
break;
}
continuing {
phi_6256_ = (_e500 + 1i);
}
}
let _e509 = bgIn0_[0u];
let _e510 = max(_e509, 0f);
let _e511 = bgAny;
phi_2162_ = _e511;
if _e511 {
let _e513 = bgIn0_[2u];
phi_2162_ = (_e513 > 0f);
}
let _e516 = phi_2162_;
phi_2169_ = _e516;
if _e516 {
let _e518 = bgIn0_[1u];
phi_2169_ = (_e518 > _e510);
}
let _e521 = phi_2169_;
if _e521 {
let _e523 = bgIn0_[1u];
phi_6257_ = (_e523 - _e510);
} else {
phi_6257_ = 0f;
}
let _e526 = phi_6257_;
let _e531 = (_e475 * (1f - smoothstep(0f, ((3f * _e449) + (mix(0.3f, 0.1f, _e447) * _e510)), _e526)));
let _e539 = (_e473 * (1f - ((0.5f * min((_e526 * 2f), 1f)) / (1f + (_e510 * 2.5f)))));
local = _e539;
local_1 = _e531;
phi_6328_ = _e479;
phi_6312_ = _e481;
phi_6297_ = _e483;
if (_e477 == 0i) {
let _e541 = (*o_1);
let _e543 = bgMid;
param_21 = (_e541.xz - _e543);
let _e545 = bgTu_f((&param_21));
let _e546 = bgAny;
if _e546 {
let _e547 = bgD0_;
let _e549 = bgD0_;
phi_6278_ = min(_e547.xy, _e549.ww);
} else {
phi_6278_ = vec2<f32>(-9f, -9f);
}
let _e553 = phi_6278_;
let _e554 = bgLm;
phi_2235_ = _e554;
if !(_e554) {
let _e558 = given.uOwn[7i];
let _e560 = bgHo;
let _e562 = bgB;
phi_2235_ = (((_e558 > 0f) && _e560) && !(_e562));
}
let _e566 = phi_2235_;
phi_6328_ = _e553;
phi_6312_ = _e566;
phi_6297_ = _e545;
}
let _e568 = phi_6328_;
let _e570 = phi_6312_;
let _e572 = phi_6297_;
let _e574 = tm[0u];
let _e576 = tm[1u];
local_2 = _e568;
local_3 = _e570;
local_4 = _e572;
if (_e574 < _e576) {
let _e578 = tm[0u];
let _e580 = id[0u];
let _e581 = tm[0u];
tm[0u] = (_e581 + _e580);
let _e584 = st[0u];
let _e586 = c_9[0u];
c_9[0u] = (_e586 + _e584);
phi_6283_ = _e578;
} else {
let _e588 = tm[1u];
let _e590 = id[1u];
let _e591 = tm[1u];
tm[1u] = (_e591 + _e590);
let _e594 = st[1u];
let _e596 = c_9[1u];
c_9[1u] = (_e596 + _e594);
phi_6283_ = _e588;
}
let _e599 = phi_6283_;
let _e600 = (*sun_1);
let _e603 = (!(_e600) && (_e477 > 1i));
phi_2289_ = _e603;
if !(_e603) {
let _e605 = (*o_1)[1u];
let _e606 = d_1[1u];
phi_2289_ = ((_e605 + (_e606 * _e599)) > _e471);
}
let _e611 = phi_2289_;
let _e613 = (_e611 || (_e531 < 0.02f));
phi_2303_ = _e613;
if !(_e613) {
let _e615 = bgB;
phi_2302_ = _e615;
if _e615 {
let _e617 = c_9[1u];
phi_2302_ = (_e617 < -0.5f);
}
let _e620 = phi_2302_;
phi_2303_ = _e620;
}
let _e622 = phi_2303_;
if _e622 {
phi_6348_ = _e531;
phi_6338_ = _e539;
phi_6323_ = _e568;
phi_6307_ = _e570;
phi_6292_ = _e572;
break;
}
continue;
} else {
break;
}
continuing {
let _e659 = local;
phi_6271_ = _e659;
let _e662 = local_1;
phi_6264_ = _e662;
phi_6255_ = (_e477 + 1i);
let _e666 = local_2;
phi_6324_ = _e666;
let _e669 = local_3;
phi_6308_ = _e669;
let _e672 = local_4;
phi_6293_ = _e672;
}
}
let _e625 = phi_6348_;
let _e627 = phi_6338_;
let _e629 = phi_6323_;
let _e631 = phi_6307_;
let _e633 = phi_6292_;
let _e634 = abs(_e633);
if _e631 {
let _e635 = dot(_e634, _e634);
phi_6320_ = max((exp2((_e635 * -9f)) - 0.1f), 0f);
} else {
phi_6320_ = 0f;
}
let _e642 = phi_6320_;
bgLn = _e642;
let _e643 = (*face);
phi_6351_ = _e627;
if (_e643 > 0.5f) {
let _e647 = length(max((_e634 - _e629), vec2<f32>(0f, 0f)));
phi_6351_ = (_e627 * (1f - (0.4f * exp2((_e647 * -12f)))));
}
let _e655 = phi_6351_;
return vec2<f32>(_e625, _e655);
}
fn bgOff_f(lo_1: ptr<function, f32>, hi_1: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e417 = (*lo_1);
let _e418 = (*hi_1);
let _e419 = (*x_1);
return (1f - smoothstep(_e417, _e418, _e419));
}
fn bgPane_f(o_2: ptr<function, vec3<f32>>) -> f32 {
var q_1: vec2<f32>;
var e: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var phi_6354_: f32;
let _e423 = bgB;
if _e423 {
let _e424 = (*o_2);
let _e425 = bgL;
let _e427 = bgL[2u];
let _e432 = (*o_2)[2u];
q_1 = (_e424 - ((_e425 / vec3(min(_e427, -0.2f))) * (_e432 - 2f))).xy;
let _e438 = q_1[0u];
let _e441 = q_1[1u];
let _e445 = q_1[1u];
q_1 = vec2<f32>((((_e438 * 0.095f) + (_e441 * 0.035f)) + 0.06f), ((_e445 * 0.13f) + 0.06f));
let _e449 = bgSf;
if (_e449 < -0.5f) {
phi_6354_ = 9f;
} else {
let _e451 = q_1[1u];
phi_6354_ = max(_e451, 0f);
}
let _e454 = phi_6354_;
q_1[1u] = _e454;
} else {
let _e455 = (*o_2);
let _e457 = bgL;
let _e460 = bgL[1u];
let _e464 = (*o_2)[1u];
q_1 = (((mat2x2<f32>(vec2<f32>(0.8776f, 0.4794f), vec2<f32>(-0.4794f, 0.8776f)) * (_e455.xz - ((_e457.xz / vec2(_e460)) * _e464))) * 0.066f) + vec2<f32>(0.16f, -0.12f));
}
let _e470 = q_1;
e = (abs(_e470) - vec2<f32>(0.56f, 0.46f));
let _e474 = e[0u];
let _e476 = e[1u];
param_22 = -0.05f;
param_23 = 0.05f;
param_24 = max(_e474, _e476);
let _e478 = bgOff_f((&param_22), (&param_23), (&param_24));
let _e480 = q_1[0u];
param_25 = 0f;
param_26 = 0.035f;
param_27 = (abs((_e480 - 0.12f)) - 0.01f);
let _e484 = bgOff_f((&param_25), (&param_26), (&param_27));
return (_e478 * (1f - (0.55f * _e484)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
let _e420 = (*p_3);
let _e421 = floor(_e420);
let _e422 = (*p_3);
let _e423 = fract(_e422);
f = ((_e423 * _e423) * (vec2<f32>(3f, 3f) - (_e423 * 2f)));
param_28 = _e421;
let _e428 = hash21_f((&param_28));
param_29 = (_e421 + vec2<f32>(1f, 0f));
let _e430 = hash21_f((&param_29));
let _e432 = f[0u];
param_30 = (_e421 + vec2<f32>(0f, 1f));
let _e435 = hash21_f((&param_30));
param_31 = (_e421 + vec2<f32>(1f, 1f));
let _e437 = hash21_f((&param_31));
let _e438 = f[0u];
let _e441 = f[1u];
return mix(mix(_e428, _e430, _e432), mix(_e435, _e437, _e438), _e441);
}
fn bgIn_f(x_2: ptr<function, f32>) -> f32 {
let _e415 = bgPx;
let _e417 = bgPx;
let _e418 = (*x_2);
return (1f - smoothstep(-(_e415), _e417, _e418));
}
fn bgPt_f(h_1: ptr<function, f32>) -> vec3<f32> {
var phi_6352_: vec3<f32>;
let _e417 = (*h_1);
let _e425 = given.uKind[(1i + i32((fract((_e417 * 3f)) * 3.99f)))];
let _e426 = bgDye;
if (_e426 > 0f) {
let _e428 = (*h_1);
let _e432 = table_0[i32((_e428 * 7.99f))];
let _e436 = bgDye;
phi_6352_ = mix(_e432, (((_e425 * _e425) * 0.9f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e436));
} else {
let _e439 = (*h_1);
let _e443 = table_0[i32((_e439 * 7.99f))];
phi_6352_ = _e443;
}
let _e445 = phi_6352_;
return _e445;
}
fn bgLook_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, m: ptr<function, BgMet>, ground: ptr<function, f32>) -> BgSeen {
var s_1: BgSeen;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var D: vec4<f32>;
var F: vec4<f32>;
var q_2: vec3<f32>;
var param_39: vec2<f32>;
var sg: vec2<f32>;
var il: vec2<f32>;
var ds: vec3<f32>;
var n: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: f32;
var phi_6355_: vec2<f32>;
var phi_6356_: vec2<f32>;
var phi_6357_: vec3<f32>;
var phi_6358_: vec3<f32>;
var phi_6359_: vec3<f32>;
var phi_6365_: i32;
var phi_2797_: bool;
var phi_6369_: vec3<f32>;
var phi_2993_: bool;
var phi_3002_: bool;
var phi_3008_: bool;
var phi_6370_: vec3<f32>;
var phi_6372_: vec3<f32>;
var phi_6373_: vec3<f32>;
var phi_6374_: f32;
var phi_6375_: f32;
var phi_6376_: f32;
var phi_6377_: f32;
var phi_6378_: vec2<f32>;
var phi_6379_: f32;
var phi_6380_: f32;
var phi_6381_: f32;
var phi_6382_: vec3<f32>;
var phi_6383_: vec3<f32>;
var phi_6387_: vec3<f32>;
var phi_6384_: vec3<f32>;
var phi_6385_: vec3<f32>;
var phi_6386_: vec3<f32>;
var phi_6391_: vec3<f32>;
var phi_6390_: vec3<f32>;
var phi_6393_: f32;
var phi_6392_: f32;
var phi_6394_: f32;
var phi_6395_: f32;
var phi_6396_: f32;
var phi_3471_: bool;
var phi_6397_: f32;
var phi_6398_: f32;
var phi_6399_: f32;
var phi_6400_: f32;
var phi_6401_: f32;
var phi_6402_: f32;
var phi_6403_: f32;
var phi_6409_: f32;
var phi_3821_: bool;
var phi_3859_: bool;
var phi_6410_: f32;
var phi_3987_: bool;
var phi_6420_: f32;
let _e471 = (*ro);
let _e472 = (*rd);
let _e474 = (*m).t;
s_1.pos = (_e471 + (_e472 * _e474));
s_1.sun = 1f;
let _e479 = (*ground);
let _e480 = (_e479 < 0.5f);
let _e481 = (*ground);
let _e482 = (_e481 == 2f);
if _e482 {
let _e483 = s_1.pos;
phi_6356_ = (_e483.xy * vec2<f32>(6f, 0.4f));
} else {
if _e480 {
let _e486 = s_1.pos;
phi_6355_ = ((mat2x2<f32>(vec2<f32>(0.95f, 0.31f), vec2<f32>(-0.31f, 0.95f)) * _e486.xz) * vec2<f32>(0.5f, 0.55f));
} else {
let _e490 = s_1.pos;
phi_6355_ = (_e490.xz * vec2<f32>(0.5f, 1f));
}
let _e494 = phi_6355_;
phi_6356_ = _e494;
}
let _e496 = phi_6356_;
let _e497 = (*ground);
if (_e497 < 1.5f) {
phi_6357_ = vec3<f32>(0f, 1f, 0f);
} else {
let _e499 = (*ground);
phi_6357_ = select(vec3<f32>(0f, -1f, 0f), vec3<f32>(0f, 0f, -1f), vec3((_e499 < 2.5f)));
}
let _e504 = phi_6357_;
s_1.n = _e504;
if _e480 {
phi_6359_ = vec3<f32>(0.86f, 0.8f, 0.7f);
} else {
if _e482 {
phi_6358_ = vec3<f32>(0.63f, 0.68f, 0.6f);
} else {
let _e506 = (*ground);
phi_6358_ = select(vec3<f32>(0.66f, 0.5f, 0.33f), vec3<f32>(0.5f, 0.36f, 0.22f), vec3((_e506 > 2.5f)));
}
let _e511 = phi_6358_;
phi_6359_ = _e511;
}
let _e513 = phi_6359_;
param_32 = (_e496 * vec2<f32>(1.7f, 17f));
let _e515 = noise_f((&param_32));
param_33 = ((_e496 * 11f) + vec2<f32>(5f, 5f));
let _e519 = noise_f((&param_33));
s_1.alb = (_e513 * (1f + ((((0.112f * _e515) + (0.048f * _e519)) - 0.12f) * select(1f, 0.6f, _e482))));
s_1.glow = vec3<f32>(0f, 0f, 0f);
let _e531 = given.uOwn[3i];
let _e532 = max(_e531, 0f);
let _e534 = max(-(_e531), 0f);
if (_e534 > 0f) {
let _e536 = s_1.alb;
let _e539 = given.uKind[0i];
param_34 = (_e496 * 3f);
let _e544 = noise_f((&param_34));
param_35 = (_e496 * 23f);
let _e548 = noise_f((&param_35));
s_1.alb = mix(_e536, ((((_e539 * _e539) * 0.85f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.8f + (0.35f * _e544)) + (0.1f * _e548))), vec3((_e534 * select(0.35f, 1f, (_e482 || _e480)))));
}
let _e557 = (_e532 > 0f);
if (_e557 && !(_e482)) {
let _e560 = s_1.alb;
param_36 = (_e496 * 2f);
let _e562 = noise_f((&param_36));
let _e568 = s_1.n[1u];
s_1.alb = mix(_e560, (vec3<f32>(0.86f, 0.89f, 0.95f) * (0.93f + (0.1f * _e562))), vec3((_e532 * step(0.5f, _e568))));
}
let _e573 = bgDraw;
if (_e573 > 0f) {
let _e575 = s_1.alb;
param_37 = (_e496 * 29f);
let _e577 = noise_f((&param_37));
let _e581 = bgDraw;
s_1.alb = mix(_e575, (vec3<f32>(0.92f, 0.89f, 0.82f) * (0.96f + (0.06f * _e577))), vec3(_e581));
}
phi_6365_ = 0i;
loop {
let _e585 = phi_6365_;
let _e586 = (_e585 < 1i);
phi_2797_ = _e586;
if _e586 {
let _e588 = (*m).k;
phi_2797_ = (_e588 > -0.5f);
}
let _e591 = phi_2797_;
if _e591 {
let _e593 = (*m).c;
param_38 = _e593;
bgFe_f((&param_38));
let _e595 = (*m).k;
let _e596 = (_e595 > 0.5f);
let _e597 = bgD1_;
let _e598 = bgD0_;
let _e599 = vec4(_e596);
D = select(_e598, _e597, _e599);
let _e601 = bgF1_;
let _e602 = select(vec4<f32>(0f, 0f, 0f, 0f), _e601, _e599);
F = _e602;
let _e603 = s_1.pos;
q_2 = _e603;
let _e604 = s_1.pos;
let _e606 = bgMid;
param_39 = (_e604.xz - _e606);
let _e608 = bgTu_f((&param_39));
q_2[0u] = _e608.x;
q_2[2u] = _e608.y;
if _e596 {
let _e614 = bgD0_[2u];
let _e615 = bgFt;
let _e618 = q_2[1u];
q_2[1u] = (_e618 - (_e614 - _e615));
}
let _e620 = q_2[0u];
let _e623 = q_2[2u];
sg = vec2<f32>(select(1f, -1f, (_e620 < 0f)), select(1f, -1f, (_e623 < 0f)));
let _e627 = _e602.xy;
il = inverseSqrt((vec2<f32>(1f, 1f) + (_e627 * _e627)));
let _e631 = q_2[0u];
let _e634 = D[0u];
let _e637 = F[0u];
let _e639 = q_2[1u];
let _e643 = il[0u];
let _e645 = q_2[1u];
let _e647 = D[2u];
let _e649 = q_2[2u];
let _e652 = D[1u];
let _e655 = F[1u];
let _e656 = q_2[1u];
let _e660 = il[1u];
ds = vec3<f32>((((abs(_e631) - _e634) + (_e637 * _e639)) * _e643), (_e645 - _e647), (((abs(_e649) - _e652) + (_e655 * _e656)) * _e660));
let _e664 = sg[0u];
let _e665 = F[0u];
let _e667 = il[0u];
let _e669 = F[1u];
let _e671 = sg[1u];
let _e673 = il[1u];
let _e674 = (vec3<f32>(0f, _e669, _e671) * _e673);
let _e676 = D[3u];
let _e677 = (_e676 < 9f);
phi_6369_ = (vec3<f32>(_e664, _e665, 0f) * _e667);
if _e677 {
let _e678 = q_2[0u];
let _e680 = F[2u];
let _e681 = q_2[1u];
let _e684 = F[3u];
let _e686 = q_2[2u];
let _e687 = vec3<f32>(_e678, ((_e680 * _e681) + _e684), _e686);
let _e689 = max(length(_e687), 0.001f);
let _e692 = q_2;
let _e693 = _e692.xz;
let _e695 = F[2u];
let _e696 = q_2[1u];
let _e698 = F[3u];
let _e701 = q_2[1u];
let _e704 = D[3u];
let _e705 = D[3u];
ds[0u] = (((dot(_e693, _e693) + (((_e695 * _e696) + (2f * _e698)) * _e701)) - (_e704 * _e705)) / (2f * _e689));
ds[2u] = -9f;
phi_6369_ = (_e687 / vec3(_e689));
}
let _e713 = phi_6369_;
let _e715 = ds[1u];
let _e717 = ds[0u];
let _e719 = ds[2u];
let _e721 = (_e715 > max(_e717, _e719));
let _e722 = !(_e721);
phi_2993_ = _e722;
if _e722 {
let _e723 = ds[2u];
let _e724 = ds[0u];
phi_2993_ = (_e723 > _e724);
}
let _e727 = phi_2993_;
phi_3002_ = _e722;
if _e722 {
let _e728 = F[0u];
phi_3002_ = (_e728 == 0f);
}
let _e731 = phi_3002_;
phi_3008_ = _e731;
if _e731 {
let _e733 = F[2u];
phi_3008_ = (_e733 == 0f);
}
let _e736 = phi_3008_;
if _e721 {
phi_6370_ = vec3<f32>(0f, 1f, 0f);
} else {
phi_6370_ = select(_e713, _e674, vec3(_e727));
}
let _e740 = phi_6370_;
n = _e740;
if _e721 {
let _e741 = ds[0u];
let _e742 = ds[2u];
phi_6373_ = select(_e674, _e713, vec3((_e741 > _e742)));
} else {
if _e727 {
let _e746 = ds[0u];
let _e747 = ds[1u];
phi_6372_ = select(vec3<f32>(0f, 1f, 0f), _e713, vec3((_e746 > _e747)));
} else {
let _e751 = ds[1u];
let _e752 = ds[2u];
phi_6372_ = select(_e674, vec3<f32>(0f, 1f, 0f), vec3((_e751 > _e752)));
}
let _e757 = phi_6372_;
phi_6373_ = _e757;
}
let _e759 = phi_6373_;
if _e721 {
let _e760 = ds[1u];
let _e761 = ds[0u];
let _e762 = ds[2u];
phi_6375_ = (_e760 - max(_e761, _e762));
} else {
if _e727 {
let _e765 = ds[2u];
let _e766 = ds[0u];
let _e767 = ds[1u];
phi_6374_ = (_e765 - max(_e766, _e767));
} else {
let _e770 = ds[0u];
let _e771 = ds[1u];
let _e772 = ds[2u];
phi_6374_ = (_e770 - max(_e771, _e772));
}
let _e776 = phi_6374_;
phi_6375_ = _e776;
}
let _e778 = phi_6375_;
let _e779 = n;
let _e780 = bgPx;
param_40 = 0f;
param_41 = (0.03f + _e780);
param_42 = _e778;
let _e782 = bgOff_f((&param_40), (&param_41), (&param_42));
n = normalize(mix(_e779, _e759, vec3((0.5f * _e782))));
if (_e721 && !(_e677)) {
let _e789 = q_2;
let _e791 = bgH;
phi_6378_ = (_e789.xz + (_e791.xy * 19f));
} else {
let _e795 = q_2[1u];
if _e727 {
let _e796 = q_2[0u];
phi_6377_ = _e796;
} else {
if _e677 {
let _e797 = q_2[0u];
let _e798 = q_2[2u];
phi_6376_ = (_e797 - _e798);
} else {
let _e800 = q_2[2u];
phi_6376_ = _e800;
}
let _e802 = phi_6376_;
phi_6377_ = _e802;
}
let _e804 = phi_6377_;
let _e806 = bgH;
phi_6378_ = (vec2<f32>(_e795, _e804) + (_e806.zw * 23f));
}
let _e811 = phi_6378_;
param_43 = (_e811 * vec2<f32>(1.7f, 17f));
let _e813 = noise_f((&param_43));
param_44 = ((_e811 * 11f) + vec2<f32>(5f, 5f));
let _e816 = noise_f((&param_44));
let _e818 = mix(vec3<f32>(0.46f, 0.29f, 0.14f), vec3<f32>(0.74f, 0.54f, 0.31f), vec3(_e813));
let _e819 = bgKi;
let _e823 = given.uKind[i32(_e819)];
let _e824 = bgAr;
let _e826 = (_e596 && !(_e824));
let _e827 = (*m).c;
let _e828 = bgHt;
let _e831 = bgSf;
let _e833 = (all((_e827 == _e828)) && (_e831 < 0.5f));
if _e833 {
phi_6381_ = select(0f, 0.3f, _e596);
} else {
if !(_e826) {
let _e837 = bgH[0u];
phi_6380_ = _e837;
} else {
let _e839 = bgH[3u];
if (_e839 < 0.55f) {
let _e842 = bgH[2u];
phi_6379_ = (0.15f + (0.2f * _e842));
} else {
let _e846 = bgH[0u];
phi_6379_ = (0.5f + (0.49f * _e846));
}
let _e850 = phi_6379_;
phi_6380_ = _e850;
}
let _e852 = phi_6380_;
phi_6381_ = _e852;
}
let _e854 = phi_6381_;
param_45 = _e854;
let _e855 = bgPt_f((&param_45));
if (_e826 || _e833) {
phi_6382_ = _e855;
} else {
phi_6382_ = mix(_e855, (((_e823 * _e823) * 0.8f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(0.35f, 0.35f, 0.35f));
}
let _e862 = phi_6382_;
let _e863 = bgPeg;
phi_6387_ = _e862;
if _e863 {
if _e596 {
param_46 = _e823;
param_47 = 0.8f;
let _e864 = bgMute_f((&param_46), (&param_47));
phi_6383_ = (_e864 * 0.85f);
} else {
phi_6383_ = vec3<f32>(0.84f, 0.74f, 0.56f);
}
let _e867 = phi_6383_;
phi_6387_ = _e867;
}
let _e869 = phi_6387_;
let _e870 = bgTr;
phi_6386_ = _e869;
if _e870 {
if !(_e596) {
phi_6385_ = (_e818 * 0.5f);
} else {
let _e874 = F[2u];
if (_e874 < 0f) {
phi_6384_ = vec3<f32>(0.1f, 0.19f, 0.1f);
} else {
let _e878 = given.uKind[3i];
param_48 = _e878;
param_49 = 0.9f;
let _e879 = bgMute_f((&param_48), (&param_49));
let _e881 = given.uKeys;
phi_6384_ = mix(vec3<f32>(0.26f, 0.33f, 0.1f), _e879, vec3((0.2f + (0.6f * _e881))));
}
let _e887 = phi_6384_;
phi_6385_ = _e887;
}
let _e889 = phi_6385_;
phi_6386_ = _e889;
}
let _e891 = phi_6386_;
let _e892 = bgTr;
let _e894 = bgDye;
phi_6391_ = _e891;
if ((_e892 && _e596) && (_e894 > 0f)) {
let _e898 = bgH[3u];
param_50 = _e898;
let _e899 = bgPt_f((&param_50));
let _e901 = bgDye;
let _e904 = given.uOwn[1i];
phi_6391_ = mix(_e891, (_e899 * 0.8f), vec3((_e901 * max(abs(_e904), 0.5f))));
}
let _e911 = phi_6391_;
let _e912 = bgLm;
phi_6390_ = _e911;
if _e912 {
phi_6390_ = select(vec3<f32>(0.04f, 0.04f, 0.04f), vec3<f32>(0.85f, 0.78f, 0.6f), vec3(_e596));
}
let _e916 = phi_6390_;
param_51 = 0f;
param_52 = 0.05f;
param_53 = (_e778 + ((_e816 - 0.4f) * 0.07f));
let _e920 = bgOff_f((&param_51), (&param_52), (&param_53));
let _e926 = bgH[2u];
let _e929 = bgH[3u];
let _e933 = bgHo;
phi_6393_ = max((_e920 * 0.85f), (smoothstep(0.82f, 0.92f, _e816) * 0.6f));
if ((fract(((_e926 * 9f) + _e929)) < 0.26f) && _e933) {
phi_6393_ = 1f;
}
let _e936 = phi_6393_;
let _e937 = bgTr;
let _e938 = bgLm;
phi_6392_ = _e936;
if (_e937 || _e938) {
phi_6392_ = 0f;
}
let _e941 = phi_6392_;
let _e942 = bgM;
let _e946 = bgM[3u];
let _e957 = given.uOwn[1i];
s_1.alb = mix(((_e916 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + _e942.xyz), vec3(clamp((_e946 * 0.8f), 0f, 1f)))) * (0.88f + (0.22f * _e813))), _e818, vec3((_e941 * (1f - (0.9f * max(-(_e957), 0f))))));
if _e727 {
let _e965 = D[0u];
phi_6394_ = _e965;
} else {
let _e966 = D[1u];
phi_6394_ = _e966;
}
let _e968 = phi_6394_;
if _e727 {
let _e969 = q_2[0u];
phi_6395_ = _e969;
} else {
let _e970 = q_2[2u];
phi_6395_ = _e970;
}
let _e972 = phi_6395_;
let _e973 = D[2u];
let _e974 = q_2[1u];
let _e976 = ((_e973 - _e974) - 0.05f);
let _e978 = floor((_e976 * 2.9411764f));
if _e677 {
let _e984 = q_2[0u];
let _e986 = q_2[2u];
phi_6396_ = (min(abs(_e984), abs(_e986)) - 0.06f);
} else {
phi_6396_ = (abs((abs(_e972) - (0.5f * _e968))) - 0.078f);
}
let _e996 = phi_6396_;
let _e997 = !(_e596);
let _e998 = (_e997 && _e736);
phi_3471_ = _e998;
if _e998 {
let _e999 = bgHo;
let _e1000 = bgPeg;
phi_3471_ = (_e999 || _e1000);
}
let _e1003 = phi_3471_;
let _e1004 = bgAr;
if (((_e1003 && !(_e1004)) && (_e978 > -0.5f)) && (_e978 < 1.5f)) {
let _e1011 = D[2u];
phi_6397_ = smoothstep(0.02f, 0.08f, ((_e1011 - ((_e978 + 0.78f) * 0.34f)) - 0.05f));
} else {
phi_6397_ = 0f;
}
let _e1018 = phi_6397_;
phi_6398_ = _e1018;
if (_e957 < 0f) {
phi_6398_ = (_e1018 * (1f + _e957));
}
let _e1023 = phi_6398_;
let _e1024 = max(_e996, (abs((_e976 - ((_e978 + 0.5f) * 0.34f))) - 0.1f));
param_54 = _e1024;
let _e1025 = bgIn_f((&param_54));
let _e1026 = (_e1025 * _e1023);
param_55 = (_e1024 - 0.024f);
let _e1028 = bgIn_f((&param_55));
let _e1030 = bgKi;
if (_e1030 < 0.5f) {
let _e1033 = given.uDrone;
phi_6401_ = _e1033;
} else {
let _e1034 = bgKi;
if (_e1034 < 1.5f) {
let _e1037 = given.uPad;
phi_6400_ = _e1037;
} else {
let _e1038 = bgKi;
if (_e1038 < 2.5f) {
let _e1041 = given.uTexture;
phi_6399_ = _e1041;
} else {
let _e1043 = given.uPhrase;
phi_6399_ = _e1043;
}
let _e1045 = phi_6399_;
phi_6400_ = _e1045;
}
let _e1047 = phi_6400_;
phi_6401_ = _e1047;
}
let _e1049 = phi_6401_;
let _e1051 = bgH[1u];
let _e1060 = fract(((((_e1051 * 5f) + (_e978 * 0.37f)) + select(0f, 0.43f, (_e972 > 0f))) + select(0f, 0.21f, _e727)));
let _e1061 = (_e1060 * 0.6f);
let _e1066 = (_e1049 * smoothstep((_e1061 - 0.1f), (_e1061 + 0.2f), (_e1049 + 0.1f)));
let _e1067 = bgNight;
phi_6402_ = _e1066;
if (_e1067 > 0f) {
let _e1069 = bgNight;
phi_6402_ = max(_e1066, ((_e1069 * 1.4f) * smoothstep(0.3f, 0.45f, _e1060)));
}
let _e1075 = phi_6402_;
let _e1076 = bgDye;
phi_6403_ = _e1075;
if (_e1076 > 0f) {
let _e1078 = bgDye;
let _e1080 = given.uHits;
let _e1082 = bgH[1u];
phi_6403_ = max(_e1075, ((_e1078 * _e1080) * step(fract((_e1082 * 13f)), 0.3f)));
}
let _e1089 = phi_6403_;
let _e1090 = (*m).c;
param_56 = _e1090;
let _e1091 = bgOr_f((&param_56));
param_57 = _e1091;
let _e1092 = bgLit_f((&param_57));
let _e1095 = given.uMic;
let _e1098 = max(max(_e1089, _e1092), (_e1095 * step(0.5f, _e1060)));
let _e1099 = s_1.alb;
let _e1100 = ((_e1028 * _e1023) - _e1026);
s_1.alb = mix(mix(_e1099, vec3<f32>(0.75f, 0.7f, 0.6f), vec3(_e1100)), vec3<f32>(0.04f, 0.05f, 0.075f), vec3(_e1026));
param_58 = _e823;
param_59 = 1.25f;
let _e1105 = bgMute_f((&param_58), (&param_59));
let _e1108 = max(_e1024, 0f);
param_60 = 0.52f;
param_61 = 0.71f;
param_62 = _e976;
let _e1113 = bgOff_f((&param_60), (&param_61), (&param_62));
let _e1119 = given.uEnergy;
s_1.glow = (((mix(_e1105, vec3<f32>(1f, 0.62f, 0.25f), vec3<f32>(0.35f, 0.35f, 0.35f)) * (_e1026 + (((0.2f * _e1023) * exp2((_e1108 * -18f))) * _e1113))) * _e1098) * (0.8f + (1.4f * _e1119)));
let _e1123 = bgAr;
if ((_e1123 && _e997) && _e727) {
let _e1126 = D[0u];
let _e1127 = (_e1126 * 0.55f);
let _e1128 = D[2u];
let _e1131 = max(((_e1128 - 0.14f) - _e1127), 0f);
let _e1132 = q_2[1u];
if (_e1132 < _e1131) {
let _e1134 = q_2[0u];
phi_6409_ = (abs(_e1134) - _e1127);
} else {
let _e1137 = q_2[0u];
let _e1138 = q_2[1u];
phi_6409_ = (length(vec2<f32>(_e1137, (_e1138 - _e1131))) - _e1127);
}
let _e1144 = phi_6409_;
param_63 = _e1144;
let _e1145 = bgIn_f((&param_63));
let _e1146 = q_2[1u];
let _e1153 = s_1.alb;
s_1.alb = (_e1153 * mix(1f, (0.16f + (0.3f * clamp((0.4f - (_e1146 * 1.2f)), 0f, 1f))), _e1145));
s_1.sun = (1f - _e1145);
}
let _e1156 = bgLm;
if (_e1156 && _e596) {
let _e1158 = (*m).c;
param_64 = _e1158;
let _e1159 = bgOr_f((&param_64));
param_65 = _e1159;
let _e1160 = bgLit_f((&param_65));
let _e1161 = bgNight;
s_1.glow = ((vec3<f32>(1f, 0.62f, 0.25f) * max(_e1160, (_e1161 * 0.6f))) * 2.6f);
}
let _e1167 = bgCs[0u];
let _e1169 = n[0u];
let _e1172 = bgCs[1u];
let _e1174 = n[2u];
let _e1176 = ((_e1167 * _e1169) - (_e1172 * _e1174));
let _e1177 = bgCs[1u];
let _e1178 = n[0u];
let _e1180 = bgCs[0u];
let _e1181 = n[2u];
let _e1183 = ((_e1177 * _e1178) + (_e1180 * _e1181));
n[0u] = _e1176;
n[2u] = _e1183;
let _e1185 = n;
s_1.n = _e1185;
if _e557 {
let _e1186 = s_1.alb;
let _e1188 = n[1u];
let _e1194 = bgLm;
s_1.alb = mix(_e1186, vec3<f32>(0.88f, 0.91f, 0.96f), vec3(((_e532 * smoothstep(0.2f, 0.5f, (_e1188 + (0.3f * (_e816 - 0.5f))))) * select(1f, 0f, _e1194))));
}
let _e1199 = bgTr;
let _e1200 = (_e1199 && _e596);
phi_3821_ = _e1200;
if _e1200 {
phi_3821_ = (_e957 > 0f);
}
let _e1203 = phi_3821_;
if _e1203 {
let _e1204 = s_1.alb;
let _e1206 = bgM[3u];
let _e1212 = given.uKind[4i];
param_66 = _e1212;
param_67 = 1.1f;
let _e1213 = bgMute_f((&param_66), (&param_67));
let _e1215 = given.uHits;
let _e1217 = bgH[1u];
s_1.glow = (((_e1204 * ((0.25f * _e1049) + (0.4f * _e1206))) + (((_e1213 * _e1215) * step(_e1217, 0.35f)) * 0.7f)) * _e957);
}
let _e1225 = given.uOwn[7i];
let _e1226 = (_e1225 > 0f);
phi_3859_ = _e1226;
if _e1226 {
let _e1227 = bgHo;
let _e1228 = bgPeg;
phi_3859_ = (_e1227 || _e1228);
}
let _e1231 = phi_3859_;
if _e1231 {
let _e1232 = q_2[1u];
param_68 = _e823;
param_69 = 1.2f;
let _e1241 = bgMute_f((&param_68), (&param_69));
let _e1243 = s_1.glow;
let _e1247 = bgM[3u];
let _e1250 = (*m).c;
param_70 = _e1250;
let _e1251 = bgOr_f((&param_70));
param_71 = _e1251;
let _e1252 = bgLit_f((&param_71));
if _e596 {
phi_6410_ = 0.45f;
} else {
let _e1256 = q_2[1u];
phi_6410_ = (0.6f + (0.6f * exp2((-3f * abs((_e1256 - 0.35f))))));
}
let _e1264 = phi_6410_;
s_1.glow = mix(_e1243, (((mix(_e1241, vec3<f32>(1f, 0.72f, 0.42f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.72f + (0.28f * smoothstep(0f, 0.25f, (abs((fract((_e1232 * 9f)) - 0.5f)) * 2f))))) * (((0.22f + (1.5f * _e1049)) + (0.5f * _e1247)) + (0.8f * _e1252))) * _e1264), vec3(_e1225));
let _e1270 = s_1.alb;
s_1.alb = (_e1270 * (1f - (0.5f * _e1225)));
}
let _e1272 = bgDraw;
if (_e1272 > 0f) {
let _e1274 = bgPx;
let _e1276 = ((_e1274 * 0.5f) + 0.004f);
let _e1277 = bgPx;
param_72 = _e1276;
param_73 = (_e1276 + _e1277);
param_74 = _e778;
let _e1279 = bgOff_f((&param_72), (&param_73), (&param_74));
let _e1289 = mix(vec3<f32>(0.92f, 0.89f, 0.82f), (((_e823 * _e823) * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((_e1026 * clamp((0.15f + (_e1098 * 1.5f)), 0f, 1f))));
let _e1290 = bgM;
let _e1292 = bgM[3u];
let _e1297 = bgHo;
phi_3987_ = _e1297;
if _e1297 {
let _e1298 = bgAr;
phi_3987_ = (_e596 || _e1298);
}
let _e1301 = phi_3987_;
if _e1301 {
let _e1302 = bgM[3u];
phi_6420_ = clamp((_e1302 * 1.5f), 0f, 1f);
} else {
phi_6420_ = 0f;
}
let _e1306 = phi_6420_;
let _e1309 = s_1.alb;
let _e1313 = bgDraw;
s_1.alb = mix(_e1309, mix(mix(_e1289, mix(_e1289, (_e1290.xyz / vec3(max(_e1292, 0.02f))), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(_e1306)), vec3<f32>(0.05f, 0.06f, 0.09f), vec3((0.9f * max(_e1279, _e1100)))), vec3(_e1313));
let _e1316 = bgDraw;
let _e1318 = s_1.glow;
s_1.glow = (_e1318 * (1f - _e1316));
let _e1320 = s_1.sun;
let _e1321 = bgDraw;
s_1.sun = mix(_e1320, 1f, _e1321);
}
let _e1325 = s_1.pos[1u];
let _e1328 = s_1.alb;
s_1.alb = (_e1328 * mix(0.7f, 1f, smoothstep(0f, 0.3f, _e1325)));
if _e833 {
let _e1332 = given.uKind[4i];
param_75 = _e1332;
param_76 = 1.1f;
let _e1333 = bgMute_f((&param_75), (&param_76));
let _e1336 = given.uHits;
let _e1341 = s_1.glow;
s_1.glow = (_e1341 + ((mix(_e1333, vec3<f32>(1f, 0.8f, 0.5f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1336) * select(0.15f, 1.5f, (_e596 || _e721))));
}
continue;
} else {
break;
}
continuing {
phi_6365_ = (_e585 + 1i);
}
}
let _e1344 = s_1;
return _e1344;
}
fn bgKeep_f(m1_: ptr<function, BgMet>, m2_: ptr<function, BgMet>, got: ptr<function, i32>, h_2: ptr<function, vec2<f32>>, c_10: ptr<function, vec2<f32>>, k_1: ptr<function, f32>) {
let _e421 = (*h_2)[0u];
let _e422 = (_e421 < 9000f);
let _e423 = (*h_2)[0u];
let _e425 = (*h_2)[1u];
let _e426 = (*k_1);
let _e428 = bgH[0u];
let _e429 = (*c_10);
let _e430 = BgMet(_e423, _e425, _e426, _e428, _e429);
let _e431 = (*got);
if (_e422 && (_e431 == 0i)) {
(*m1_) = _e430;
}
let _e434 = (*got);
if (_e422 && (_e434 == 1i)) {
(*m2_) = _e430;
}
if _e422 {
let _e437 = (*got);
(*got) = (_e437 + 1i);
}
return;
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ca: vec2<f32>;
var ce: vec2<f32>;
var rd_1: vec3<f32>;
var ro_1: vec3<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var c_11: vec2<f32>;
var st_1: vec2<f32>;
var id_1: vec2<f32>;
var tm_1: vec2<f32>;
var m1_1: BgMet;
var m2_1: BgMet;
var param_79: vec2<f32>;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: bool;
var param_84: f32;
var a_1: vec3<f32>;
var b_1: vec3<f32>;
var ha: vec2<f32>;
var hb: vec2<f32>;
var param_85: BgMet;
var param_86: BgMet;
var param_87: i32;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: BgMet;
var param_92: BgMet;
var param_93: i32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var s_2: BgSeen;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: BgMet;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var pos: vec3<f32>;
var param_105: vec3<f32>;
var sh_1: vec2<f32>;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: bool;
var param_109: BgSeen;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var phi_6484_: f32;
var phi_6474_: f32;
var phi_6478_: f32;
var phi_6477_: f32;
var phi_4667_: bool;
var phi_4684_: bool;
var phi_6613_: f32;
var phi_6497_: f32;
var phi_6612_: f32;
var phi_6496_: f32;
var phi_4709_: bool;
var phi_6565_: f32;
var phi_6489_: f32;
var phi_4726_: bool;
var phi_4737_: bool;
var phi_6562_: f32;
var phi_6519_: f32;
var phi_6561_: f32;
var phi_6518_: f32;
var phi_6604_: f32;
var phi_6586_: f32;
var phi_6557_: f32;
var phi_6517_: f32;
var phi_6515_: f32;
var phi_6538_: i32;
var phi_6521_: i32;
var phi_6522_: i32;
var phi_4862_: bool;
var phi_4869_: bool;
var phi_6526_: vec2<f32>;
var phi_4887_: bool;
var phi_4894_: bool;
var phi_6530_: vec2<f32>;
var phi_4967_: bool;
var phi_4968_: bool;
var phi_6599_: i32;
var phi_5069_: bool;
var phi_6634_: f32;
var phi_6635_: f32;
var phi_5184_: bool;
var phi_6649_: f32;
var phi_5250_: bool;
var phi_6656_: vec3<f32>;
var phi_6657_: vec3<f32>;
var phi_5314_: bool;
var phi_6658_: vec3<f32>;
var phi_6665_: vec3<f32>;
var phi_6666_: vec3<f32>;
var local_5: i32;
let _e470 = given.uOwn[4i];
bgNight = max(_e470, 0f);
let _e474 = given.uOwn[7i];
bgDraw = max(-(_e474), 0f);
let _e479 = given.uOwn[6i];
bgStrict = max(-(_e479), 0f);
let _e484 = given.uOwn[0i];
let _e488 = given.uOwn[1i];
let _e493 = given.uOwn[2i];
let _e498 = given.uOwn[3i];
let _e505 = given.uOwn[5i];
bgDye = min((((((((abs(_e484) + abs(_e488)) + abs(_e493)) + abs(_e498)) + abs(_e470)) + abs(_e505)) + abs(_e479)) + abs(_e474)), 1f);
let _e514 = given.uVar;
bgB = (_e514 > 0.5f);
bgSf = 0f;
let _e516 = bgB;
bgHt = select(vec2<f32>(0f, -1f), vec2<f32>(-3f, 1f), vec2(_e516));
let _e520 = given.uLoop;
let _e522 = sin((6.2831855f * _e520));
let _e524 = given.uTone;
let _e528 = given.uLevel;
bgSun = (mix(vec3<f32>(1f, 0.78f, 0.53f), vec3<f32>(1f, 0.9f, 0.78f), vec3(_e524)) * (2.1f + (0.5f * _e528)));
bgSky = vec3<f32>(0.432f, 0.45f, 0.54f);
let _e533 = max(-(_e470), 0f);
let _e534 = bgNight;
if (_e534 > 0f) {
let _e536 = bgNight;
let _e539 = bgSun;
bgSun = (_e539 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.11f, 0.15f, 0.24f), vec3(_e536)));
let _e541 = bgNight;
let _e544 = bgSky;
bgSky = (_e544 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.16f, 0.2f, 0.32f), vec3(_e541)));
}
if (_e533 > 0f) {
let _e547 = vec3(_e533);
let _e549 = bgSun;
bgSun = (_e549 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.25f, 0.95f, 0.66f), _e547));
let _e552 = bgSky;
bgSky = (_e552 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.7f, 0.68f, 0.8f), _e547));
}
let _e554 = bgB;
if !(_e554) {
let _e557 = given.uSpace;
let _e558 = mix(8.2f, 9.4f, _e557);
let _e560 = given.uTime;
let _e563 = (0.05f * sin((_e560 * 0.021f)));
let _e564 = (0.66f + _e563);
let _e567 = given.uRes[1u];
bgPx = (_e558 / _e567);
ca = vec2<f32>(cos(_e564), sin(_e564));
ce = vec2<f32>(0.7384685f, 0.6742879f);
if (_e505 != 0f) {
let _e576 = (0.74f + (select(0.4f, 0.7f, (_e505 > 0f)) * _e505));
ce = vec2<f32>(cos(_e576), sin(_e576));
}
let _e581 = ca[1u];
let _e583 = ce[0u];
let _e586 = ce[1u];
let _e589 = ca[0u];
let _e590 = ce[0u];
let _e592 = vec3<f32>((_e581 * _e583), -(_e586), (_e589 * _e590));
rd_1 = _e592;
let _e593 = ca[0u];
let _e594 = ca[1u];
let _e596 = vec3<f32>(_e593, 0f, -(_e594));
let _e600 = ((_e563 + -0.48999995f) + (0.22f * _e522));
bgL = normalize(vec3<f32>((sin(_e600) * 0.84f), (0.55f - (0.33f * _e533)), (cos(_e600) * 0.84f)));
let _e610 = (*p_4)[0u];
let _e614 = (*p_4)[1u];
let _e621 = ((vec3<f32>(0.2f, 0f, 0.3f) + (((_e596 * (_e610 - 0.03f)) + (cross(_e592, _e596) * (_e614 + 0.03f))) * _e558)) - (_e592 * 20f));
ro_1 = _e621;
let _e624 = rd_1[1u];
let _e626 = (_e592.xz / vec2(_e624));
let _e629 = ro_1[1u];
let _e631 = (_e621.xz - (_e626 * _e629));
param_77 = (_e631 + (_e626 * 1.96f));
param_78 = (_e631 + _e626);
let _e635 = bgHigh_f((&param_77), (&param_78));
let _e636 = ro_1[1u];
let _e638 = rd_1[1u];
let _e640 = ro_1[1u];
let _e642 = rd_1[1u];
phi_6604_ = 0f;
phi_6586_ = 0f;
phi_6557_ = 0f;
phi_6517_ = (-(_e640) / _e642);
phi_6515_ = ((_e635 - _e636) / _e638);
} else {
let _e645 = given.uSpace;
let _e646 = mix(7.4f, 8.4f, _e645);
let _e649 = given.uRes[1u];
bgPx = (_e646 / _e649);
bgL = normalize(vec3<f32>((-0.8f + (0.1f * _e522)), (0.4f - (0.26f * _e533)), (-0.74f + (0.4f * _e533))));
let _e660 = given.uTime;
ro_1 = vec3<f32>((0.3f + (0.35f * sin((_e660 * 0.019f)))), -0.1f, -11f);
let _e667 = (*p_4)[0u];
let _e671 = (*p_4)[1u];
rd_1 = normalize(vec3<f32>(((_e667 * _e646) - 0.3f), (_e671 * _e646), 11f));
if (_e505 != 0f) {
let _e677 = (6.2f * max(_e505, 0f));
let _e681 = (4.2f * max(-(_e505), 0f));
ro_1[2u] = (_e677 - 11f);
let _e685 = ro_1[1u];
ro_1[1u] = (_e685 + _e681);
let _e687 = (*p_4)[0u];
let _e690 = (*p_4)[1u];
rd_1 = normalize(vec3<f32>(((_e687 * _e646) - 0.3f), ((_e690 * _e646) - _e681), (11f - _e677)));
}
let _e696 = rd_1[2u];
let _e698 = rd_1[2u];
phi_6484_ = (13f / _e698);
phi_6474_ = (11f / _e696);
if (_e505 > 0f) {
let _e702 = ro_1[2u];
let _e704 = rd_1[2u];
let _e706 = ro_1[2u];
let _e708 = rd_1[2u];
phi_6484_ = ((2f - _e706) / _e708);
phi_6474_ = (-(_e702) / _e704);
}
let _e711 = phi_6484_;
let _e713 = phi_6474_;
let _e715 = ro_1[1u];
let _e717 = rd_1[1u];
let _e719 = (_e715 + (_e717 * _e713));
if (_e719 > 0.65f) {
phi_6477_ = 0.65f;
} else {
if (_e719 > -3f) {
bgSf = 1f;
phi_6478_ = -3f;
} else {
bgSf = -1f;
phi_6478_ = -6.65f;
}
let _e723 = phi_6478_;
phi_6477_ = _e723;
}
let _e725 = phi_6477_;
let _e726 = (_e719 < 0.65f);
phi_4667_ = _e726;
if _e726 {
phi_4667_ = (_e719 > 0.42999998f);
}
let _e729 = phi_4667_;
if _e729 {
phi_6612_ = (0.65f - _e719);
phi_6496_ = 1f;
} else {
let _e731 = (_e719 < -3f);
phi_4684_ = _e731;
if _e731 {
phi_4684_ = (_e719 > -3.22f);
}
let _e734 = phi_4684_;
phi_6613_ = 0f;
phi_6497_ = 0f;
if _e734 {
bgSf = 1f;
phi_6613_ = (-3f - _e719);
phi_6497_ = 1f;
}
let _e737 = phi_6613_;
let _e739 = phi_6497_;
phi_6612_ = _e737;
phi_6496_ = _e739;
}
let _e741 = phi_6612_;
let _e743 = phi_6496_;
let _e744 = ro_1[1u];
ro_1[1u] = (_e744 - _e725);
let _e746 = rd_1[1u];
let _e747 = (_e746 < -0.0001f);
phi_4709_ = _e747;
if _e747 {
let _e748 = ro_1[1u];
let _e750 = rd_1[1u];
phi_4709_ = ((-(_e748) / _e750) < _e711);
}
let _e754 = phi_4709_;
phi_6565_ = 2f;
phi_6489_ = _e711;
if _e754 {
let _e755 = ro_1[1u];
let _e757 = rd_1[1u];
phi_6565_ = 1f;
phi_6489_ = (-(_e755) / _e757);
}
let _e760 = phi_6565_;
let _e762 = phi_6489_;
let _e763 = rd_1[1u];
let _e764 = (_e763 > 0.0001f);
phi_4726_ = _e764;
if _e764 {
let _e765 = bgSf;
phi_4726_ = (abs(_e765) > 0.5f);
}
let _e769 = phi_4726_;
phi_4737_ = _e769;
if _e769 {
let _e770 = ro_1[1u];
let _e772 = rd_1[1u];
phi_4737_ = (((3.43f - _e770) / _e772) < _e762);
}
let _e776 = phi_4737_;
phi_6562_ = _e760;
phi_6519_ = _e762;
if _e776 {
let _e777 = ro_1[1u];
let _e779 = rd_1[1u];
phi_6562_ = 3f;
phi_6519_ = ((3.43f - _e777) / _e779);
}
let _e782 = phi_6562_;
let _e784 = phi_6519_;
phi_6561_ = _e782;
phi_6518_ = _e784;
if (_e743 > 0.5f) {
phi_6561_ = 2f;
phi_6518_ = _e713;
}
let _e787 = phi_6561_;
let _e789 = phi_6518_;
phi_6604_ = _e741;
phi_6586_ = _e743;
phi_6557_ = _e787;
phi_6517_ = _e789;
phi_6515_ = _e713;
}
let _e791 = phi_6604_;
let _e793 = phi_6586_;
let _e795 = phi_6557_;
let _e797 = phi_6517_;
let _e799 = phi_6515_;
let _e800 = ro_1;
let _e801 = _e800.xz;
let _e802 = rd_1;
let _e803 = _e802.xz;
let _e806 = floor((_e801 + (_e803 * _e799)));
c_11 = _e806;
let _e808 = rd_1[0u];
let _e812 = rd_1[2u];
let _e815 = vec2<f32>(select(1f, -1f, (_e808 < 0f)), select(1f, -1f, (_e812 < 0f)));
st_1 = _e815;
let _e818 = (vec2<f32>(1f, 1f) / max(abs(_e803), vec2<f32>(0.00001f, 0.00001f)));
id_1 = _e818;
tm_1 = (((_e815 * ((_e806 + vec2<f32>(0.5f, 0.5f)) - _e801)) + vec2<f32>(0.5f, 0.5f)) * _e818);
let _e824 = BgMet(_e797, 1f, -1f, 0f, vec2<f32>(1000f, 1000f));
m1_1 = _e824;
m2_1 = _e824;
phi_6538_ = 0i;
phi_6521_ = 0i;
loop {
let _e827 = phi_6538_;
let _e829 = phi_6521_;
phi_6599_ = _e827;
if (_e829 < 24i) {
let _e832 = bgDye;
if ((_e829 > 11i) && (_e832 == 0f)) {
phi_6599_ = _e827;
break;
}
let _e835 = c_11;
param_79 = _e835;
bgFe_f((&param_79));
phi_6522_ = 0i;
loop {
let _e837 = phi_6522_;
let _e839 = bgAny;
if ((_e837 < 1i) && _e839) {
let _e841 = ro_1;
param_80 = _e841;
let _e842 = rd_1;
param_81 = _e842;
param_82 = dot(_e803, _e803);
param_83 = false;
param_84 = 0f;
bgMeet_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
continue;
} else {
break;
}
continuing {
phi_6522_ = (_e837 + 1i);
}
}
let _e844 = bgIn0_;
a_1 = _e844;
let _e845 = bgIn1_;
b_1 = _e845;
let _e846 = bgAny;
phi_4862_ = _e846;
if _e846 {
let _e848 = a_1[1u];
let _e850 = a_1[0u];
phi_4862_ = (_e848 > _e850);
}
let _e853 = phi_4862_;
phi_4869_ = _e853;
if _e853 {
let _e855 = a_1[0u];
phi_4869_ = (_e855 < _e797);
}
let _e858 = phi_4869_;
if _e858 {
phi_6526_ = _e844.xz;
} else {
phi_6526_ = vec2<f32>(10000f, 10000f);
}
let _e861 = phi_6526_;
ha = _e861;
let _e862 = bgAny;
phi_4887_ = _e862;
if _e862 {
let _e864 = b_1[1u];
let _e866 = b_1[0u];
phi_4887_ = (_e864 > _e866);
}
let _e869 = phi_4887_;
phi_4894_ = _e869;
if _e869 {
let _e871 = b_1[0u];
phi_4894_ = (_e871 < _e797);
}
let _e874 = phi_4894_;
if _e874 {
phi_6530_ = _e845.xz;
} else {
phi_6530_ = vec2<f32>(10000f, 10000f);
}
let _e877 = phi_6530_;
hb = _e877;
let _e879 = hb[0u];
let _e881 = ha[0u];
let _e882 = (_e879 < _e881);
let _e883 = vec2(_e882);
let _e886 = m1_1;
param_85 = _e886;
let _e887 = m2_1;
param_86 = _e887;
param_87 = _e827;
param_88 = select(_e861, _e877, _e883);
let _e888 = c_11;
param_89 = _e888;
param_90 = select(0f, 1f, _e882);
bgKeep_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
let _e889 = param_85;
m1_1 = _e889;
let _e890 = param_86;
m2_1 = _e890;
let _e891 = param_87;
param_91 = _e889;
param_92 = _e890;
param_93 = _e891;
param_94 = select(_e877, _e861, _e883);
let _e894 = c_11;
param_95 = _e894;
param_96 = select(1f, 0f, _e882);
bgKeep_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e895 = param_91;
m1_1 = _e895;
let _e896 = param_92;
m2_1 = _e896;
let _e897 = param_93;
let _e899 = tm_1[0u];
let _e901 = tm_1[1u];
let _e903 = (_e897 > 1i);
local_5 = _e897;
phi_4968_ = _e903;
if !(_e903) {
let _e905 = (_e897 == 1i);
phi_4967_ = _e905;
if _e905 {
let _e907 = m1_1.cv;
phi_4967_ = (_e907 > 0.97f);
}
let _e910 = phi_4967_;
phi_4968_ = _e910;
}
let _e912 = phi_4968_;
if (_e912 || (min(_e899, _e901) > _e797)) {
phi_6599_ = _e897;
break;
}
let _e915 = tm_1[0u];
let _e916 = tm_1[1u];
if (_e915 < _e916) {
let _e919 = id_1[0u];
let _e920 = tm_1[0u];
tm_1[0u] = (_e920 + _e919);
let _e923 = st_1[0u];
let _e925 = c_11[0u];
c_11[0u] = (_e925 + _e923);
} else {
let _e928 = id_1[1u];
let _e929 = tm_1[1u];
tm_1[1u] = (_e929 + _e928);
let _e932 = st_1[1u];
let _e934 = c_11[1u];
c_11[1u] = (_e934 + _e932);
}
continue;
} else {
break;
}
continuing {
let _e1206 = local_5;
phi_6538_ = _e1206;
phi_6521_ = (_e829 + 1i);
}
}
let _e938 = phi_6599_;
let _e939 = ro_1;
param_97 = _e939;
let _e940 = rd_1;
param_98 = _e940;
let _e941 = m1_1;
param_99 = _e941;
param_100 = _e795;
let _e942 = bgLook_f((&param_97), (&param_98), (&param_99), (&param_100));
s_2 = _e942;
let _e943 = (_e793 > 0.5f);
let _e944 = (_e938 == 0i);
if (_e943 && _e944) {
let _e948 = s_2.pos[0u];
param_101 = vec2<f32>((_e948 * 1.1f), (_e791 * 30f));
let _e952 = noise_f((&param_101));
s_2.alb = mix(vec3<f32>(0.55f, 0.38f, 0.21f), vec3<f32>(0.75f, 0.57f, 0.37f), vec3(_e952));
param_102 = 0f;
param_103 = 0.05f;
param_104 = _e791;
let _e956 = bgOff_f((&param_102), (&param_103), (&param_104));
s_2.n = normalize(vec3<f32>(0f, (_e956 - smoothstep(0.17f, 0.22f, _e791)), -1f));
}
let _e963 = s_2.pos;
pos = _e963;
param_105 = _e963;
let _e964 = bgPane_f((&param_105));
let _e965 = bgB;
phi_5069_ = _e965;
if _e965 {
let _e966 = bgSf;
phi_5069_ = (abs(_e966) > 0.5f);
}
let _e970 = phi_5069_;
phi_6634_ = _e964;
if (_e970 && (_e793 < 0.5f)) {
let _e974 = pos[1u];
let _e977 = bgL[1u];
let _e979 = max(((3.43f - _e974) / _e977), 0f);
let _e981 = pos[2u];
let _e983 = bgL[2u];
let _e986 = (0.05f * _e979);
phi_6634_ = (_e964 * (1f - smoothstep((-0.02f - _e986), (0.02f + _e986), (_e981 + (_e983 * _e979)))));
}
let _e993 = phi_6634_;
let _e994 = bgB;
phi_6635_ = _e993;
if _e994 {
let _e996 = pos[0u];
phi_6635_ = (_e993 * mix(1.15f, 0.8f, clamp(((_e996 * 0.07f) + 0.5f), 0f, 1f)));
}
let _e1003 = phi_6635_;
let _e1005 = s_2.n;
let _e1008 = s_2.n;
let _e1009 = bgL;
param_106 = (_e963 + (_e1005 * 0.005f));
let _e1015 = s_2.n[1u];
param_107 = _e1015;
param_108 = ((_e1003 * dot(_e1008, _e1009)) > 0f);
let _e1016 = bgShade_f((&param_106), (&param_107), (&param_108));
sh_1 = _e1016;
if _e943 {
sh_1 = vec2<f32>(1f, 1f);
}
let _e1017 = bgB;
if ((_e1017 && _e944) && (_e795 > 1.5f)) {
let _e1022 = pos[1u];
let _e1023 = max(_e1022, 0f);
let _e1030 = sh_1[1u];
sh_1[1u] = (_e1030 * (1f - (0.4f * exp2((_e1023 * -5f)))));
}
let _e1032 = bgB;
if ((_e1032 && _e944) && (_e795 < 1.5f)) {
let _e1037 = pos[2u];
let _e1045 = sh_1[1u];
sh_1[1u] = (_e1045 * (1f - (0.45f * exp2(((_e1037 - 2f) * 4f)))));
}
let _e1047 = bgB;
phi_5184_ = _e1047;
if _e1047 {
let _e1048 = bgSf;
phi_5184_ = (abs(_e1048) > 0.5f);
}
let _e1052 = phi_5184_;
if _e1052 {
let _e1054 = pos[1u];
let _e1056 = max((3.43f - _e1054), 0f);
let _e1063 = sh_1[1u];
sh_1[1u] = (_e1063 * (1f - (0.45f * exp2((_e1056 * -2.5f)))));
}
let _e1066 = sh_1[0u];
let _e1067 = s_2.n;
let _e1068 = bgL;
let _e1071 = (_e1066 * smoothstep(0.1f, 0.4f, dot(_e1067, _e1068)));
let _e1072 = bgDraw;
phi_6649_ = _e1003;
if (_e1072 > 0f) {
let _e1074 = sh_1;
let _e1075 = sh_1[0u];
let _e1079 = sh_1[1u];
let _e1083 = bgDraw;
sh_1 = mix(_e1074, vec2<f32>((0.75f + (0.25f * _e1075)), (0.8f + (0.2f * _e1079))), vec2((0.8f * _e1083)));
let _e1087 = bgDraw;
phi_6649_ = mix(_e1003, 1f, _e1087);
}
let _e1090 = phi_6649_;
let _e1091 = s_2;
param_109 = _e1091;
let _e1092 = sh_1;
param_110 = _e1092;
param_111 = _e1090;
let _e1093 = bgLight_f((&param_109), (&param_110), (&param_111));
let _e1095 = m2_1.c;
let _e1097 = m1_1.c;
let _e1099 = all((_e1095 == _e1097));
phi_5250_ = _e1099;
if _e1099 {
let _e1101 = m2_1.k;
phi_5250_ = (_e1101 > -0.5f);
}
let _e1104 = phi_5250_;
if _e1104 {
phi_6657_ = (_e1093 * 0.7f);
} else {
let _e1107 = m2_1.k;
if (_e1107 > -0.5f) {
let _e1110 = m2_1.key;
let _e1113 = bgSky;
let _e1117 = bgSun;
phi_6656_ = (mix(vec3<f32>(0.6f, 0.2f, 0.1f), vec3<f32>(0.4f, 0.45f, 0.45f), vec3(_e1110)) * ((_e1113 * (0.5f + (0.3f * _e1071))) + ((_e1117 * (0.06f + (0.4f * _e1071))) * _e1090)));
} else {
let _e1127 = bgSky;
let _e1131 = bgSun;
phi_6656_ = (select(vec3<f32>(0.55f, 0.59f, 0.52f), vec3<f32>(0.8f, 0.73f, 0.64f), vec3((_e795 < 0.5f))) * ((_e1127 * (0.45f + (0.4f * _e1071))) + (((_e1131 * 0.45f) * _e1071) * _e1090)));
}
let _e1138 = phi_6656_;
phi_6657_ = _e1138;
}
let _e1140 = phi_6657_;
let _e1141 = bgDye;
let _e1142 = (_e1141 > 0f);
phi_5314_ = _e1142;
if _e1142 {
let _e1144 = m2_1.k;
phi_5314_ = (_e1144 < -0.5f);
}
let _e1147 = phi_5314_;
phi_6665_ = _e1140;
if _e1147 {
if (_e498 < 0f) {
let _e1151 = given.uKind[0i];
phi_6658_ = mix(vec3<f32>(0.7f, 0.7f, 0.7f), (_e1151 * _e1151), vec3(-(_e498)));
} else {
phi_6658_ = vec3<f32>(0.75f, 0.75f, 0.75f);
}
let _e1157 = phi_6658_;
let _e1158 = bgSky;
let _e1162 = bgSun;
let _e1168 = bgDye;
phi_6665_ = mix(_e1140, (_e1157 * ((_e1158 * (0.45f + (0.4f * _e1071))) + (((_e1162 * 0.45f) * _e1071) * _e1090))), vec3(_e1168));
}
let _e1172 = phi_6665_;
if _e944 {
phi_6666_ = _e1093;
} else {
let _e1174 = m1_1.cv;
phi_6666_ = mix(_e1172, _e1093, vec3(_e1174));
}
let _e1178 = phi_6666_;
param_112 = _e1178;
let _e1179 = screenOf_f((&param_112));
return _e1179;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e415 = (*a_2);
let _e416 = cos(_e415);
let _e417 = (*a_2);
let _e418 = sin(_e417);
return mat2x2<f32>(vec2<f32>(_e416, -(_e418)), vec2<f32>(_e418, _e416));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_113: f32;
var phi_6669_: f32;
let _e418 = given.uStand[0u];
param_113 = _e418;
let _e419 = rot_f((&param_113));
let _e420 = (*p_5);
(*p_5) = (_e419 * _e420);
let _e424 = given.uBend[0u];
if (_e424 > 1.5f) {
let _e426 = (6.2831855f / _e424);
let _e427 = (*p_5);
let _e428 = length(_e427);
if (_e428 > 0.00001f) {
let _e431 = (*p_5)[1u];
let _e433 = (*p_5)[0u];
phi_6669_ = atan2(_e431, _e433);
} else {
phi_6669_ = 0f;
}
let _e436 = phi_6669_;
let _e443 = abs(((_e436 - (floor((_e436 / _e426)) * _e426)) - (3.1415927f / _e424)));
(*p_5) = (vec2<f32>(cos(_e443), sin(_e443)) * _e428);
}
let _e450 = given.uBend[1u];
let _e452 = (*p_5);
let _e453 = (*p_5);
let _e458 = (*p_5);
(*p_5) = (_e458 * max(0.2f, (1f + ((0.55f * _e450) * dot(_e452, _e453)))));
let _e462 = given.uBend[2u];
let _e465 = (*p_5)[1u];
let _e468 = given.uTime;
let _e472 = (*p_5)[1u];
let _e480 = (*p_5)[0u];
let _e485 = (*p_5)[0u];
let _e494 = (*p_5);
(*p_5) = (_e494 + (vec2<f32>((sin(((_e465 * 9f) + (_e468 * 0.53f))) + (0.6f * sin(((_e472 * 21f) - (_e468 * 0.71f))))), (sin(((_e480 * 8f) - (_e468 * 0.47f))) + (0.6f * sin(((_e485 * 19f) + (_e468 * 0.67f)))))) * (0.02f * _e462)));
let _e496 = (*p_5);
let _e499 = given.uStand[3u];
let _e503 = given.uStand;
return ((_e496 / vec2(_e499)) + _e503.yz);
}
fn main_1() {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var phi_5953_: vec2<f32>;
var phi_5954_: vec3<f32>;
bgD0_ = vec4<f32>(1f, 1f, 1f, 1f);
bgD1_ = vec4<f32>(1f, 1f, 1f, 1f);
bgF1_ = vec4<f32>(0f, 0f, 0f, 0f);
bgKi = 0f;
let _e423 = gl_FragCoord_1[0u];
let _e426 = given.uRes[1u];
let _e428 = gl_FragCoord_1[1u];
let _e430 = gl_FragCoord_1;
let _e435 = vec4<f32>(_e423, (_e426 - _e428), _e430.z, _e430.w).xy;
let _e437 = given.uRes;
let _e441 = ((_e435 - (_e437 * 0.5f)) / vec2(_e426));
let _e443 = given.uSize;
let _e446 = (_e441 / vec2((0.5f + _e443)));
let _e448 = given.uWorld;
let _e449 = (_e448 > 0.5f);
phi_5953_ = _e446;
if _e449 {
param_114 = _e446;
let _e450 = worldStand_f((&param_114));
phi_5953_ = _e450;
}
let _e452 = phi_5953_;
param_115 = _e452;
let _e453 = render_f((&param_115));
let _e454 = max(_e453, vec3<f32>(0f, 0f, 0f));
phi_5954_ = _e454;
if _e449 {
param_116 = _e454;
param_117 = _e441;
let _e455 = worldColour_f((&param_116), (&param_117));
phi_5954_ = _e455;
}
let _e457 = phi_5954_;
param_118 = _e457;
let _e459 = given.uHue;
param_119 = _e459;
let _e460 = hueShift_f((&param_118), (&param_119));
param_120 = _e460;
let _e461 = grade_f((&param_120));
let _e463 = given.uTime;
param_121 = (_e435 + vec2((fract(_e463) * 91.7f)));
let _e468 = hash21_f((&param_121));
let _e473 = clamp((_e461 + vec3(((_e468 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e473.x, _e473.y, _e473.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
