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
var<private> HALF: f32;
var<private> gOff: vec2<f32>;
var<private> gTop: f32;
var<private> gPitch: f32;
var<private> gSun: f32;
var<private> gForm: bool;
var<private> gWide: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> oFew: f32;
var<private> oWide: f32;
var<private> oThin: f32;
var<private> oRoof: f32;
var<private> oTall: f32;
var<private> oFlat: f32;
var<private> oVale: f32;
var<private> gCam: vec2<f32>;
var<private> gRing: f32;
var<private> gCueRing: f32;
var<private> gGlow: vec3<f32>;
var<private> oBall: f32;
var<private> oDay: f32;
var<private> oDusk: f32;
var<private> oLine: f32;
var<private> oLamp: f32;
var<private> oSnow: f32;
var<private> oSea: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e377 = (*p);
(*p) = fract((_e377 * vec2<f32>(105.354f, 406.228f)));
let _e380 = (*p);
let _e381 = (*p);
let _e384 = (*p);
(*p) = (_e384 + vec2(dot(_e380, (_e381 + vec2<f32>(47.04f, 47.04f)))));
let _e388 = (*p)[0u];
let _e390 = (*p)[1u];
return fract((_e388 * _e390));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e377 = (*c);
let _e385 = (*c)[2u];
let _e389 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e377.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e389)) * _e385);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e379 = (*c_1);
let _e384 = (*c_1);
let _e390 = (*c_1)[2u];
let _e392 = (*c_1)[1u];
let _e395 = mix(vec4<f32>(_e379.z, _e379.y, -1f, 0.6666667f), vec4<f32>(_e384.y, _e384.z, 0f, -0.33333334f), vec4(step(_e390, _e392)));
q = _e395;
let _e398 = (*c_1)[0u];
let _e403 = (*c_1)[0u];
let _e408 = q[0u];
let _e409 = (*c_1)[0u];
r = mix(vec4<f32>(_e395.x, _e395.y, _e395.w, _e398), vec4<f32>(_e403, _e395.y, _e395.z, _e395.x), vec4(step(_e408, _e409)));
let _e414 = r[0u];
let _e416 = r[3u];
let _e418 = r[1u];
let _e420 = (_e414 - min(_e416, _e418));
let _e422 = r[2u];
let _e423 = r[3u];
let _e424 = r[1u];
let _e431 = r[0u];
let _e434 = r[0u];
return vec3<f32>(abs((_e422 + ((_e423 - _e424) / ((6f * _e420) + 0.000001f)))), (_e420 / (_e431 + 0.000001f)), _e434);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6242_: bool;
let _e381 = given.uCalm;
let _e382 = (_e381 <= 0f);
phi_6242_ = _e382;
if _e382 {
let _e384 = given.uPull;
phi_6242_ = (_e384 <= 0f);
}
let _e387 = phi_6242_;
if _e387 {
let _e388 = (*c_2);
return _e388;
}
let _e389 = (*c_2);
param = _e389;
let _e390 = gradeToHsv_f((&param));
h = _e390;
let _e392 = given.uArcMid;
let _e394 = given.uArcWide;
let _e396 = h[0u];
let _e404 = h[1u];
let _e407 = h[2u];
param_1 = vec3<f32>(fract((_e392 + (_e394 * sin((6.2831855f * (_e396 - 0.32f)))))), (_e404 * 0.9f), _e407);
let _e409 = gradeToRgb_f((&param_1));
let _e410 = (*c_2);
let _e412 = given.uPull;
(*c_2) = mix(_e410, _e409, vec3(_e412));
let _e415 = (*c_2);
let _e417 = (*c_2);
(*c_2) = mix(_e417, vec3(dot(_e415, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e381));
let _e421 = min(_e381, 0.5f);
let _e422 = (*c_2);
return ((_e422 * (1f - (0.2f * _e421))) + vec3((0.024f * _e421)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e378 = (*turn);
let _e379 = (_e378 * 6.2831855f);
let _e380 = cos(_e379);
let _e381 = (*c_3);
let _e383 = (*c_3);
let _e388 = (*c_3);
return (((_e381 * _e380) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e383) * sin(_e379))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e388)) * (1f - _e380)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e377 = (*c_4);
return dot(_e377, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6690_: f32;
var phi_6691_: vec3<f32>;
var phi_6692_: f32;
let _e381 = (*c_5);
let _e385 = given.uTouch[0u];
(*c_5) = (min(_e381, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e385)));
let _e389 = (*c_5);
let _e392 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e389, vec3((1f + (select(1.1f, 0.7f, (_e392 < 0f)) * _e392)))), vec3<f32>(0f, 0f, 0f));
let _e400 = (*c_5);
param_2 = _e400;
let _e401 = worldLight_f((&param_2));
let _e404 = given.uTouch[3u];
phi_6690_ = _e401;
if (_e404 > 0f) {
let _e406 = (*c_5);
(*c_5) = max((_e406 + vec3((_e404 * (1f - (2f * min(_e401, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e414 = (*c_5);
param_3 = _e414;
let _e415 = worldLight_f((&param_3));
phi_6690_ = _e415;
}
let _e417 = phi_6690_;
let _e419 = given.uToned;
if (_e419 > 0f) {
let _e421 = clamp(_e417, 0f, 1f);
if (_e421 < 0.5f) {
let _e425 = given.uTones[0i];
let _e428 = given.uTones[1i];
phi_6691_ = mix(_e425, _e428, vec3(smoothstep(0f, 0.5f, _e421)));
} else {
let _e434 = given.uTones[1i];
let _e437 = given.uTones[2i];
phi_6691_ = mix(_e434, _e437, vec3(smoothstep(0.5f, 1f, _e421)));
}
let _e442 = phi_6691_;
let _e443 = (*c_5);
(*c_5) = mix(_e443, _e442, vec3(_e419));
}
let _e446 = (*c_5);
param_4 = _e446;
let _e447 = worldLight_f((&param_4));
let _e449 = (*c_5);
let _e452 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e447), _e449, vec3((1f + (select(1.2f, 1f, (_e452 < 0f)) * _e452)))), vec3<f32>(0f, 0f, 0f));
let _e462 = given.uMist[3u];
if (_e462 > 0f) {
let _e465 = (*p_1)[1u];
let _e467 = clamp((0.5f + _e465), 0f, 1f);
let _e469 = given.uMistFrom;
if (_e469 < 0f) {
phi_6692_ = mix(1f, (1f - _e467), -(_e469));
} else {
phi_6692_ = mix(1f, _e467, _e469);
}
let _e476 = phi_6692_;
let _e477 = (*c_5);
let _e479 = given.uMist;
(*c_5) = mix(_e477, _e479.xyz, vec3(clamp((_e462 * mix(1f, (1.4f * _e476), abs(_e469))), 0f, 1f)));
}
let _e488 = (*c_5);
let _e490 = given.uEdge;
let _e491 = (*p_1);
return (_e488 * (1f - (_e490 * smoothstep(0.3f, 1.05f, length((_e491 * vec2<f32>(0.8f, 1.1f)))))));
}
fn line_f(x: ptr<function, f32>, edge: ptr<function, f32>, w: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
let _e380 = (*edge);
let _e381 = (*w);
let _e383 = (*s);
let _e385 = (*edge);
let _e386 = (*w);
let _e388 = (*x);
let _e390 = (*w);
let _e392 = (*w);
let _e393 = (*s);
return ((smoothstep(((_e380 - _e381) - _e383), (_e385 - _e386), _e388) * _e390) / (_e392 + _e393));
}
fn waveAt_f(at: ptr<function, vec2<f32>>) -> f32 {
let _e377 = (*at);
let _e378 = gCam;
let _e380 = length((_e377 - _e378));
let _e381 = gWide;
if _e381 {
let _e383 = given.uHits;
let _e384 = gRing;
let _e392 = given.uCue;
let _e393 = gCueRing;
return ((_e383 * exp(-(pow(((_e380 - _e384) * 0.5f), 2f)))) + (_e392 * exp(-(pow(((_e380 - _e393) * 0.4f), 2f)))));
}
let _e402 = given.uHits;
let _e403 = gRing;
let _e411 = given.uCue;
let _e412 = gCueRing;
return ((_e402 * exp(-(pow(((_e380 - _e403) * 0.9f), 2f)))) + (_e411 * exp(-(pow(((_e380 - _e412) * 0.6f), 2f)))));
}
fn hexDist_f(p_2: ptr<function, vec2<f32>>) -> f32 {
let _e377 = (*p_2);
(*p_2) = abs(_e377);
let _e379 = (*p_2);
let _e382 = (*p_2)[0u];
return max(dot(_e379, vec2<f32>(0.5f, 0.8660254f)), _e382);
}
fn left_f(id: ptr<function, vec2<f32>>, h_1: ptr<function, f32>) -> f32 {
var param_5: vec2<f32>;
var phi_6424_: f32;
let _e379 = oFew;
if (_e379 > 0f) {
let _e381 = (*h_1);
let _e383 = (*id);
param_5 = (_e383 + vec2<f32>(3.3f, 3.3f));
let _e385 = hash21_f((&param_5));
let _e389 = oFew;
phi_6424_ = smoothstep(-0.12f, 0f, (fract(((_e381 * 47.31f) + (0.5f * _e385))) - (0.82f * _e389)));
} else {
phi_6424_ = 1f;
}
let _e394 = phi_6424_;
return _e394;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e382 = (*p_3);
let _e383 = floor(_e382);
let _e384 = (*p_3);
let _e385 = fract(_e384);
f = ((_e385 * _e385) * (vec2<f32>(3f, 3f) - (_e385 * 2f)));
param_6 = _e383;
let _e390 = hash21_f((&param_6));
param_7 = (_e383 + vec2<f32>(1f, 0f));
let _e392 = hash21_f((&param_7));
let _e394 = f[0u];
param_8 = (_e383 + vec2<f32>(0f, 1f));
let _e397 = hash21_f((&param_8));
param_9 = (_e383 + vec2<f32>(1f, 1f));
let _e399 = hash21_f((&param_9));
let _e400 = f[0u];
let _e403 = f[1u];
return mix(mix(_e390, _e392, _e394), mix(_e397, _e399, _e400), _e403);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e377 = (*x_1);
let _e379 = (clamp(_e377, 0f, 1f) * 15f);
let _e381 = i32(floor(_e379));
let _e384 = given.uBands[_e381];
let _e389 = given.uBands[min((_e381 + 1i), 15i)];
return mix(_e384, _e389, fract(_e379));
}
fn bandOf_f(i: ptr<function, f32>) -> f32 {
let _e377 = (*i);
let _e379 = ((_e377 + 8.5f) * 0.0625f);
return (1f - abs(((_e379 - (floor((_e379 / 2f)) * 2f)) - 1f)));
}
fn columnH_f(mid: ptr<function, vec2<f32>>, lv: ptr<function, f32>, bx: ptr<function, f32>) -> f32 {
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var phi_6506_: f32;
var phi_6505_: f32;
let _e386 = (*mid)[0u];
param_10 = floor(_e386);
let _e388 = bandOf_f((&param_10));
(*bx) = _e388;
let _e389 = (*bx);
param_11 = _e389;
let _e390 = band_f((&param_11));
(*lv) = _e390;
let _e391 = (*mid);
param_12 = ((_e391 * 0.37f) + vec2<f32>(2.3f, 2.3f));
let _e394 = hash21_f((&param_12));
let _e397 = (*lv);
let _e402 = given.uEnergy;
let _e406 = ((0.25f + (0.6f * _e394)) + ((_e397 * (0.4f + (1.9f * _e394))) * (0.55f + (0.6f * _e402))));
let _e407 = gForm;
phi_6505_ = _e406;
if _e407 {
let _e408 = oTall;
let _e412 = (0.1f * _e394);
let _e414 = (*lv);
let _e417 = oFlat;
let _e419 = oWide;
let _e423 = (*mid);
param_13 = ((_e423 * 0.17f) + vec2<f32>(3f, 3f));
let _e426 = noise_f((&param_13));
let _e431 = (*lv);
let _e434 = oVale;
let _e437 = (*mid);
param_14 = _e437;
param_15 = _e394;
let _e438 = left_f((&param_14), (&param_15));
let _e439 = mix((0.12f + _e412), mix((mix((_e406 * (1f + (1.2f * _e408))), ((0.3f + _e412) + (0.35f * _e414)), _e417) * (1f + (0.4f * _e419))), (((0.2f + (3.6f * pow(_e426, 2f))) + _e412) + (0.75f * _e431)), _e434), _e438);
let _e442 = given.uOwn[0i];
phi_6506_ = _e439;
if (_e442 > 0f) {
let _e446 = (*mid)[0u];
phi_6506_ = mix(_e439, min(_e439, ((0.55f + (0.4f * _e394)) + (0.55f * max((abs(_e446) - 1.2f), 0f)))), min((_e442 * 2f), 1f));
}
let _e457 = phi_6506_;
phi_6505_ = _e457;
}
let _e459 = phi_6505_;
return _e459;
}
fn hexAt_f(p_4: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e377 = (*p_4);
let _e381 = ((floor((_e377 * vec2<f32>(1f, 0.57735026f))) + vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 1.7320508f));
let _e382 = (*p_4);
let _e386 = (floor(((_e382 * vec2<f32>(1f, 0.57735026f)) + vec2<f32>(0.5f, 0.5f))) * vec2<f32>(1f, 1.7320508f));
let _e387 = (*p_4);
let _e389 = (*p_4);
let _e392 = (*p_4);
let _e394 = (*p_4);
let _e399 = select(_e386, _e381, vec2((dot((_e387 - _e381), (_e389 - _e381)) < dot((_e392 - _e386), (_e394 - _e386)))));
let _e400 = (*p_4);
let _e401 = (_e400 - _e399);
return vec4<f32>(_e401.x, _e401.y, _e399.x, _e399.y);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e377 = (*light);
(*light) = max(_e377, vec3<f32>(0f, 0f, 0f));
let _e379 = (*light);
let _e380 = (*light);
let _e384 = (*light);
(*light) = ((_e379 * (vec3<f32>(1f, 1f, 1f) + (_e380 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e384));
let _e387 = (*light);
return pow(_e387, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e379 = (*p_5);
param_16 = _e379;
let _e380 = hash21_f((&param_16));
let _e381 = (*p_5);
param_17 = ((_e381 + vec2(_e380)) + vec2<f32>(17.3f, 17.3f));
let _e385 = hash21_f((&param_17));
return vec2<f32>(_e380, _e385);
}
fn ncFlakes_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_18: vec2<f32>;
var phi_6470_: f32;
var phi_6469_: i32;
var local: f32;
var local_1: f32;
phi_6470_ = 0f;
phi_6469_ = 0i;
loop {
let _e380 = phi_6470_;
let _e382 = phi_6469_;
local = _e380;
if (_e382 < 3i) {
let _e384 = f32(_e382);
let _e387 = (*p_6);
let _e390 = given.uTime;
let _e401 = (_e390 * (0.9f + (0.15f * _e384)));
let _e410 = (((_e387 * (9f + (6f * _e384))) + vec2<f32>(((_e390 * (0.25f + (0.1f * _e384))) + (0.4f * sin(((_e390 * 0.3f) + _e384)))), (_e401 - (floor((_e401 / 512f)) * 512f)))) + vec2((_e384 * 13.7f)));
param_18 = (floor(_e410) + vec2((_e384 * 31f)));
let _e415 = hash22_f((&param_18));
h_2 = _e415;
let _e424 = h_2[0u];
let _e429 = h_2[1u];
local_1 = (_e380 + ((smoothstep(0.09f, 0.02f, length(((fract(_e410) - vec2<f32>(0.5f, 0.5f)) - ((_e415 - vec2<f32>(0.5f, 0.5f)) * 0.75f)))) * (0.35f + (0.4f * _e424))) * step(0.35f, _e429)));
continue;
} else {
break;
}
continuing {
let _e438 = local_1;
phi_6470_ = _e438;
phi_6469_ = (_e382 + 1i);
}
}
let _e435 = local;
return _e435;
}
fn ncMatt_f(alb: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e378 = (*alb);
let _e380 = (*n)[1u];
let _e386 = given.uKind[0i];
let _e390 = gSun;
let _e393 = (*n);
let _e399 = (*n)[2u];
return (_e378 * (((mix(vec3<f32>(0.75f, 0.88f, 1.1f), (_e386 + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.19f + (0.12f * clamp(_e380, 0f, 1f)))) + ((vec3<f32>(1f, 0.94f, 0.84f) * (_e390 * 1.45f)) * clamp(dot(_e393, vec3<f32>(-0.66f, 0.62f, -0.42f)), 0f, 1f))) + vec3((0.1f * clamp(-(_e399), 0f, 1f)))));
}
fn ncAir_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6464_: vec3<f32>;
var phi_6465_: vec3<f32>;
let _e378 = (*rd)[1u];
let _e379 = max(_e378, 0f);
let _e382 = given.uKind[0i];
let _e383 = (_e382 * _e382);
let _e386 = given.uKind[1i];
let _e387 = (_e386 * _e386);
let _e390 = given.uKind[4i];
let _e391 = (_e390 * _e390);
let _e392 = oDay;
phi_6464_ = vec3<f32>(0f, 0f, 0f);
if (_e392 > 0f) {
let _e394 = oDay;
let _e404 = given.uLevel;
phi_6464_ = ((mix(mix(vec3<f32>(1.02f, 0.98f, 0.9f), (_e387 * 1.3f), vec3<f32>(0.4f, 0.4f, 0.4f)), ((_e383 * 0.9f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(smoothstep(0f, 0.5f, _e379))) * _e394) * (0.8f + (0.2f * _e404)));
}
let _e409 = phi_6464_;
let _e410 = oDusk;
phi_6465_ = _e409;
if (_e410 > 0f) {
let _e412 = (*rd);
let _e413 = dot(_e412, vec3<f32>(0f, 0.16f, 0.987f));
let _e439 = oDusk;
let _e442 = given.uLevel;
phi_6465_ = (_e409 + ((mix((mix(((_e391 * 0.85f) + (_e387 * 0.12f)), (_e383 * 0.3f), vec3(smoothstep(0f, 0.5f, (sqrt(_e379) * 0.85f)))) + ((_e391 * 0.5f) * pow(clamp(_e413, 0f, 1f), 14f))), ((mix(_e391, vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.35f, 0.35f, 0.35f)) * 2.6f) * (0.45f + (0.55f * smoothstep(0f, 0.3f, _e379)))), vec3((smoothstep(0.9705f, 0.9722f, _e413) * smoothstep(0f, 0.07f, _e379)))) * _e439) * (0.55f + (0.65f * _e442))));
}
let _e448 = phi_6465_;
return _e448;
}
fn ncSnow_f(n_1: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, lv_1: ptr<function, f32>, at_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
let _e385 = (*at_1);
param_19 = (_e385 * 2.3f);
let _e387 = noise_f((&param_19));
let _e389 = (*at_1);
param_20 = (_e389 * 7f);
let _e391 = noise_f((&param_20));
let _e395 = given.uLevel;
let _e399 = (*n_1);
let _e405 = (*hue);
let _e406 = (*lv_1);
let _e408 = (*lv_1);
param_21 = vec3<f32>(0f, 0.6f, 0.8f);
let _e412 = ncAir_f((&param_21));
let _e414 = oDay;
param_22 = vec3<f32>(0.88f, 0.9f, 0.94f);
let _e418 = (*n_1);
param_23 = _e418;
let _e419 = ncMatt_f((&param_22), (&param_23));
let _e420 = oDay;
return (mix(((((vec3<f32>(0.3f, 0.4f, 0.62f) * (0.1f + (0.1f * _e395))) * (0.35f + (1.3f * clamp(dot(_e399, vec3<f32>(-0.66f, 0.62f, -0.42f)), 0f, 1f)))) + (((_e405 * _e406) * _e408) * 0.2f)) + ((_e412 * 0.35f) * (1f - _e414))), _e419, vec3(_e420)) * (0.85f + ((0.3f * _e387) * _e391)));
}
fn ncInk_f(n_2: ptr<function, vec3<f32>>, hue_1: ptr<function, vec3<f32>>, lv_2: ptr<function, f32>, mark: ptr<function, f32>) -> vec3<f32> {
let _e380 = gSun;
let _e382 = (*n_2);
let _e389 = (*hue_1);
let _e391 = (*lv_2);
let _e397 = (*mark);
return (((vec3<f32>(1.326f, 1.274f, 1.17f) * (0.6f + ((0.4f * _e380) * clamp((dot(_e382, vec3<f32>(-0.66f, 0.62f, -0.42f)) * 3f), 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), (_e389 * 0.95f), vec3((0.25f + (0.6f * _e391))))) * (1f - (0.94f * clamp(_e397, 0f, 1f))));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e377 = (*k);
(*k) = clamp(_e377, 0f, 4f);
let _e379 = (*k);
let _e381 = i32(floor(_e379));
let _e384 = given.uKind[_e381];
let _e389 = given.uKind[min((_e381 + 1i), 4i)];
let _e390 = (*k);
return mix(_e384, _e389, vec3(fract(_e390)));
}
fn ncStone_f(bx_1: ptr<function, f32>) -> vec3<f32> {
var param_24: f32;
let _e378 = (*bx_1);
param_24 = (_e378 * 4f);
let _e380 = kindColour_f((&param_24));
return ((_e380 * _e380) * 1.15f);
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e378 = (*c_6);
let _e381 = (*c_6);
let _e382 = (*k_1);
return max(mix(vec3(dot(_e378, vec3<f32>(0.33f, 0.33f, 0.33f))), _e381, vec3(_e382)), vec3<f32>(0f, 0f, 0f));
}
fn hueOf_f(bx_2: ptr<function, f32>) -> vec3<f32> {
var param_25: f32;
var param_26: vec3<f32>;
var param_27: f32;
let _e380 = (*bx_2);
param_25 = (_e380 * 4f);
let _e382 = kindColour_f((&param_25));
param_26 = _e382;
param_27 = 1.5f;
let _e383 = rich_f((&param_26), (&param_27));
return _e383;
}
fn sky_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_28: vec3<f32>;
var phi_6504_: vec3<f32>;
let _e379 = given.uTone;
let _e380 = vec3(_e379);
let _e383 = (*rd_1)[1u];
let _e384 = abs(_e383);
let _e390 = given.uLevel;
let _e394 = (*rd_1);
let _e396 = clamp(dot(_e394, vec3<f32>(0f, 0.029986508f, 0.9995503f)), 0f, 1f);
let _e406 = (((mix(vec3<f32>(0.2f, 0.25f, 0.8f), vec3<f32>(0.9f, 0.35f, 0.25f), _e380) * exp((_e384 * -30f))) * (0.03f + (0.16f * _e390))) + ((mix(vec3<f32>(0.6f, 0.75f, 1f), vec3<f32>(1f, 0.7f, 0.45f), _e380) * ((pow(_e396, 2500f) * 3f) + (pow(_e396, 200f) * 0.25f))) * (0.25f + _e390)));
let _e409 = given.uOwn[1i];
phi_6504_ = _e406;
if (_e409 != 0f) {
let _e414 = (*rd_1);
param_28 = _e414;
let _e415 = ncAir_f((&param_28));
phi_6504_ = ((_e406 * (1f - abs(_e409))) + _e415);
}
let _e418 = phi_6504_;
return _e418;
}
fn inPost_f(R: ptr<function, f32>, o: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, tn: ptr<function, f32>, tf: ptr<function, f32>, n_3: ptr<function, vec3<f32>>) {
let _e382 = (*rd_2);
let _e384 = (*rd_2);
let _e387 = max(dot(_e382.xz, _e384.xz), 0.000001f);
let _e388 = (*o);
let _e390 = (*rd_2);
let _e392 = dot(_e388.xz, _e390.xz);
let _e394 = (*o);
let _e396 = (*o);
let _e399 = (*R);
let _e400 = (*R);
let _e404 = ((_e392 * _e392) - (_e387 * (dot(_e394.xz, _e396.xz) - (_e399 * _e400))));
if (_e404 <= 0f) {
(*tn) = 100000000f;
return;
}
let _e406 = sqrt(_e404);
let _e409 = ((-(_e392) - _e406) / _e387);
let _e410 = (*tn);
if (_e409 > _e410) {
(*tn) = _e409;
let _e413 = (*o)[0u];
let _e415 = (*rd_2)[0u];
let _e419 = (*o)[2u];
let _e421 = (*rd_2)[2u];
let _e425 = (*R);
(*n_3) = (vec3<f32>((_e413 + (_e415 * _e409)), 0f, (_e419 + (_e421 * _e409))) / vec3(_e425));
}
let _e428 = (*tf);
(*tf) = min(_e428, ((_e406 - _e392) / _e387));
return;
}
fn under_f(N: ptr<function, vec3<f32>>, d: ptr<function, f32>, o_1: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, tn_1: ptr<function, f32>, tf_1: ptr<function, f32>, n_4: ptr<function, vec3<f32>>) {
let _e383 = (*N);
let _e384 = (*rd_3);
let _e385 = dot(_e383, _e384);
let _e386 = (*d);
let _e387 = (*N);
let _e388 = (*o_1);
let _e390 = (_e386 - dot(_e387, _e388));
if (abs(_e385) < 0.000001f) {
if (_e390 < 0f) {
(*tn_1) = 100000000f;
}
return;
}
let _e394 = (_e390 / _e385);
if (_e385 < 0f) {
let _e396 = (*tn_1);
if (_e394 > _e396) {
(*tn_1) = _e394;
let _e398 = (*N);
(*n_4) = _e398;
}
} else {
let _e399 = (*tf_1);
(*tf_1) = min(_e399, _e394);
}
return;
}
fn hexWalk_f(ro: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>, most: ptr<function, i32>, glow: ptr<function, bool>, t: ptr<function, f32>, n_5: ptr<function, vec3<f32>>, hx: ptr<function, vec4<f32>>, H: ptr<function, f32>, lv_3: ptr<function, f32>, bx_3: ptr<function, f32>) -> i32 {
var q_1: vec3<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var te: vec3<f32>;
var t1_: vec3<f32>;
var t2_: vec3<f32>;
var y: vec3<f32>;
var param_33: vec3<f32>;
var param_34: f32;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: f32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var phi_6507_: f32;
var phi_6508_: f32;
var phi_6509_: f32;
var phi_6510_: i32;
var phi_3132_: bool;
var phi_6517_: vec3<f32>;
var phi_6515_: f32;
var phi_6513_: f32;
var phi_6511_: i32;
var phi_6532_: f32;
var phi_6534_: vec3<f32>;
var phi_6516_: vec3<f32>;
var phi_6514_: f32;
var phi_6512_: f32;
var phi_6531_: vec3<f32>;
var phi_6519_: f32;
var phi_6518_: f32;
var phi_3392_: bool;
var phi_3418_: bool;
var phi_3477_: bool;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: f32;
let _e417 = (*rd_4)[0u];
let _e418 = (*rd_4);
let _e421 = (*rd_4);
let _e424 = vec3<f32>(_e417, dot(_e418.xz, vec2<f32>(0.5f, 0.8660254f)), dot(_e421.xz, vec2<f32>(-0.5f, 0.8660254f)));
let _e427 = mix(_e424, vec3<f32>(0.0001f, 0.0001f, 0.0001f), step(abs(_e424), vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e428 = oThin;
let _e431 = oRoof;
let _e432 = (1.5f * _e431);
(*H) = 0f;
(*lv_3) = 0f;
(*bx_3) = 0f;
(*n_5) = vec3<f32>(0f, 1f, 0f);
(*hx) = vec4<f32>(0f, 0f, 0f, 0f);
let _e434 = (*ro)[1u];
let _e435 = gTop;
if (_e434 > _e435) {
let _e438 = (*rd_4)[1u];
if (_e438 < -0.0001f) {
let _e440 = gTop;
let _e441 = (*ro)[1u];
let _e443 = (*rd_4)[1u];
phi_6507_ = ((_e440 - _e441) / _e443);
} else {
phi_6507_ = 1000f;
}
let _e446 = phi_6507_;
phi_6508_ = _e446;
} else {
phi_6508_ = 0f;
}
let _e448 = phi_6508_;
(*t) = _e448;
let _e450 = (*rd_4)[1u];
if (_e450 < -0.0001f) {
let _e452 = (*ro)[1u];
let _e454 = (*rd_4)[1u];
phi_6509_ = (-(_e452) / _e454);
} else {
phi_6509_ = 1000000000f;
}
let _e457 = phi_6509_;
let _e460 = given.uOwn[4i];
let _e462 = oThin;
let _e467 = ((0.5f + (0.31f * _e428)) * (1f - (0.02f * step(0.0001f, (abs(_e460) - _e462)))));
let _e468 = (vec3<f32>(1f, 1f, 1f) / _e427);
phi_6510_ = 0i;
loop {
let _e470 = phi_6510_;
if (_e470 < 42i) {
let _e472 = (*most);
let _e473 = (_e470 >= _e472);
phi_3132_ = _e473;
if !(_e473) {
let _e475 = (*t);
phi_3132_ = (_e475 > 32f);
}
let _e478 = phi_3132_;
if _e478 {
break;
}
let _e479 = (*ro);
let _e480 = (*rd_4);
let _e481 = (*t);
let _e483 = (_e479 + (_e480 * _e481));
q_1 = _e483;
param_29 = _e483.xz;
let _e485 = hexAt_f((&param_29));
(*hx) = _e485;
let _e486 = (*hx);
param_30 = _e486.zw;
let _e488 = columnH_f((&param_30), (&param_31), (&param_32));
let _e489 = param_31;
(*lv_3) = _e489;
let _e490 = param_32;
(*bx_3) = _e490;
(*H) = _e488;
let _e492 = (*hx)[0u];
let _e493 = (*hx);
let _e496 = (*hx);
let _e499 = vec3<f32>(_e492, dot(_e493.xy, vec2<f32>(0.5f, 0.8660254f)), dot(_e496.xy, vec2<f32>(-0.5f, 0.8660254f)));
let _e500 = sign(_e427);
te = (((_e500 * 0.5f) - _e499) / _e427);
let _e505 = te[0u];
let _e507 = te[1u];
let _e509 = te[2u];
let _e512 = max(min(_e505, min(_e507, _e509)), 0f);
let _e513 = (*H);
let _e515 = (_e513 + (_e431 * 0.45000002f));
let _e517 = q_1[1u];
let _e518 = (*rd_4)[1u];
if ((_e517 + min((_e518 * _e512), 0f)) < (_e515 + 0.001f)) {
let _e524 = (*hx)[0u];
let _e525 = q_1[1u];
let _e527 = (*hx)[1u];
let _e528 = vec3<f32>(_e524, _e525, _e527);
let _e530 = (-(_e499) * _e468);
let _e532 = (abs(_e468) * _e467);
let _e533 = (_e530 - _e532);
t1_ = _e533;
t2_ = (_e530 + _e532);
let _e541 = t1_[0u];
let _e543 = t1_[1u];
let _e545 = t1_[2u];
let _e547 = max(_e541, max(_e543, _e545));
let _e549 = t2_[0u];
let _e551 = t2_[1u];
let _e553 = t2_[2u];
let _e555 = min(_e549, min(_e551, _e553));
y = ((step(_e533.yzx, _e533) * step(_e533.zxy, _e533)) * -(_e500));
let _e559 = y[0u];
let _e561 = y[1u];
let _e563 = y[2u];
let _e567 = y[1u];
let _e568 = y[2u];
let _e571 = vec3<f32>((_e559 + (0.5f * (_e561 - _e563))), 0f, (0.8660254f * (_e567 + _e568)));
phi_6516_ = _e571;
phi_6514_ = _e555;
phi_6512_ = _e547;
if (_e432 > 0f) {
phi_6517_ = _e571;
phi_6515_ = _e555;
phi_6513_ = _e547;
phi_6511_ = 0i;
loop {
let _e574 = phi_6517_;
let _e576 = phi_6515_;
let _e578 = phi_6513_;
let _e580 = phi_6511_;
local_5 = _e574;
local_6 = _e576;
local_7 = _e578;
if (_e580 < 6i) {
if (_e580 < 3i) {
phi_6532_ = _e432;
} else {
phi_6532_ = (_e431 * -1.5f);
}
let _e585 = phi_6532_;
let _e592 = (_e580 - (i32(floor((f32(_e580) / f32(3i)))) * 3i));
if (_e592 == 0i) {
phi_6534_ = vec3<f32>(1f, 0f, 0f);
} else {
let _e596 = select(vec2<f32>(-0.5f, 0.8660254f), vec2<f32>(0.5f, 0.8660254f), vec2((_e592 == 1i)));
phi_6534_ = vec3<f32>(_e596.x, _e596.y, 0f).xzy;
}
let _e602 = phi_6534_;
param_33 = ((_e602 * _e585) + vec3<f32>(0f, 1f, 0f));
param_34 = _e515;
param_35 = _e528;
let _e605 = (*rd_4);
param_36 = _e605;
param_37 = _e578;
param_38 = _e576;
param_39 = _e574;
under_f((&param_33), (&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
let _e606 = param_37;
let _e607 = param_38;
let _e608 = param_39;
local_2 = _e608;
local_3 = _e607;
local_4 = _e606;
continue;
} else {
break;
}
continuing {
let _e705 = local_2;
phi_6517_ = _e705;
let _e708 = local_3;
phi_6515_ = _e708;
let _e711 = local_4;
phi_6513_ = _e711;
phi_6511_ = (_e580 + 1i);
}
}
let _e717 = local_5;
phi_6516_ = _e717;
let _e720 = local_6;
phi_6514_ = _e720;
let _e723 = local_7;
phi_6512_ = _e723;
}
let _e611 = phi_6516_;
let _e613 = phi_6514_;
let _e615 = phi_6512_;
param_40 = vec3<f32>(0f, 1f, 0f);
param_41 = _e515;
param_42 = _e528;
let _e616 = (*rd_4);
param_43 = _e616;
param_44 = _e615;
param_45 = _e613;
param_46 = _e611;
under_f((&param_40), (&param_41), (&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
let _e617 = param_44;
let _e618 = param_45;
let _e619 = param_46;
let _e620 = oBall;
phi_6531_ = _e619;
phi_6519_ = _e618;
phi_6518_ = _e617;
if (_e620 > 0f) {
let _e622 = oBall;
param_47 = (_e467 * mix(1.16f, 1f, _e622));
param_48 = _e528;
let _e625 = (*rd_4);
param_49 = _e625;
param_50 = _e617;
param_51 = _e618;
param_52 = _e619;
inPost_f((&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
let _e626 = param_50;
let _e627 = param_51;
let _e628 = param_52;
phi_6531_ = _e628;
phi_6519_ = _e627;
phi_6518_ = _e626;
}
let _e630 = phi_6531_;
let _e632 = phi_6519_;
let _e634 = phi_6518_;
let _e637 = ((_e634 < _e632) && (_e632 > 0.0001f));
phi_3392_ = _e637;
if _e637 {
phi_3392_ = (_e634 < (_e512 + 0.001f));
}
let _e641 = phi_3392_;
if _e641 {
let _e643 = (*t);
(*t) = (_e643 + max(_e634, 0f));
(*n_5) = normalize((_e630 + vec3<f32>(0f, 0.000001f, 0f)));
return 1i;
}
}
let _e647 = (*t);
if (_e457 < (_e647 + _e512)) {
(*t) = _e457;
(*n_5) = vec3<f32>(0f, 1f, 0f);
return 2i;
}
let _e650 = (*glow);
phi_3418_ = _e650;
if _e650 {
let _e651 = (*lv_3);
phi_3418_ = (_e651 > 0.3f);
}
let _e654 = phi_3418_;
if _e654 {
let _e656 = (*hx)[2u];
let _e657 = (*H);
let _e659 = (*hx)[3u];
let _e661 = (*ro);
let _e662 = (vec3<f32>(_e656, _e657, _e659) - _e661);
let _e663 = (*rd_4);
let _e666 = (*rd_4);
let _e668 = (_e662 - (_e666 * max(dot(_e662, _e663), 0f)));
let _e669 = (*bx_3);
param_53 = _e669;
let _e670 = hueOf_f((&param_53));
let _e671 = (*lv_3);
let _e673 = (*lv_3);
let _e675 = dot(_e668, _e668);
let _e681 = gGlow;
gGlow = (_e681 + ((((_e670 * _e671) * _e673) * exp((_e675 * -5f))) * 0.07f));
}
let _e684 = (*t);
(*t) = (_e684 + (_e512 + 0.004f));
let _e686 = (*rd_4)[1u];
let _e687 = (_e686 > 0f);
phi_3477_ = _e687;
if _e687 {
let _e688 = (*ro)[1u];
let _e689 = (*rd_4)[1u];
let _e690 = (*t);
let _e693 = gTop;
phi_3477_ = ((_e688 + (_e689 * _e690)) > _e693);
}
let _e696 = phi_3477_;
if _e696 {
break;
}
continue;
} else {
break;
}
continuing {
phi_6510_ = (_e470 + 1i);
}
}
(*t) = 1000f;
return 0i;
}
fn ncColumns_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var fw: vec3<f32>;
var rd_5: vec3<f32>;
var n_6: vec3<f32>;
var hx_1: vec4<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: i32;
var param_57: bool;
var param_58: f32;
var param_59: vec3<f32>;
var param_60: vec4<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var pos: vec3<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: i32;
var param_72: bool;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: vec4<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var rr: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var phi_3771_: bool;
var phi_6544_: f32;
var phi_3840_: bool;
var phi_3846_: bool;
var phi_6545_: f32;
var phi_6546_: vec3<f32>;
var phi_6547_: vec3<f32>;
var phi_6548_: vec3<f32>;
var phi_6551_: vec3<f32>;
var phi_6549_: vec3<f32>;
var phi_6554_: vec3<f32>;
var phi_6552_: f32;
var phi_6555_: vec3<f32>;
var phi_6557_: vec3<f32>;
var phi_4305_: bool;
var phi_6579_: vec3<f32>;
var phi_6575_: f32;
var phi_6578_: vec3<f32>;
var phi_6559_: f32;
var phi_6577_: vec3<f32>;
var phi_6558_: f32;
var phi_6580_: vec3<f32>;
var phi_6581_: vec3<f32>;
let _e439 = given.uOwn[0i];
let _e440 = max(_e439, 0f);
let _e442 = max(-(_e439), 0f);
let _e443 = oTall;
let _e447 = oFlat;
let _e449 = oWide;
gTop = (mix((3.6f * (1f + (1.2f * _e443))), 1.1f, _e447) * (1f + (0.4f * _e449)));
let _e453 = gTop;
let _e454 = gTop;
let _e455 = oVale;
let _e458 = oRoof;
gTop = (max(_e453, mix(_e454, 4.9f, _e455)) + (0.5f * _e458));
let _e462 = given.uTravel;
let _e471 = given.uTime;
let _e473 = sin((_e471 * 0.07f));
ro_1 = vec3<f32>(((1.2f * sin((_e462 * 0.121f))) * (1f - (0.8f * _e440))), (6.2f + (0.4f * _e473)), (_e462 * 1.1f));
let _e477 = gTop;
let _e482 = ro_1[1u];
ro_1[1u] = (_e482 + (max((_e477 - 3.8f), -1.6f) * 0.75f));
let _e484 = oWide;
let _e487 = ro_1[1u];
ro_1[1u] = (_e487 * (1f + (1.1f * _e484)));
let _e489 = ro_1[1u];
ro_1[1u] = mix(_e489, (1.55f + (0.08f * _e473)), _e440);
let _e493 = ro_1[1u];
let _e494 = ro_1[1u];
ro_1[1u] = mix(_e493, ((_e494 * 1.5f) + 2f), _e442);
let _e506 = normalize(vec3<f32>((0.15f * sin((_e471 * 0.05f))), (-1f + (0.08f * sin((_e471 * 0.04f)))), 1f));
fw = _e506;
let _e508 = fw[0u];
let _e512 = normalize(mix(_e506, vec3<f32>(_e508, 0.02f, 1f), vec3(_e440)));
fw = _e512;
let _e513 = fw[0u];
let _e518 = normalize(mix(_e512, vec3<f32>((_e513 * 0.3f), -1f, 0.1f), vec3(_e442)));
fw = _e518;
let _e519 = ro_1;
gCam = (_e519.xz + vec2<f32>(0f, (5f * (1f - _e442))));
let _e526 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e518));
let _e532 = (*p_7)[0u];
let _e536 = (*p_7)[1u];
let _e539 = normalize((((_e518 * (0.85f + (0.5f * _e442))) + (_e526 * _e532)) + (cross(_e518, _e526) * _e536)));
rd_5 = _e539;
param_54 = _e519;
param_55 = _e539;
param_56 = 48i;
param_57 = true;
let _e540 = hexWalk_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
let _e541 = param_58;
let _e542 = param_59;
n_6 = _e542;
let _e543 = param_60;
hx_1 = _e543;
let _e544 = param_61;
let _e545 = param_62;
let _e546 = param_63;
let _e548 = rd_5[0u];
let _e550 = rd_5[2u];
param_64 = normalize(vec3<f32>(_e548, 0f, max(_e550, 0.05f)));
let _e554 = ncAir_f((&param_64));
if (_e540 == 0i) {
param_65 = _e539;
let _e556 = sky_f((&param_65));
phi_6577_ = _e556;
phi_6558_ = _e541;
} else {
let _e557 = ro_1;
let _e559 = (_e557 + (_e539 * _e541));
pos = _e559;
param_66 = _e546;
let _e560 = hueOf_f((&param_66));
let _e561 = _e559.xz;
let _e562 = _e543.zw;
let _e563 = (_e561 - _e562);
let _e564 = oThin;
let _e566 = (0.5f + (0.31f * _e564));
param_67 = _e562;
let _e567 = waveAt_f((&param_67));
param_68 = _e563;
let _e569 = hexDist_f((&param_68));
let _e573 = given.uOwn[4i];
let _e576 = (mix(_e569, length(_e563), smoothstep(0.6f, 1f, _e573)) / _e566);
let _e577 = (_e576 * 0.5f);
let _e578 = oDay;
if (_e578 > 0f) {
let _e580 = gGlow;
let _e582 = (dot(_e542, vec3<f32>(-0.66f, 0.62f, -0.42f)) > 0f);
phi_3771_ = _e582;
if _e582 {
param_69 = (_e559 + (_e542 * 0.006f));
param_70 = vec3<f32>(-0.6611912f, 0.621119f, -0.42075804f);
param_71 = 10i;
param_72 = false;
let _e585 = hexWalk_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
phi_3771_ = (_e585 == 1i);
}
let _e588 = phi_3771_;
gSun = select(1f, 0f, _e588);
gGlow = _e580;
}
let _e591 = given.uTone;
let _e593 = mix(vec3<f32>(1f, 0.25f, 0.05f), vec3<f32>(1f, 0.5f, 0.15f), vec3(_e591));
if (_e540 == 1i) {
let _e596 = n_6[1u];
phi_6544_ = smoothstep(0.3f, 0.45f, _e596);
} else {
phi_6544_ = 0f;
}
let _e599 = phi_6544_;
let _e601 = pos[1u];
let _e603 = max((_e544 - _e601), 0f);
param_79 = _e577;
param_80 = 0.485f;
param_81 = 0.035f;
param_82 = (_e541 * 0.004f);
let _e604 = line_f((&param_79), (&param_80), (&param_81), (&param_82));
let _e605 = (_e599 * _e604);
let _e607 = n_6[2u];
let _e610 = n_6[0u];
let _e615 = hx_1[2u];
let _e618 = pos[1u];
param_83 = vec2<f32>(((dot(_e563, vec2<f32>(-(_e607), _e610)) * 14f) + (_e615 * 3f)), (_e618 * 1.5f));
let _e621 = noise_f((&param_83));
let _e622 = (0.4f * _e621);
let _e623 = (0.6f + _e622);
let _e624 = oRoof;
let _e625 = (_e624 > 0f);
phi_3840_ = _e625;
if _e625 {
let _e627 = n_6[1u];
phi_3840_ = (_e627 > 0.3f);
}
let _e630 = phi_3840_;
phi_3846_ = _e630;
if _e630 {
let _e632 = n_6[1u];
phi_3846_ = (_e632 < 0.99f);
}
let _e635 = phi_3846_;
if _e635 {
phi_6545_ = (0.25f + (0.75f * clamp(dot(_e542, vec3<f32>(-0.66f, 0.62f, -0.42f)), 0f, 1f)));
} else {
phi_6545_ = 0f;
}
let _e641 = phi_6545_;
let _e642 = (_e540 == 2i);
if _e642 {
let _e646 = given.uLow;
param_84 = _e563;
let _e649 = hexDist_f((&param_84));
phi_6546_ = ((_e560 * 0.02f) + ((((_e593 * 0.6f) * (0.15f + _e646)) * exp((-3f * clamp((_e649 - _e566), 0f, 1f)))) * 0.4f));
} else {
let _e665 = given.uLevel;
let _e666 = (0.5f + _e665);
let _e668 = pos[1u];
let _e686 = (vec3<f32>(1f, 0.85f, 0.8f) * _e567);
let _e693 = pos[1u];
let _e699 = given.uLow;
let _e704 = oSea;
let _e707 = oSnow;
let _e710 = oLamp;
param_85 = (_e561 * 3f);
let _e728 = noise_f((&param_85));
phi_6546_ = mix(((((((vec3<f32>(0.1f, 0.17f, 0.4f) * (0.02f + (0.12f * clamp(dot(_e542.xz, vec2<f32>(-0.7556891f, -0.65493053f)), 0f, 1f)))) * _e623) * _e666) * clamp((0.3f + (_e668 * 0.5f)), 0f, 1f)) + ((((_e560 * (0.02f + ((1.1f * _e545) * _e545))) * (exp((_e603 * -6f)) + (0.25f * exp((_e603 * -1.2f))))) * _e623) + ((_e686 * exp((_e603 * -3f))) * 0.6f))) + ((((((_e593 * exp((_e693 * -4.5f))) * (0.3f + (2f * _e699))) * _e623) * (1f - _e704)) * (1f - _e707)) * (1f - _e710))), (((((_e560 * (0.06f + ((2.6f * _e545) * _e545))) + _e686) * _e605) + (((_e560 * _e545) * _e545) * (0.08f + ((_e576 * 0.65f) * _e577)))) + (((vec3<f32>(0.1f, 0.16f, 0.35f) * (0.012f + (0.03f * _e728))) * _e666) + (((_e560 * _e641) * _e641) * (0.08f + (0.9f * _e545))))), vec3(_e599));
}
let _e743 = phi_6546_;
let _e744 = oLamp;
phi_6548_ = _e743;
if (_e744 > 0f) {
if _e642 {
phi_6547_ = (_e560 * 0.08f);
} else {
phi_6547_ = (((((mix(_e560, (_e560 * _e560), vec3<f32>(0.7f, 0.7f, 0.7f)) * ((0.06f + (0.85f * _e545)) + _e567)) * mix((0.25f + (0.75f * exp((_e603 * -0.9f)))), (0.75f + (0.5f * exp((((_e576 * -0.5f) * _e577) * 12f)))), _e599)) * mix((_e622 + 0.8f), 1f, _e599)) * (1f - (0.5f * _e605))) * (0.75f + (0.35f * clamp(dot(_e542, -(_e539)), 0f, 1f))));
}
let _e779 = phi_6547_;
let _e780 = oLamp;
phi_6548_ = mix(_e743, _e779, vec3(_e780));
}
let _e784 = phi_6548_;
let _e785 = oDusk;
phi_6551_ = _e784;
if (_e785 > 0f) {
param_86 = reflect(_e539, _e542);
let _e788 = ncAir_f((&param_86));
phi_6551_ = (_e784 + ((_e788 * 0.5f) * pow((1f - clamp(dot(_e542, -(_e539)), 0f, 1f)), 4f)));
}
let _e798 = phi_6551_;
let _e799 = oDay;
phi_6554_ = _e798;
if (_e799 > 0f) {
param_87 = _e546;
let _e801 = ncStone_f((&param_87));
phi_6549_ = (_e801 * (0.75f + (0.5f * _e545)));
if _e642 {
let _e807 = given.uKind[0i];
phi_6549_ = ((_e807 * _e807) * 0.6f);
}
let _e811 = phi_6549_;
param_88 = (_e561 * 11f);
let _e815 = noise_f((&param_88));
let _e819 = pos[1u];
let _e826 = (_e811 * (mix((0.65f + (0.5f * _e623)), (0.9f + (0.2f * _e815)), _e599) * (0.4f + (0.6f * smoothstep(-0.2f, 1.6f, (_e819 + (0.9f * _e599)))))));
param_89 = _e826;
param_90 = _e542;
let _e827 = ncMatt_f((&param_89), (&param_90));
let _e831 = oLamp;
param_91 = _e542;
param_92 = _e560;
param_93 = _e545;
param_94 = (_e605 * 3f);
let _e837 = ncInk_f((&param_91), (&param_92), (&param_93), (&param_94));
let _e838 = oLine;
let _e844 = oDay;
phi_6554_ = mix(_e798, (mix(((_e827 * (1f + (0.25f * _e605))) + ((_e826 * _e831) * (0.4f + _e545))), _e837, vec3(_e838)) + ((vec3<f32>(1f, 0.85f, 0.8f) * _e567) * 0.3f)), vec3(_e844));
}
let _e848 = phi_6554_;
let _e849 = oLine;
let _e851 = oDay;
phi_6555_ = _e848;
if ((_e849 > 0f) && (_e851 < 1f)) {
let _e855 = n_6[1u];
if (_e855 < 0.3f) {
let _e861 = oBall;
phi_6552_ = (smoothstep(0.4f, 0.1f, abs(dot(_e542, -(_e539)))) * _e861);
} else {
phi_6552_ = 0f;
}
let _e864 = phi_6552_;
let _e877 = oDay;
let _e880 = oLine;
phi_6555_ = mix(_e848, mix((((_e560 * ((_e605 * (0.45f + (1.4f * _e545))) + (_e864 * 0.3f))) + ((_e560 * _e560) * 0.015f)) + ((vec3<f32>(1f, 0.85f, 0.8f) * _e567) * _e605)), _e848, vec3(_e877)), vec3(_e880));
}
let _e884 = phi_6555_;
let _e885 = oSnow;
phi_6557_ = _e884;
if (_e885 > 0f) {
param_95 = _e542;
param_96 = _e560;
param_97 = _e545;
param_98 = _e561;
let _e887 = ncSnow_f((&param_95), (&param_96), (&param_97), (&param_98));
let _e894 = oSnow;
phi_6557_ = mix(_e884, ((_e887 * (1f + (0.25f * _e605))) + ((vec3<f32>(1f, 0.85f, 0.8f) * _e567) * 0.3f)), vec3(((_e894 * 0.94f) * select(_e599, 1f, _e642))));
}
let _e901 = phi_6557_;
let _e902 = oSea;
phi_6578_ = _e901;
phi_6559_ = _e541;
if (_e902 > 0f) {
let _e904 = oSea;
let _e906 = oFlat;
let _e909 = (((1.5f * _e904) * mix(1f, 0.35f, _e906)) - 0.05f);
let _e910 = pos[1u];
let _e911 = (_e909 - _e910);
let _e912 = (_e911 > 0f);
phi_4305_ = _e912;
if _e912 {
let _e914 = rd_5[1u];
phi_4305_ = (_e914 < -0.01f);
}
let _e917 = phi_4305_;
phi_6579_ = _e901;
phi_6575_ = _e541;
if _e917 {
let _e918 = ro_1;
let _e919 = ro_1[1u];
let _e922 = rd_5[1u];
let _e925 = (_e918 + (_e539 * ((_e909 - _e919) / _e922)));
let _e927 = length((_e559 - _e925));
let _e930 = given.uKind[0i];
let _e931 = (_e930 * _e930);
let _e932 = _e925.xz;
param_99 = ((_e932 * 3f) + vec2<f32>((_e471 * 0.25f), 0f));
let _e937 = noise_f((&param_99));
let _e939 = (_e471 * 0.2f);
param_100 = ((_e932 * 7f) - vec2<f32>(0f, _e939));
let _e942 = noise_f((&param_100));
let _e943 = (_e937 * _e942);
param_101 = ((_e932 * 5f) + vec2(_e939));
let _e949 = noise_f((&param_101));
rr = reflect(_e539, normalize(vec3<f32>((0.2f * (_e943 - 0.25f)), 1f, (0.25f * (_e949 - 0.5f)))));
let _e956 = rr[1u];
rr[1u] = abs(_e956);
let _e961 = oDay;
let _e965 = given.uLevel;
let _e966 = (0.5f * _e965);
let _e969 = rr;
param_102 = _e969;
let _e970 = ncAir_f((&param_102));
let _e971 = rr;
param_103 = _e971;
let _e972 = sky_f((&param_103));
let _e973 = oDay;
let _e977 = rd_5[1u];
let _e990 = oSea;
let _e1004 = oDay;
param_104 = ((_e932 * 6f) + vec2((0.1f * _e471)));
let _e1016 = noise_f((&param_104));
phi_6579_ = (mix((((_e931 * (0.1f + (0.5f * _e943))) * ((0.35f + (0.9f * _e961)) + _e966)) + ((_e970 + (_e972 * (1f - _e973))) * (0.06f + (0.8f * pow((1f - clamp(-(_e977), 0f, 1f)), 4f))))), (_e901 * mix(vec3<f32>(1f, 1f, 1f), (_e931 + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3<f32>(0.7f, 0.7f, 0.7f))), vec3(exp((-(_e927) * (1.1f + (0.8f * _e990)))))) + ((((vec3<f32>(0.8f, 0.88f, 0.9f) * ((0.25f + (0.9f * _e1004)) + _e966)) * 0.4f) * clamp(((exp((_e911 * -9f)) * _e599) + exp((_e927 * -14f))), 0f, 1f)) * (0.3f + (0.7f * smoothstep(0.3f, 0.7f, _e1016)))));
phi_6575_ = (_e541 - _e927);
}
let _e1024 = phi_6579_;
let _e1026 = phi_6575_;
phi_6578_ = _e1024;
phi_6559_ = _e1026;
}
let _e1028 = phi_6578_;
let _e1030 = phi_6559_;
phi_6577_ = _e1028;
phi_6558_ = _e1030;
}
let _e1032 = phi_6577_;
let _e1034 = phi_6558_;
let _e1037 = oWide;
let _e1042 = oDay;
phi_6580_ = _e1032;
if (_e540 != 0i) {
let _e1048 = oDusk;
phi_6580_ = mix((_e554 * mix(1f, 0.8f, _e1048)), _e1032, vec3(exp(((_e1034 * -0.07f) / (((1f + (0.8f * _e1037)) + (0.6f * _e442)) + (2.5f * _e1042))))));
}
let _e1054 = phi_6580_;
let _e1055 = gGlow;
let _e1056 = oDay;
let _e1059 = oLine;
let _e1062 = (_e1054 + ((_e1055 * (1f - _e1056)) * (1f - _e1059)));
let _e1063 = oSnow;
phi_6581_ = _e1062;
if (_e1063 > 0f) {
let _e1065 = oSnow;
let _e1066 = (*p_7);
param_105 = _e1066;
let _e1067 = ncFlakes_f((&param_105));
let _e1069 = oDay;
let _e1073 = given.uLevel;
phi_6581_ = (_e1062 + vec3(((_e1065 * _e1067) * ((0.1f + (0.35f * _e1069)) + (0.2f * _e1073)))));
}
let _e1080 = phi_6581_;
param_106 = _e1080;
let _e1081 = screenOf_f((&param_106));
return _e1081;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e377 = (*a);
let _e378 = cos(_e377);
let _e379 = (*a);
let _e380 = sin(_e379);
return mat2x2<f32>(vec2<f32>(_e378, -(_e380)), vec2<f32>(_e380, _e378));
}
fn fbm_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var param_107: vec2<f32>;
var param_108: f32;
var phi_6423_: f32;
var phi_6422_: f32;
var phi_6421_: i32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
phi_6423_ = 0.5f;
phi_6422_ = 0f;
phi_6421_ = 0i;
loop {
let _e380 = phi_6423_;
let _e382 = phi_6422_;
let _e384 = phi_6421_;
local_8 = _e382;
if (_e384 < 5i) {
let _e386 = (*p_8);
param_107 = _e386;
let _e387 = noise_f((&param_107));
param_108 = 0.5f;
let _e390 = rot_f((&param_108));
let _e391 = (*p_8);
(*p_8) = (((_e390 * _e391) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_9 = (_e380 * 0.5f);
local_10 = (_e382 + (_e380 * _e387));
continue;
} else {
break;
}
continuing {
let _e401 = local_9;
phi_6423_ = _e401;
let _e404 = local_10;
phi_6422_ = _e404;
phi_6421_ = (_e384 + 1i);
}
}
let _e398 = local_8;
return _e398;
}
fn ncMist_f(ro_2: ptr<function, vec3<f32>>, rd_6: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, thick: ptr<function, f32>) -> f32 {
var param_109: vec2<f32>;
var phi_6466_: f32;
var phi_6468_: f32;
let _e382 = given.uLow;
let _e386 = (*ro_2)[1u];
let _e388 = min((0.45f + (0.1f * _e382)), (_e386 - 0.14f));
let _e390 = (*rd_6)[1u];
if (_e390 < -0.01f) {
let _e392 = (*ro_2)[1u];
let _e394 = (*rd_6)[1u];
phi_6466_ = ((_e388 - _e392) / _e394);
} else {
phi_6466_ = 40f;
}
let _e397 = phi_6466_;
let _e398 = (*ro_2);
let _e399 = (*rd_6);
let _e400 = (*t_1);
let _e407 = given.uTime;
param_109 = (((_e398 + (_e399 * clamp(_e397, 0f, _e400))).xz * 0.55f) + vec2<f32>((_e407 * 0.03f), 0f));
let _e411 = fbm_f((&param_109));
let _e414 = (_e388 + (0.35f * (_e411 - 0.5f)));
let _e415 = (*rd_6)[1u];
let _e416 = (7f * _e415);
let _e417 = (*ro_2)[1u];
let _e421 = exp((-7f * max((_e417 - _e414), -1f)));
let _e422 = (*ro_2)[1u];
let _e423 = (*rd_6)[1u];
let _e424 = (*t_1);
let _e431 = (*thick);
if (abs(_e416) > 0.001f) {
phi_6468_ = max(((_e421 - exp((-7f * max(((_e422 + (_e423 * _e424)) - _e414), -1f)))) / _e416), 0f);
} else {
let _e438 = (*t_1);
phi_6468_ = (_e421 * _e438);
}
let _e441 = phi_6468_;
let _e443 = (*t_1);
return exp((-(_e431) * ((1.6f * _e441) + (0.02f * _e443))));
}
fn plot_f(id_1: ptr<function, vec2<f32>>) {
var h_3: vec2<f32>;
var param_110: vec2<f32>;
let _e379 = gForm;
if !(_e379) {
return;
}
let _e381 = oWide;
let _e384 = oThin;
HALF = ((0.31f + (0.185f * _e381)) + (0.2f * _e384));
let _e387 = (*id_1);
param_110 = (_e387 + vec2<f32>(9.7f, 9.7f));
let _e389 = hash22_f((&param_110));
h_3 = _e389;
let _e391 = h_3[0u];
let _e394 = oFew;
let _e395 = oRoof;
let _e399 = HALF;
HALF = (_e399 * mix(1f, (0.75f + (0.6f * _e391)), max(_e394, (0.4f * _e395))));
let _e401 = HALF;
HALF = min(_e401, 0.497f);
let _e406 = HALF;
let _e410 = oFew;
gOff = ((((_e389.yx - vec2<f32>(0.5f, 0.5f)) * 2f) * (0.49f - min(_e406, 0.49f))) * _e410);
return;
}
fn heightOf_f(id_2: ptr<function, vec2<f32>>, lv_4: ptr<function, f32>, bx_4: ptr<function, f32>) -> f32 {
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var phi_6427_: f32;
var phi_6426_: f32;
let _e386 = (*id_2)[0u];
param_111 = _e386;
let _e387 = bandOf_f((&param_111));
(*bx_4) = _e387;
let _e388 = (*bx_4);
param_112 = _e388;
let _e389 = band_f((&param_112));
(*lv_4) = _e389;
let _e390 = (*id_2);
param_113 = ((_e390 * 0.73f) + vec2<f32>(5.1f, 5.1f));
let _e393 = hash21_f((&param_113));
let _e396 = (*lv_4);
let _e402 = given.uEnergy;
let _e406 = ((0.1f + (0.3f * _e393)) + ((_e396 * (0.6f + ((2.5f * _e393) * _e393))) * (0.55f + (0.6f * _e402))));
let _e407 = gForm;
phi_6427_ = _e406;
if _e407 {
let _e408 = oTall;
let _e414 = (*lv_4);
let _e417 = oFlat;
let _e419 = gPitch;
let _e422 = (*id_2);
param_114 = _e422;
param_115 = _e393;
let _e423 = left_f((&param_114), (&param_115));
let _e424 = oFew;
let _e428 = ((mix((_e406 * (1f + (1.3f * _e408))), ((0.22f + (0.24f * _e393)) + (0.3f * _e414)), _e417) + (0.2f * _e419)) * (_e423 * (1f + (0.5f * _e424))));
let _e429 = (*id_2)[0u];
let _e438 = (*id_2)[1u];
let _e440 = (*id_2)[0u];
param_116 = vec2<f32>((_e438 * 0.17f), (sign((_e440 + 0.5f)) * 7f));
let _e445 = noise_f((&param_116));
let _e450 = oVale;
phi_6427_ = mix(_e428, ((0.3f * _e428) + (min((max((abs((_e429 + 0.5f)) - 1f), 0f) * 0.38f), 3.1f) * (0.35f + (0.85f * _e445)))), _e450);
}
let _e453 = phi_6427_;
let _e454 = (*id_2)[0u];
phi_6426_ = _e453;
if (abs((_e454 + 0.5f)) < 1f) {
(*lv_4) = 0f;
phi_6426_ = 0f;
}
let _e459 = phi_6426_;
return _e459;
}
fn tower_f(pos_1: ptr<function, vec3<f32>>, n_7: ptr<function, vec3<f32>>, rd_7: ptr<function, vec3<f32>>, id_3: ptr<function, vec2<f32>>, H_1: ptr<function, f32>, t_2: ptr<function, f32>) -> vec3<f32> {
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var q_2: vec3<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var ax: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: vec2<f32>;
var w_1: vec2<f32>;
var wid: vec2<f32>;
var f_1: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: f32;
var phi_6471_: vec3<f32>;
var phi_1949_: bool;
var phi_6496_: vec2<f32>;
var phi_6497_: f32;
var phi_6498_: vec3<f32>;
var phi_6499_: vec3<f32>;
var phi_6500_: vec3<f32>;
var phi_6502_: vec3<f32>;
var phi_6472_: f32;
var phi_2223_: bool;
var phi_6479_: f32;
var phi_6478_: f32;
var phi_6474_: vec2<f32>;
var phi_6475_: vec3<f32>;
var phi_6491_: f32;
var phi_6486_: f32;
var phi_6480_: f32;
var phi_6492_: vec3<f32>;
var phi_6495_: vec3<f32>;
var phi_6503_: vec3<f32>;
var phi_6501_: vec3<f32>;
let _e440 = (*id_3);
param_117 = _e440;
let _e441 = heightOf_f((&param_117), (&param_118), (&param_119));
let _e442 = param_118;
let _e443 = param_119;
param_120 = _e443;
let _e444 = hueOf_f((&param_120));
let _e445 = (*id_3);
param_121 = _e445;
plot_f((&param_121));
let _e447 = (*pos_1)[0u];
let _e449 = (*id_3)[0u];
let _e453 = gOff[0u];
let _e456 = (*pos_1)[1u];
let _e458 = (*pos_1)[2u];
let _e460 = (*id_3)[1u];
let _e464 = gOff[1u];
q_2 = vec3<f32>((((_e447 - _e449) - 0.5f) - _e453), _e456, (((_e458 - _e460) - 0.5f) - _e464));
let _e467 = (*id_3);
param_122 = (_e467 + vec2<f32>(0.5f, 0.5f));
let _e469 = waveAt_f((&param_122));
let _e470 = (*t_2);
let _e471 = (_e470 * 0.006f);
let _e472 = oDay;
if (_e472 > 0f) {
param_123 = _e443;
let _e474 = ncStone_f((&param_123));
phi_6471_ = (_e474 * (0.75f + (0.5f * _e442)));
} else {
phi_6471_ = vec3<f32>(0f, 0f, 0f);
}
let _e479 = phi_6471_;
let _e481 = (*n_7)[1u];
if (_e481 > 0.5f) {
let _e483 = oBall;
let _e484 = (_e483 > 0f);
phi_1949_ = _e484;
if !(_e484) {
let _e486 = (*n_7)[1u];
phi_1949_ = (_e486 < 0.999f);
}
let _e489 = phi_1949_;
if _e489 {
let _e490 = (*id_3);
param_124 = (_e490 + vec2<f32>(2.2f, 2.2f));
let _e492 = hash21_f((&param_124));
if (_e492 < 0.5f) {
let _e495 = q_2[0u];
let _e497 = q_2[2u];
phi_6496_ = vec2<f32>(_e495, _e497);
} else {
let _e500 = q_2[2u];
let _e502 = q_2[0u];
phi_6496_ = vec2<f32>(_e500, _e502);
}
let _e505 = phi_6496_;
ax = _e505;
let _e506 = (*n_7)[1u];
if (_e506 < 0.999f) {
let _e509 = ax[0u];
let _e512 = ax[1u];
let _e515 = HALF;
let _e516 = ax[0u];
let _e518 = HALF;
phi_6497_ = max(max(abs(_e509), abs(_e512)), (_e515 * (1f - (abs(_e516) / _e518))));
} else {
let _e524 = q_2[0u];
let _e527 = q_2[2u];
let _e530 = q_2;
let _e535 = given.uOwn[4i];
phi_6497_ = mix(max(abs(_e524), abs(_e527)), length(_e530.xz), smoothstep(0.75f, 0.95f, _e535));
}
let _e539 = phi_6497_;
q_2[0u] = _e539;
q_2[2u] = 0f;
}
let _e543 = q_2[0u];
let _e546 = q_2[2u];
let _e549 = oLine;
param_125 = max(abs(_e543), abs(_e546));
let _e552 = HALF;
param_126 = _e552;
param_127 = (0.018f + (0.008f * _e549));
param_128 = _e471;
let _e553 = line_f((&param_125), (&param_126), (&param_127), (&param_128));
let _e558 = (vec3<f32>(1f, 0.85f, 0.8f) * _e469);
let _e560 = q_2[0u];
let _e562 = q_2[2u];
param_129 = max(abs(_e560), abs(_e562));
let _e565 = HALF;
param_130 = _e565;
param_131 = 0.018f;
param_132 = _e471;
let _e566 = line_f((&param_129), (&param_130), (&param_131), (&param_132));
let _e568 = ((((_e444 * (0.1f + ((2f * _e442) * _e442))) + _e558) * _e566) + vec3<f32>(0.0015f, 0.0024f, 0.0048f));
let _e569 = oLamp;
phi_6498_ = _e568;
if (_e569 > 0f) {
let _e571 = oLamp;
phi_6498_ = (_e568 + (((_e444 * _e571) * _e444) * (0.02f + (0.3f * _e442))));
}
let _e579 = phi_6498_;
let _e580 = oDay;
phi_6499_ = _e579;
if (_e580 > 0f) {
let _e585 = given.uKind[2i];
let _e588 = (*n_7)[1u];
param_133 = mix((_e479 * vec3<f32>(0.86f, 0.84f, 0.84f)), ((_e585 * _e585) * vec3<f32>(0.9f, 0.85f, 0.8f)), vec3(smoothstep(0.99f, 0.9f, _e588)));
let _e592 = (*n_7);
param_134 = _e592;
let _e593 = ncMatt_f((&param_133), (&param_134));
let _e598 = (*n_7);
param_135 = _e598;
param_136 = _e444;
param_137 = _e442;
param_138 = (_e553 * 3f);
let _e599 = ncInk_f((&param_135), (&param_136), (&param_137), (&param_138));
let _e600 = oLine;
let _e605 = oDay;
phi_6499_ = mix(_e579, (mix((_e593 * (1f - (0.2f * _e553))), _e599, vec3(_e600)) + (_e558 * 0.5f)), vec3(_e605));
}
let _e609 = phi_6499_;
let _e610 = oSnow;
phi_6500_ = _e609;
if (_e610 > 0f) {
let _e612 = (*n_7);
param_139 = _e612;
param_140 = _e444;
param_141 = _e442;
let _e613 = (*pos_1);
param_142 = _e613.xz;
let _e615 = ncSnow_f((&param_139), (&param_140), (&param_141), (&param_142));
let _e618 = oSnow;
phi_6500_ = mix(_e609, (_e615 + (_e558 * 0.4f)), vec3((_e618 * 0.94f)));
}
let _e623 = phi_6500_;
let _e624 = oLine;
let _e626 = oDay;
phi_6502_ = _e623;
if ((_e624 > 0f) && (_e626 < 1f)) {
let _e629 = oDay;
let _e631 = oLine;
phi_6502_ = (_e623 + (((_e444 * ((1f - _e629) * _e631)) * _e553) * (0.35f + (0.6f * _e442))));
}
let _e640 = phi_6502_;
phi_6501_ = _e640;
} else {
let _e642 = (*n_7)[0u];
if (abs(_e642) > 0.5f) {
let _e646 = q_2[2u];
phi_6472_ = _e646;
} else {
let _e648 = q_2[0u];
phi_6472_ = _e648;
}
let _e650 = phi_6472_;
let _e651 = HALF;
let _e656 = (*pos_1)[1u];
w_1 = vec2<f32>(((((_e650 / _e651) * 0.5f) + 0.5f) * 6f), (_e656 * 13f));
let _e659 = gForm;
phi_2223_ = _e659;
if _e659 {
let _e660 = (*n_7)[0u];
let _e662 = (*n_7)[2u];
phi_2223_ = (abs((_e660 * _e662)) > 0.00001f);
}
let _e667 = phi_2223_;
let _e668 = gForm;
phi_6478_ = _e650;
if _e668 {
let _e669 = oFlat;
let _e671 = (6f - (2.6f * _e669));
let _e672 = oFlat;
let _e676 = w_1[1u];
w_1[1u] = (_e676 * (1f - (0.42f * _e672)));
let _e678 = HALF;
let _e682 = HALF;
w_1[0u] = ((((_e650 / _e678) * 0.5f) + 0.5f) * max(floor((((_e671 * _e682) * 3.2258065f) + 0.5f)), 2f));
phi_6479_ = _e650;
if _e667 {
let _e690 = (*n_7)[0u];
let _e692 = (*n_7)[2u];
let _e697 = HALF;
w_1[0u] = (((atan2(_e690, _e692) * 0.15915494f) + 0.5f) * max(floor(((((3f * _e671) * _e697) * 3.2258065f) + 0.5f)), 6f));
phi_6479_ = 0f;
}
let _e705 = phi_6479_;
phi_6478_ = _e705;
}
let _e707 = phi_6478_;
let _e708 = w_1;
let _e709 = floor(_e708);
wid = _e709;
f_1 = abs((fract(_e708) - vec2<f32>(0.5f, 0.5f)));
let _e713 = (_e470 * 0.024f);
let _e717 = f_1[0u];
let _e719 = (_e470 * 0.048f);
let _e723 = f_1[1u];
let _e725 = (smoothstep((0.32f + _e713), (0.32f - _e713), _e717) * smoothstep((0.26f + _e719), (0.26f - _e719), _e723));
let _e726 = (*id_3);
if _e667 {
phi_6474_ = vec2<f32>(0f, 0f);
} else {
let _e729 = (*n_7);
phi_6474_ = (_e729.xz * 3.1f);
}
let _e733 = phi_6474_;
param_143 = ((_e709 + (_e726 * 7.3f)) + _e733);
let _e735 = hash21_f((&param_143));
let _e737 = wid[1u];
let _e738 = (*id_3)[0u];
let _e740 = (*id_3)[1u];
param_144 = vec2<f32>(_e737, ((_e738 * 3f) + _e740));
let _e743 = hash21_f((&param_144));
let _e752 = smoothstep(0f, 0.07f, ((((0.06f + (0.55f * _e442)) + _e469) + ((0.6f * step(0.82f, _e743)) * _e442)) - _e735));
let _e754 = fract((_e735 * 13.3f));
if (_e754 < 0.5f) {
phi_6475_ = vec3<f32>(1f, 0.62f, 0.3f);
} else {
phi_6475_ = select(_e444, vec3<f32>(0.6f, 0.8f, 1f), vec3((_e754 < 0.75f)));
}
let _e760 = phi_6475_;
let _e771 = ((mix(_e760, _e444, vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.08f + (0.45f * _e442)) + (0.8f * _e469))) * (0.35f + (0.65f * fract((_e735 * 7.7f)))));
let _e773 = ((_e771 * _e725) * _e752);
let _e774 = (*pos_1)[1u];
let _e775 = (*H_1);
let _e779 = (*pos_1)[1u];
let _e782 = (*pos_1)[1u];
param_145 = _e782;
let _e783 = (*H_1);
param_146 = _e783;
param_147 = 0.018f;
param_148 = _e471;
let _e784 = line_f((&param_145), (&param_146), (&param_147), (&param_148));
let _e785 = abs(_e707);
param_149 = _e785;
let _e786 = HALF;
param_150 = _e786;
param_151 = 0.012f;
param_152 = _e471;
let _e787 = line_f((&param_149), (&param_150), (&param_151), (&param_152));
let _e798 = (vec3<f32>(1f, 0.85f, 0.8f) * _e469);
let _e803 = (*n_7);
let _e804 = (*rd_7);
let _e812 = ((((_e773 * step(_e774, (_e775 - 0.06f))) * step(0.06f, _e779)) + ((_e444 * ((_e784 * (0.12f + ((2.2f * _e442) * _e442))) + (_e787 * (0.02f + ((0.5f * _e442) * _e442))))) + (_e798 * (_e784 + _e787)))) + ((vec3<f32>(0.08f, 0.14f, 0.3f) * pow((1f - clamp(dot(_e803, -(_e804)), 0f, 1f)), 3f)) * 0.06f));
let _e813 = oLine;
phi_6491_ = _e787;
phi_6486_ = _e784;
if (_e813 > 0f) {
let _e815 = oLine;
let _e818 = (*pos_1)[1u];
param_153 = _e818;
let _e819 = (*H_1);
param_154 = _e819;
param_155 = (0.018f + (0.008f * _e815));
param_156 = _e471;
let _e820 = line_f((&param_153), (&param_154), (&param_155), (&param_156));
let _e821 = oLine;
param_157 = _e785;
let _e824 = HALF;
param_158 = _e824;
param_159 = (0.012f + (0.006f * _e821));
param_160 = _e471;
let _e825 = line_f((&param_157), (&param_158), (&param_159), (&param_160));
phi_6491_ = _e825;
phi_6486_ = _e820;
}
let _e827 = phi_6491_;
let _e829 = phi_6486_;
if _e667 {
let _e831 = (*n_7);
let _e833 = (*rd_7)[0u];
let _e835 = (*rd_7)[2u];
phi_6480_ = smoothstep((0.35f + _e713), 0.1f, abs(dot(_e831, -(normalize(vec3<f32>(_e833, 0.00001f, _e835))))));
} else {
phi_6480_ = 0f;
}
let _e843 = phi_6480_;
let _e844 = oLamp;
phi_6492_ = _e812;
if (_e844 > 0f) {
let _e847 = f_1[0u];
let _e854 = (*pos_1)[1u];
let _e878 = (*pos_1)[1u];
let _e879 = (*H_1);
let _e891 = (*id_3)[0u];
let _e893 = (*pos_1)[1u];
let _e895 = (*id_3)[1u];
param_161 = vec2<f32>(((_e707 * 9f) + _e891), ((_e893 * 7f) + _e895));
let _e898 = noise_f((&param_161));
let _e908 = oLamp;
phi_6492_ = mix(_e812, ((((((mix(_e444, (_e444 * _e444), vec3<f32>(0.6f, 0.6f, 0.6f)) * ((0.12f + (1.5f * _e442)) + _e469)) * (0.22f + (0.78f * smoothstep(0.2f, 0.9f, ((_e735 + (0.4f * _e442)) + (0.6f * _e469)))))) * (0.3f + (0.7f * exp(-(pow((((_e878 / max(_e879, 0.05f)) - 0.35f) * 1.9f), 2f)))))) * (0.8f + (0.4f * _e898))) * (1f - (0.75f * max((smoothstep((0.42f - _e713), 0.5f, _e847) * exp((_e470 * -0.084f))), (smoothstep((0.42f - _e719), 0.5f, abs((fract((_e854 * 6.5f)) - 0.5f))) * exp((_e470 * -0.120000005f))))))) + ((_e444 * _e829) * _e442)), vec3(_e908));
}
let _e912 = phi_6492_;
let _e913 = oDay;
phi_6495_ = _e912;
if (_e913 > 0f) {
let _e915 = (*pos_1)[1u];
let _e916 = (*H_1);
let _e920 = (*pos_1)[1u];
let _e922 = ((_e725 * step(_e915, (_e916 - 0.06f))) * step(0.06f, _e920));
param_162 = _e479;
let _e923 = (*n_7);
param_163 = _e923;
let _e924 = ncMatt_f((&param_162), (&param_163));
let _e926 = (*pos_1)[1u];
param_164 = vec2<f32>((_e707 * 30f), (_e926 * 6f));
let _e929 = noise_f((&param_164));
let _e933 = (*pos_1)[1u];
let _e940 = (*rd_7);
let _e941 = (*n_7);
param_165 = reflect(_e940, _e941);
let _e943 = ncAir_f((&param_165));
let _e947 = oLamp;
let _e955 = oLamp;
let _e958 = oLamp;
let _e970 = (*n_7);
param_166 = _e970;
param_167 = _e444;
param_168 = _e442;
param_169 = ((max(max(_e829, _e827), _e843) * 3f) + ((0.35f * _e922) * _e752));
let _e971 = ncInk_f((&param_166), (&param_167), (&param_168), (&param_169));
let _e972 = oLine;
let _e980 = oDay;
phi_6495_ = mix(_e912, (mix((mix(((_e924 * (0.92f + (0.16f * _e929))) * (0.7f + (0.3f * smoothstep(0f, 0.5f, _e933)))), ((vec3<f32>(0.05f, 0.06f, 0.07f) + (_e479 * 0.2f)) + (_e943 * 0.12f)), vec3(((_e922 * 0.82f) * (1f - _e947)))) + (((((_e771 * _e922) * _e752) * 1.3f) * (1f - _e955)) + (((_e479 * _e958) * _e442) * 0.8f))), _e971, vec3(_e972)) + ((_e798 * ((0.25f + _e829) + _e827)) * 0.5f)), vec3(_e980));
}
let _e984 = phi_6495_;
let _e985 = oLine;
let _e987 = oDay;
phi_6503_ = _e984;
if ((_e985 > 0f) && (_e987 < 1f)) {
let _e999 = (*pos_1)[1u];
let _e1000 = (*H_1);
let _e1009 = oDay;
let _e1012 = oLine;
phi_6503_ = mix(_e984, mix((((((_e444 * (max(_e829, _e843) + _e827)) * (0.4f + (1.1f * _e442))) + ((_e444 * _e444) * 0.02f)) + ((_e773 * step(_e999, (_e1000 - 0.06f))) * 0.06f)) + (_e798 * (_e829 + _e827))), _e984, vec3(_e1009)), vec3(_e1012));
}
let _e1016 = phi_6503_;
phi_6501_ = _e1016;
}
let _e1018 = phi_6501_;
return _e1018;
}
fn walk_f(ro_3: ptr<function, vec3<f32>>, rd_8: ptr<function, vec3<f32>>, most_1: ptr<function, i32>, t_3: ptr<function, f32>, n_8: ptr<function, vec3<f32>>, id_4: ptr<function, vec2<f32>>, H_2: ptr<function, f32>) -> i32 {
var cell: vec2<f32>;
var sg: vec2<f32>;
var inv: vec2<f32>;
var next: vec2<f32>;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: f32;
var c_7: vec3<f32>;
var hs: vec3<f32>;
var t1_1: vec3<f32>;
var t2_1: vec3<f32>;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec2<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var phi_6428_: f32;
var phi_6432_: f32;
var phi_6429_: i32;
var phi_1096_: bool;
var phi_1115_: bool;
var phi_6435_: vec3<f32>;
var phi_6434_: f32;
var phi_6433_: f32;
var phi_6458_: vec3<f32>;
var phi_6443_: f32;
var phi_6437_: f32;
var phi_6438_: f32;
var phi_6457_: vec3<f32>;
var phi_6442_: f32;
var phi_6436_: f32;
var phi_6462_: vec3<f32>;
var phi_1347_: bool;
var local_11: f32;
let _e417 = (*ro_3);
let _e419 = floor(_e417.xz);
cell = _e419;
let _e420 = (*rd_8);
let _e422 = sign(_e420.xz);
sg = _e422;
let _e423 = (*rd_8);
let _e427 = (vec2<f32>(1f, 1f) / max(abs(_e423.xz), vec2<f32>(0.00001f, 0.00001f)));
inv = _e427;
let _e430 = (*ro_3);
next = ((((_e419 + max(_e422, vec2<f32>(0f, 0f))) - _e430.xz) * _e422) * _e427);
let _e436 = (*rd_8)[1u];
if (_e436 < 0f) {
let _e439 = (*ro_3)[1u];
let _e441 = (*rd_8)[1u];
phi_6428_ = (-(_e439) / _e441);
} else {
phi_6428_ = 1000000000f;
}
let _e444 = phi_6428_;
let _e445 = (*rd_8);
let _e449 = (*rd_8);
let _e453 = ((vec3<f32>(1f, 1f, 1f) / (abs(_e445) + vec3<f32>(0.00001f, 0.00001f, 0.00001f))) * ((step(vec3<f32>(0f, 0f, 0f), _e449) * 2f) - vec3<f32>(1f, 1f, 1f)));
phi_6432_ = 0f;
phi_6429_ = 0i;
loop {
let _e455 = phi_6432_;
let _e457 = phi_6429_;
if (_e457 < 46i) {
let _e459 = (*most_1);
if (_e457 >= _e459) {
break;
}
let _e461 = cell;
param_170 = _e461;
let _e462 = heightOf_f((&param_170), (&param_171), (&param_172));
let _e463 = param_171;
let _e464 = param_172;
(*H_2) = _e462;
let _e466 = cell[0u];
let _e468 = (*H_2);
let _e471 = cell[1u];
let _e473 = vec3<f32>((_e466 + 0.5f), (_e468 * 0.5f), (_e471 + 0.5f));
c_7 = _e473;
let _e474 = HALF;
let _e475 = (*H_2);
let _e477 = HALF;
let _e478 = vec3<f32>(_e474, (_e475 * 0.5f), _e477);
hs = _e478;
let _e479 = (*ro_3);
let _e481 = ((_e473 - _e479) * _e453);
let _e482 = abs(_e453);
let _e483 = (_e478 * _e482);
t1_1 = (_e481 - _e483);
t2_1 = (_e481 + _e483);
let _e487 = t1_1[0u];
let _e489 = t1_1[1u];
let _e492 = t1_1[2u];
let _e495 = t2_1[0u];
let _e497 = t2_1[1u];
let _e500 = t2_1[2u];
if (_e463 > 0.25f) {
let _e504 = c_7[0u];
let _e505 = (*H_2);
let _e507 = c_7[2u];
let _e509 = (*ro_3);
let _e510 = (vec3<f32>(_e504, _e505, _e507) - _e509);
let _e511 = (*rd_8);
let _e513 = max(dot(_e510, _e511), 0f);
let _e514 = (*rd_8);
let _e516 = (_e510 - (_e514 * _e513));
param_173 = _e464;
let _e517 = hueOf_f((&param_173));
let _e520 = dot(_e516, _e516);
let _e530 = gGlow;
gGlow = (_e530 + (((((_e517 * _e463) * _e463) * exp((_e520 * -16f))) * exp((_e513 * -0.1f))) * 0.16f));
}
let _e533 = next[0u];
let _e535 = next[1u];
let _e537 = gForm;
phi_1096_ = _e537;
if _e537 {
let _e538 = (*H_2);
phi_1096_ = (_e538 > 0.004f);
}
let _e541 = phi_1096_;
phi_1115_ = _e541;
if _e541 {
let _e543 = (*ro_3)[1u];
let _e544 = (*rd_8)[1u];
let _e545 = (*rd_8)[1u];
let _e550 = (*H_2);
phi_1115_ = ((_e543 + (_e544 * select(min(_e533, _e535), _e455, (_e545 > 0f)))) < (_e550 + 0.001f));
}
let _e554 = phi_1115_;
if _e554 {
let _e555 = cell;
param_174 = _e555;
plot_f((&param_174));
let _e556 = cell;
let _e558 = gOff;
let _e559 = ((_e556 + vec2<f32>(0.5f, 0.5f)) + _e558);
c_7[0u] = _e559.x;
c_7[2u] = _e559.y;
let _e564 = HALF;
hs[0u] = _e564;
hs[2u] = _e564;
let _e568 = c_7;
let _e569 = (*ro_3);
let _e571 = ((_e568 - _e569) * _e453);
let _e572 = hs;
let _e573 = (_e572 * _e482);
let _e574 = (_e571 - _e573);
t1_1 = _e574;
t2_1 = (_e571 + _e573);
let _e576 = t1_1[0u];
let _e577 = t1_1[1u];
let _e579 = t1_1[2u];
let _e580 = max(max(_e576, _e577), _e579);
let _e581 = t2_1[0u];
let _e582 = t2_1[1u];
let _e584 = t2_1[2u];
let _e585 = min(min(_e581, _e582), _e584);
let _e586 = (*rd_8);
let _e594 = ((-(sign(_e586)) * step(_e574.yzx, _e574)) * step(_e574.zxy, _e574));
let _e595 = (*ro_3);
let _e596 = c_7[0u];
let _e597 = c_7[2u];
let _e599 = (_e595 - vec3<f32>(_e596, 0f, _e597));
let _e600 = oBall;
phi_6435_ = _e594;
phi_6434_ = _e585;
phi_6433_ = _e580;
if (_e600 > 0f) {
let _e602 = HALF;
let _e603 = oBall;
param_175 = (_e602 * mix(1.4143f, 1f, min((_e603 * 1.05f), 1f)));
param_176 = _e599;
let _e608 = (*rd_8);
param_177 = _e608;
param_178 = _e580;
param_179 = _e585;
param_180 = _e594;
inPost_f((&param_175), (&param_176), (&param_177), (&param_178), (&param_179), (&param_180));
let _e609 = param_178;
let _e610 = param_179;
let _e611 = param_180;
phi_6435_ = _e611;
phi_6434_ = _e610;
phi_6433_ = _e609;
}
let _e613 = phi_6435_;
let _e615 = phi_6434_;
let _e617 = phi_6433_;
let _e618 = gPitch;
phi_6458_ = _e613;
phi_6443_ = _e615;
phi_6437_ = _e617;
if (_e618 > 0f) {
let _e620 = cell;
param_181 = (_e620 + vec2<f32>(2.2f, 2.2f));
let _e622 = hash21_f((&param_181));
let _e626 = gPitch;
let _e627 = (select(vec3<f32>(0f, 0f, 1f), vec3<f32>(1f, 0f, 0f), vec3((_e622 < 0.5f))) * _e626);
param_182 = (vec3<f32>(0f, 1f, 0f) + _e627);
let _e629 = (*H_2);
param_183 = _e629;
param_184 = _e599;
let _e630 = (*rd_8);
param_185 = _e630;
param_186 = _e617;
param_187 = _e615;
param_188 = _e613;
under_f((&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188));
let _e631 = param_186;
let _e632 = param_187;
let _e633 = param_188;
param_189 = (vec3<f32>(0f, 1f, 0f) - _e627);
let _e635 = (*H_2);
param_190 = _e635;
param_191 = _e599;
let _e636 = (*rd_8);
param_192 = _e636;
param_193 = _e631;
param_194 = _e632;
param_195 = _e633;
under_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193), (&param_194), (&param_195));
let _e637 = param_193;
let _e638 = param_194;
let _e639 = param_195;
phi_6458_ = _e639;
phi_6443_ = _e638;
phi_6437_ = _e637;
}
let _e641 = phi_6458_;
let _e643 = phi_6443_;
let _e645 = phi_6437_;
phi_6457_ = _e641;
phi_6442_ = _e643;
phi_6436_ = _e645;
} else {
let _e646 = gForm;
phi_6438_ = max(max(_e487, _e489), _e492);
if _e646 {
phi_6438_ = 1000000000f;
}
let _e648 = phi_6438_;
phi_6457_ = vec3<f32>(0f, 0f, 0f);
phi_6442_ = min(min(_e495, _e497), _e500);
phi_6436_ = _e648;
}
let _e650 = phi_6457_;
let _e652 = phi_6442_;
let _e654 = phi_6436_;
if (((_e654 < _e652) && (_e652 > 0f)) && (_e654 < _e444)) {
(*t_3) = max(_e654, 0f);
let _e661 = cell;
(*id_4) = _e661;
let _e662 = gForm;
if _e662 {
phi_6462_ = normalize((_e650 + vec3<f32>(0f, 0.000000001f, 0f)));
} else {
let _e665 = (*rd_8);
let _e668 = t1_1;
phi_6462_ = ((-(sign(_e665)) * step(_e668.yzx, _e668)) * step(_e668.zxy, _e668));
}
let _e676 = phi_6462_;
(*n_8) = _e676;
return 1i;
}
let _e677 = next[0u];
let _e678 = next[1u];
let _e679 = min(_e677, _e678);
local_11 = _e679;
if (_e444 < _e679) {
(*t_3) = _e444;
(*n_8) = vec3<f32>(0f, 1f, 0f);
let _e681 = cell;
(*id_4) = _e681;
return 2i;
}
let _e682 = (*rd_8)[1u];
let _e683 = (_e682 > 0f);
phi_1347_ = _e683;
if _e683 {
let _e685 = (*ro_3)[1u];
let _e686 = (*rd_8)[1u];
let _e689 = gTop;
phi_1347_ = ((_e685 + (_e686 * _e679)) > _e689);
}
let _e692 = phi_1347_;
if _e692 {
break;
}
let _e693 = next[0u];
let _e694 = next[1u];
if (_e693 < _e694) {
let _e697 = inv[0u];
let _e698 = next[0u];
next[0u] = (_e698 + _e697);
let _e701 = sg[0u];
let _e702 = cell[0u];
cell[0u] = (_e702 + _e701);
} else {
let _e705 = inv[1u];
let _e706 = next[1u];
next[1u] = (_e706 + _e705);
let _e709 = sg[1u];
let _e710 = cell[1u];
cell[1u] = (_e710 + _e709);
}
continue;
} else {
break;
}
continuing {
let _e716 = local_11;
phi_6432_ = _e716;
phi_6429_ = (_e457 + 1i);
}
}
(*t_3) = 1000000000f;
return 0i;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_4: vec3<f32>;
var fw_1: vec3<f32>;
var rd_9: vec3<f32>;
var id_5: vec2<f32>;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: i32;
var param_199: f32;
var param_200: vec3<f32>;
var param_201: vec2<f32>;
var param_202: f32;
var pos_2: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: i32;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var rip: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var rr_1: vec3<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: i32;
var param_221: f32;
var param_222: vec3<f32>;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec3<f32>;
var param_236: vec3<f32>;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var ro_5: vec3<f32>;
var rd_10: vec3<f32>;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var b3_: vec3<f32>;
var sn: vec2<f32>;
var q_3: vec3<f32>;
var hx_2: vec4<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var te_1: vec3<f32>;
var param_262: f32;
var pos_3: vec3<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: vec3<f32>;
var phi_4630_: bool;
var phi_6624_: f32;
var phi_6623_: f32;
var phi_4834_: bool;
var phi_4858_: bool;
var phi_6660_: f32;
var phi_6650_: vec2<f32>;
var phi_6640_: vec3<f32>;
var phi_6626_: f32;
var phi_6625_: i32;
var phi_6669_: vec3<f32>;
var phi_6670_: vec3<f32>;
var phi_6671_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6679_: vec3<f32>;
var phi_6677_: f32;
var phi_6685_: vec3<f32>;
var phi_6684_: vec3<f32>;
var phi_6681_: f32;
var phi_6686_: vec3<f32>;
var phi_6688_: vec3<f32>;
var phi_6583_: f32;
var phi_6582_: i32;
var phi_6609_: f32;
var phi_6604_: f32;
var phi_6599_: f32;
var phi_6584_: vec2<f32>;
var phi_6585_: vec2<f32>;
var phi_6608_: f32;
var phi_6603_: f32;
var phi_6598_: f32;
var phi_6597_: f32;
var phi_6592_: i32;
var phi_6622_: vec3<f32>;
var phi_6615_: vec3<f32>;
var phi_6687_: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
let _e471 = given.uOwn[1i];
oDay = max(_e471, 0f);
oDusk = max(-(_e471), 0f);
let _e477 = given.uOwn[5i];
oLine = max(_e477, 0f);
oLamp = max(-(_e477), 0f);
let _e483 = given.uOwn[6i];
oSnow = max(_e483, 0f);
oSea = max(-(_e483), 0f);
let _e489 = given.uOwn[3i];
oFlat = max(-(_e489), 0f);
oTall = max(_e489, 0f);
let _e495 = given.uOwn[7i];
oVale = max(-(_e495), 0f);
oFew = max(_e495, 0f);
let _e501 = given.uOwn[4i];
oRoof = max(-(_e501), 0f);
let _e506 = given.uOwn[2i];
oWide = max(_e506, 0f);
oThin = min(_e506, 0f);
oBall = max(_e501, 0f);
let _e511 = given.uHits;
gRing = ((1f - _e511) * 16f);
let _e515 = given.uCue;
gCueRing = ((1f - _e515) * 24f);
gGlow = vec3<f32>(0f, 0f, 0f);
let _e520 = given.uOwn[0i];
gForm = (((((abs(_e520) + abs(_e506)) + abs(_e489)) + abs(_e501)) + abs(_e495)) > 0f);
let _e531 = gForm;
phi_4630_ = _e531;
if !(_e531) {
phi_4630_ = (((abs(_e471) + abs(_e477)) + abs(_e483)) > 0f);
}
let _e540 = phi_4630_;
gWide = _e540;
let _e542 = given.uVar;
if (_e542 < 0.5f) {
let _e544 = gForm;
if _e544 {
let _e545 = oRoof;
gPitch = (1.15f * _e545);
let _e547 = oTall;
let _e551 = oFew;
let _e555 = oFlat;
let _e557 = oVale;
let _e560 = gPitch;
gTop = ((mix(((3.8f * (1f + (1.3f * _e547))) * (1f + (0.5f * _e551))), 1.2f, _e555) + (3.5f * _e557)) + (0.3f * _e560));
}
let _e564 = given.uTravel;
let _e570 = given.uTime;
let _e575 = vec3<f32>((0.3f * sin((_e564 * 0.26f))), (0.85f + (0.2f * sin((_e570 * 0.08f)))), (_e564 * 1.3f));
ro_4 = _e575;
gCam = _e575.xz;
fw_1 = normalize(vec3<f32>((0.2f * sin((_e570 * 0.06f))), (-0.15f + (0.04f * sin((_e570 * 0.05f)))), 1f));
phi_6624_ = 0.72f;
if (_e520 > 0f) {
let _e588 = ro_4[1u];
ro_4[1u] = mix(_e588, 0.15f, _e520);
let _e590 = fw_1;
let _e592 = fw_1[0u];
fw_1 = normalize(mix(_e590, vec3<f32>(_e592, 0.22f, 1f), vec3(_e520)));
phi_6624_ = (0.72f - (0.08f * _e520));
}
let _e600 = phi_6624_;
let _e601 = (_e520 < 0f);
phi_6623_ = _e600;
if _e601 {
let _e603 = ro_4[1u];
let _e604 = gTop;
let _e607 = -(_e520);
ro_4[1u] = mix(_e603, ((_e604 * 0.75f) + 4.5f), _e607);
let _e609 = fw_1;
let _e611 = fw_1[0u];
fw_1 = normalize(mix(_e609, vec3<f32>((0.62f + (_e611 * 0.3f)), -0.95f, 0.75f), vec3(_e607)));
phi_6623_ = (0.72f - (0.75f * _e520));
}
let _e621 = phi_6623_;
let _e622 = fw_1;
let _e624 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e622));
let _e628 = (*p_9)[0u];
let _e632 = (*p_9)[1u];
let _e635 = normalize((((_e622 * _e621) + (_e624 * _e628)) + (cross(_e622, _e624) * _e632)));
rd_9 = _e635;
let _e636 = gWide;
if _e636 {
let _e637 = fw_1;
let _e640 = ro_4[1u];
let _e642 = fw_1[1u];
let _e648 = gCam;
gCam = (_e648 + (_e637.xz * min((_e640 / max(-(_e642), 0.15f)), 12f)));
}
let _e650 = ro_4;
param_196 = _e650;
param_197 = _e635;
param_198 = 46i;
let _e651 = walk_f((&param_196), (&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
let _e652 = param_199;
let _e653 = param_200;
let _e654 = param_201;
id_5 = _e654;
let _e655 = param_202;
let _e656 = ro_4;
let _e658 = (_e656 + (_e635 * _e652));
pos_2 = _e658;
let _e659 = oDay;
let _e661 = (_e651 != 0i);
if ((_e659 > 0f) && _e661) {
let _e663 = gGlow;
let _e665 = (dot(_e653, vec3<f32>(-0.66f, 0.62f, -0.42f)) > 0f);
phi_4834_ = _e665;
if _e665 {
let _e667 = oSea;
phi_4834_ = ((_e651 == 1i) || (_e667 < 0.99f));
}
let _e671 = phi_4834_;
phi_4858_ = _e671;
if _e671 {
param_203 = (_e658 + (_e653 * 0.004f));
param_204 = vec3<f32>(-0.6611912f, 0.621119f, -0.42075804f);
param_205 = 10i;
let _e674 = walk_f((&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209));
phi_4858_ = (_e674 == 1i);
}
let _e677 = phi_4858_;
gSun = select(1f, 0f, _e677);
gGlow = _e663;
}
let _e679 = gSun;
if (_e651 == 1i) {
param_210 = _e658;
param_211 = _e653;
param_212 = _e635;
param_213 = _e654;
param_214 = _e655;
param_215 = _e652;
let _e681 = tower_f((&param_210), (&param_211), (&param_212), (&param_213), (&param_214), (&param_215));
phi_6679_ = _e681;
} else {
if (_e651 == 2i) {
let _e683 = gGlow;
gSun = 1f;
let _e684 = _e658.xz;
let _e685 = (_e684 * vec2<f32>(9f, 3f));
param_216 = _e685;
let _e686 = noise_f((&param_216));
param_217 = (_e685 + vec2<f32>(31f, 31f));
let _e688 = noise_f((&param_217));
rip = (vec2<f32>(_e686, _e688) - vec2<f32>(0.5f, 0.5f));
let _e692 = rip[0u];
let _e695 = rip[1u];
rr_1 = reflect(_e635, normalize(vec3<f32>((_e692 * 0.09f), 1f, (_e695 * 0.03f))));
let _e701 = rr_1[1u];
rr_1[1u] = (abs(_e701) + 0.002f);
let _e704 = oSea;
if (_e704 > 0.99f) {
phi_6660_ = f32();
phi_6650_ = vec2<f32>();
phi_6640_ = vec3<f32>();
phi_6626_ = f32();
phi_6625_ = 0i;
} else {
param_218 = (_e658 + vec3<f32>(0f, 0.002f, 0f));
let _e707 = rr_1;
param_219 = _e707;
param_220 = 14i;
let _e708 = walk_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
let _e709 = param_221;
let _e710 = param_222;
let _e711 = param_223;
let _e712 = param_224;
phi_6660_ = _e712;
phi_6650_ = _e711;
phi_6640_ = _e710;
phi_6626_ = _e709;
phi_6625_ = _e708;
}
let _e714 = phi_6660_;
let _e716 = phi_6650_;
let _e718 = phi_6640_;
let _e720 = phi_6626_;
let _e722 = phi_6625_;
if (_e722 == 1i) {
let _e724 = rr_1;
param_225 = (_e658 + (_e724 * _e720));
param_226 = _e718;
param_227 = _e724;
param_228 = _e716;
param_229 = _e714;
param_230 = (_e652 + _e720);
let _e728 = tower_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
phi_6669_ = (_e728 * exp((_e720 * -0.1f)));
} else {
let _e733 = rr_1;
param_231 = _e733;
let _e734 = sky_f((&param_231));
phi_6669_ = _e734;
}
let _e736 = phi_6669_;
let _e737 = gGlow;
let _e740 = (_e736 + ((_e737 - _e683) * 1.5f));
gGlow = _e683;
let _e742 = rd_9[1u];
param_232 = (_e684 * 1.7f);
let _e751 = noise_f((&param_232));
let _e754 = ((_e740 * (0.4f + (0.6f * pow((1f - clamp(-(_e742), 0f, 1f)), 4f)))) * (0.6f + (0.4f * _e751)));
gSun = _e679;
let _e755 = oDay;
phi_6670_ = _e754;
if (_e755 > 0f) {
let _e759 = given.uKind[0i];
let _e760 = (_e759 * _e759);
param_233 = (_e684 * 3f);
let _e763 = noise_f((&param_233));
param_234 = (_e684 * 17f);
let _e766 = noise_f((&param_234));
param_235 = (mix(vec3<f32>(0.42f, 0.4f, 0.37f), _e760, vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.85f + ((0.3f * _e763) * _e766)));
param_236 = _e653;
let _e770 = ncMatt_f((&param_235), (&param_236));
let _e771 = gSun;
let _e775 = oLine;
let _e779 = pos_2[0u];
let _e782 = oLine;
let _e785 = gSun;
let _e789 = rd_9[1u];
let _e800 = oDay;
phi_6670_ = mix(_e754, mix(mix(_e770, (vec3<f32>(1.02f, 0.98f, 0.9f) * (0.82f + (0.18f * _e771))), vec3(_e775)), mix((_e760 * (0.25f + (0.25f * _e785))), _e740, vec3((0.25f + (0.6f * pow((1f - clamp(-(_e789), 0f, 1f)), 3f))))), vec3((smoothstep(1.02f, 0.98f, abs(_e779)) * (1f - _e782)))), vec3(_e800));
}
let _e804 = phi_6670_;
let _e805 = oSnow;
phi_6671_ = _e804;
if (_e805 > 0f) {
param_237 = _e654;
let _e807 = heightOf_f((&param_237), (&param_238), (&param_239));
let _e808 = param_238;
let _e809 = param_239;
param_240 = _e654;
plot_f((&param_240));
param_241 = _e809;
let _e810 = hueOf_f((&param_241));
let _e812 = pos_2[0u];
let _e814 = id_5[0u];
let _e819 = pos_2[2u];
let _e821 = id_5[1u];
let _e826 = HALF;
param_242 = _e653;
param_243 = _e810;
param_244 = (_e808 * exp((-3f * max((max(abs(((_e812 - _e814) - 0.5f)), abs(((_e819 - _e821) - 0.5f))) - _e826), 0f))));
param_245 = _e684;
let _e832 = ncSnow_f((&param_242), (&param_243), (&param_244), (&param_245));
let _e833 = oSnow;
phi_6671_ = mix(_e804, _e832, vec3((_e833 * 0.96f)));
}
let _e838 = phi_6671_;
let _e839 = gCam;
let _e841 = length((_e684 - _e839));
let _e842 = gRing;
let _e849 = gCueRing;
phi_6680_ = (_e838 + ((vec3<f32>(1f, 0.8f, 0.7f) * ((_e511 * exp(-(pow(((_e841 - _e842) * 9f), 2f)))) + (_e515 * exp(-(pow(((_e841 - _e849) * 6f), 2f)))))) * 0.8f));
} else {
param_246 = _e635;
let _e860 = sky_f((&param_246));
phi_6680_ = _e860;
}
let _e862 = phi_6680_;
phi_6679_ = _e862;
}
let _e864 = phi_6679_;
phi_6677_ = _e652;
if _e601 {
phi_6677_ = (_e652 / (1f - (1.2f * _e520)));
}
let _e869 = phi_6677_;
if ((_e471 != 0f) && _e661) {
let _e873 = rd_9[0u];
let _e875 = rd_9[2u];
param_247 = normalize(vec3<f32>(_e873, 0f, _e875));
let _e878 = ncAir_f((&param_247));
let _e881 = oDay;
let _e888 = oDay;
let _e890 = gGlow;
gGlow = (_e890 * (1f - _e888));
phi_6684_ = mix(_e878, _e864, vec3(exp(((_e869 * -0.05f) / (1f + (2.5f * _e881))))));
} else {
phi_6685_ = _e864;
if _e661 {
phi_6685_ = (_e864 * exp((_e869 * -0.05f)));
}
let _e897 = phi_6685_;
phi_6684_ = _e897;
}
let _e899 = phi_6684_;
if (_e477 > 0f) {
let _e902 = gGlow;
gGlow = (_e902 * (1f - _e477));
}
phi_6686_ = _e899;
if (_e483 < 0f) {
if (_e651 == 0i) {
phi_6681_ = 40f;
} else {
let _e906 = ro_4;
phi_6681_ = length((_e658 - _e906));
}
let _e910 = phi_6681_;
let _e911 = ro_4;
param_248 = _e911;
param_249 = _e635;
param_250 = _e910;
let _e912 = oSea;
param_251 = _e912;
let _e913 = ncMist_f((&param_248), (&param_249), (&param_250), (&param_251));
let _e916 = given.uKind[1i];
let _e920 = given.uKind[0i];
let _e926 = given.uLevel;
let _e934 = rd_9[0u];
let _e936 = rd_9[2u];
param_252 = normalize(vec3<f32>(_e934, 0.12f, (abs(_e936) + 0.05f)));
let _e941 = ncAir_f((&param_252));
let _e944 = gGlow;
let _e949 = rd_9[2u];
param_253 = (((_e635.xy * vec2<f32>(5f, 16f)) / vec2((1f + _e949))) + vec2((_e570 * 0.012f)));
let _e956 = noise_f((&param_253));
phi_6686_ = mix((((((((((_e916 * _e916) + (_e920 * _e920)) + vec3<f32>(0.06f, 0.06f, 0.06f)) * 0.5f) * (0.22f + (0.5f * _e926))) * (1f - abs(_e471))) + (_e941 * 0.9f)) + (_e944 * 1.5f)) * (0.75f + (0.4f * _e956))), _e899, vec3(_e913));
}
let _e963 = phi_6686_;
let _e964 = gGlow;
let _e965 = (_e963 + _e964);
let _e966 = oSnow;
phi_6688_ = _e965;
if (_e966 > 0f) {
let _e968 = oSnow;
let _e969 = (*p_9);
param_254 = _e969;
let _e970 = ncFlakes_f((&param_254));
let _e972 = oDay;
let _e976 = given.uLevel;
phi_6688_ = (_e965 + vec3(((_e968 * _e970) * ((0.1f + (0.35f * _e972)) + (0.2f * _e976)))));
}
let _e983 = phi_6688_;
phi_6687_ = _e983;
} else {
let _e984 = gWide;
if _e984 {
gForm = true;
let _e985 = (*p_9);
param_255 = _e985;
let _e986 = ncColumns_f((&param_255));
return _e986;
} else {
let _e988 = given.uTravel;
let _e994 = given.uTime;
let _e999 = vec3<f32>((1.2f * sin((_e988 * 0.121f))), (6.2f + (0.4f * sin((_e994 * 0.07f)))), (_e988 * 1.1f));
ro_5 = _e999;
let _e1008 = normalize(vec3<f32>((0.15f * sin((_e994 * 0.05f))), (-1f + (0.08f * sin((_e994 * 0.04f)))), 1f));
gCam = (_e999.xz + vec2<f32>(0f, 5f));
let _e1012 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e1008));
let _e1016 = (*p_9)[0u];
let _e1020 = (*p_9)[1u];
let _e1023 = normalize((((_e1008 * 0.85f) + (_e1012 * _e1016)) + (cross(_e1008, _e1012) * _e1020)));
rd_10 = _e1023;
let _e1025 = rd_10[1u];
if (_e1025 > -0.02f) {
param_256 = _e1023;
let _e1027 = sky_f((&param_256));
param_257 = _e1027;
let _e1028 = screenOf_f((&param_257));
return _e1028;
}
let _e1030 = rd_10[0u];
let _e1031 = _e1023.xz;
let _e1034 = vec3<f32>(_e1030, dot(_e1031, vec2<f32>(0.5f, 0.8660254f)), dot(_e1031, vec2<f32>(-0.5f, 0.8660254f)));
let _e1037 = mix(_e1034, vec3<f32>(0.0001f, 0.0001f, 0.0001f), step(abs(_e1034), vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
b3_ = _e1037;
let _e1039 = ro_5[1u];
let _e1041 = rd_10[1u];
sn = vec2<f32>(0f, 0f);
phi_6583_ = max(((3f - _e1039) / _e1041), 0f);
phi_6582_ = 0i;
phi_6609_ = 0f;
phi_6604_ = 0f;
phi_6599_ = 0f;
loop {
let _e1045 = phi_6583_;
let _e1047 = phi_6582_;
let _e1049 = phi_6609_;
let _e1051 = phi_6604_;
let _e1053 = phi_6599_;
phi_6608_ = _e1049;
phi_6603_ = _e1051;
phi_6598_ = _e1053;
phi_6597_ = _e1045;
phi_6592_ = 0i;
if (_e1047 < 44i) {
let _e1056 = (_e999 + (_e1023 * _e1045));
q_3 = _e1056;
param_258 = _e1056.xz;
let _e1058 = hexAt_f((&param_258));
hx_2 = _e1058;
param_259 = _e1058.zw;
let _e1060 = columnH_f((&param_259), (&param_260), (&param_261));
let _e1061 = param_260;
let _e1062 = param_261;
let _e1064 = q_3[1u];
local_13 = _e1061;
local_14 = _e1060;
local_15 = _e1062;
if (_e1064 < _e1060) {
phi_6608_ = _e1061;
phi_6603_ = _e1060;
phi_6598_ = _e1062;
phi_6597_ = _e1045;
phi_6592_ = 2i;
break;
}
let _e1067 = hx_2[0u];
let _e1068 = _e1058.xy;
te_1 = (((sign(_e1037) * 0.5f) - vec3<f32>(_e1067, dot(_e1068, vec2<f32>(0.5f, 0.8660254f)), dot(_e1068, vec2<f32>(-0.5f, 0.8660254f)))) / _e1037);
let _e1077 = te_1[0u];
let _e1079 = te_1[1u];
let _e1081 = te_1[2u];
let _e1083 = min(_e1077, min(_e1079, _e1081));
let _e1084 = q_3[1u];
let _e1086 = rd_10[1u];
let _e1088 = ((_e1084 - _e1060) / -(_e1086));
if (_e1088 < _e1083) {
phi_6608_ = _e1061;
phi_6603_ = _e1060;
phi_6598_ = _e1062;
phi_6597_ = (_e1045 + _e1088);
phi_6592_ = 1i;
break;
}
if (_e1061 > 0.3f) {
let _e1093 = hx_2[2u];
let _e1095 = hx_2[3u];
let _e1097 = (vec3<f32>(_e1093, _e1060, _e1095) - _e999);
let _e1100 = (_e1097 - (_e1023 * dot(_e1097, _e1023)));
param_262 = _e1062;
let _e1101 = hueOf_f((&param_262));
let _e1104 = dot(_e1100, _e1100);
let _e1110 = gGlow;
gGlow = (_e1110 + ((((_e1101 * _e1061) * _e1061) * exp((_e1104 * -5f))) * 0.07f));
}
let _e1112 = te_1[0u];
if (_e1112 <= _e1083) {
let _e1115 = b3_[0u];
phi_6585_ = vec2<f32>(-(sign(_e1115)), 0f);
} else {
let _e1119 = te_1[1u];
if (_e1119 <= _e1083) {
let _e1122 = b3_[1u];
phi_6584_ = (vec2<f32>(0.5f, 0.8660254f) * -(sign(_e1122)));
} else {
let _e1127 = b3_[2u];
phi_6584_ = (vec2<f32>(-0.5f, 0.8660254f) * -(sign(_e1127)));
}
let _e1132 = phi_6584_;
phi_6585_ = _e1132;
}
let _e1134 = phi_6585_;
sn = _e1134;
let _e1136 = (_e1045 + (_e1083 + 0.004f));
local_12 = _e1136;
if (_e1136 > 30f) {
phi_6608_ = _e1061;
phi_6603_ = _e1060;
phi_6598_ = _e1062;
phi_6597_ = _e1136;
phi_6592_ = 0i;
break;
}
continue;
} else {
break;
}
continuing {
let _e1297 = local_12;
phi_6583_ = _e1297;
phi_6582_ = (_e1047 + 1i);
let _e1301 = local_13;
phi_6609_ = _e1301;
let _e1304 = local_14;
phi_6604_ = _e1304;
let _e1307 = local_15;
phi_6599_ = _e1307;
}
}
let _e1140 = phi_6608_;
let _e1142 = phi_6603_;
let _e1144 = phi_6598_;
let _e1146 = phi_6597_;
let _e1148 = phi_6592_;
phi_6615_ = vec3<f32>(0f, 0f, 0f);
if (_e1148 > 0i) {
let _e1151 = (_e999 + (_e1023 * _e1146));
pos_3 = _e1151;
let _e1152 = _e1151.xz;
let _e1153 = hx_2;
let _e1155 = (_e1152 - _e1153.zw);
param_263 = _e1155;
let _e1156 = hexDist_f((&param_263));
param_264 = _e1144;
let _e1157 = hueOf_f((&param_264));
let _e1158 = hx_2;
param_265 = _e1158.zw;
let _e1160 = waveAt_f((&param_265));
let _e1163 = given.uTone;
if (_e1148 == 1i) {
param_266 = _e1156;
param_267 = 0.485f;
param_268 = 0.035f;
param_269 = (_e1146 * 0.004f);
let _e1173 = line_f((&param_266), (&param_267), (&param_268), (&param_269));
param_270 = (_e1152 * 3f);
let _e1183 = noise_f((&param_270));
let _e1188 = given.uLevel;
phi_6622_ = (((((_e1157 * (0.06f + ((2.6f * _e1140) * _e1140))) + (vec3<f32>(1f, 0.85f, 0.8f) * _e1160)) * _e1173) + (((_e1157 * _e1140) * _e1140) * (0.08f + ((1.3f * _e1156) * _e1156)))) + ((vec3<f32>(0.1f, 0.16f, 0.35f) * (0.012f + (0.03f * _e1183))) * (0.5f + _e1188)));
} else {
let _e1193 = pos_3[1u];
let _e1194 = (_e1142 - _e1193);
let _e1195 = sn;
let _e1199 = sn[1u];
let _e1202 = sn[0u];
let _e1207 = hx_2[2u];
let _e1210 = pos_3[1u];
param_271 = vec2<f32>(((dot(_e1155, vec2<f32>(-(_e1199), _e1202)) * 14f) + (_e1207 * 3f)), (_e1210 * 1.5f));
let _e1213 = noise_f((&param_271));
let _e1215 = (0.6f + (0.4f * _e1213));
let _e1221 = given.uLevel;
let _e1224 = pos_3[1u];
let _e1249 = pos_3[1u];
let _e1255 = given.uLow;
phi_6622_ = (((((((vec3<f32>(0.1f, 0.17f, 0.4f) * (0.02f + (0.12f * clamp(dot(_e1195, vec2<f32>(-0.7556891f, -0.65493053f)), 0f, 1f)))) * _e1215) * (0.5f + _e1221)) * clamp((0.3f + (_e1224 * 0.5f)), 0f, 1f)) + (((_e1157 * (0.02f + ((1.1f * _e1140) * _e1140))) * (exp((_e1194 * -6f)) + (0.25f * exp((_e1194 * -1.2f))))) * _e1215)) + (((vec3<f32>(1f, 0.85f, 0.8f) * _e1160) * exp((_e1194 * -3f))) * 0.6f)) + (((mix(vec3<f32>(1f, 0.25f, 0.05f), vec3<f32>(1f, 0.5f, 0.15f), vec3(_e1163)) * exp((_e1249 * -4.5f))) * (0.3f + (2f * _e1255))) * _e1215));
}
let _e1262 = phi_6622_;
phi_6615_ = _e1262;
}
let _e1264 = phi_6615_;
let _e1269 = gGlow;
local_16 = ((_e1264 * exp((_e1146 * -0.07f))) + _e1269);
}
let _e1319 = local_16;
phi_6687_ = _e1319;
}
let _e1272 = phi_6687_;
param_272 = _e1272;
let _e1273 = screenOf_f((&param_272));
return _e1273;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_273: f32;
var phi_6689_: f32;
let _e380 = given.uStand[0u];
param_273 = _e380;
let _e381 = rot_f((&param_273));
let _e382 = (*p_10);
(*p_10) = (_e381 * _e382);
let _e386 = given.uBend[0u];
if (_e386 > 1.5f) {
let _e388 = (6.2831855f / _e386);
let _e389 = (*p_10);
let _e390 = length(_e389);
if (_e390 > 0.00001f) {
let _e393 = (*p_10)[1u];
let _e395 = (*p_10)[0u];
phi_6689_ = atan2(_e393, _e395);
} else {
phi_6689_ = 0f;
}
let _e398 = phi_6689_;
let _e405 = abs(((_e398 - (floor((_e398 / _e388)) * _e388)) - (3.1415927f / _e386)));
(*p_10) = (vec2<f32>(cos(_e405), sin(_e405)) * _e390);
}
let _e412 = given.uBend[1u];
let _e414 = (*p_10);
let _e415 = (*p_10);
let _e420 = (*p_10);
(*p_10) = (_e420 * max(0.2f, (1f + ((0.55f * _e412) * dot(_e414, _e415)))));
let _e424 = given.uBend[2u];
let _e427 = (*p_10)[1u];
let _e430 = given.uTime;
let _e434 = (*p_10)[1u];
let _e442 = (*p_10)[0u];
let _e447 = (*p_10)[0u];
let _e456 = (*p_10);
(*p_10) = (_e456 + (vec2<f32>((sin(((_e427 * 9f) + (_e430 * 0.53f))) + (0.6f * sin(((_e434 * 21f) - (_e430 * 0.71f))))), (sin(((_e442 * 8f) - (_e430 * 0.47f))) + (0.6f * sin(((_e447 * 19f) + (_e430 * 0.67f)))))) * (0.02f * _e424)));
let _e458 = (*p_10);
let _e461 = given.uStand[3u];
let _e465 = given.uStand;
return ((_e458 / vec2(_e461)) + _e465.yz);
}
fn main_1() {
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var param_278: vec3<f32>;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec2<f32>;
var phi_6419_: vec2<f32>;
var phi_6420_: vec3<f32>;
HALF = 0.31f;
gOff = vec2<f32>(0f, 0f);
gTop = 3.8f;
gPitch = 0f;
gSun = 1f;
gForm = false;
gWide = false;
let _e385 = gl_FragCoord_1[0u];
let _e388 = given.uRes[1u];
let _e390 = gl_FragCoord_1[1u];
let _e392 = gl_FragCoord_1;
let _e397 = vec4<f32>(_e385, (_e388 - _e390), _e392.z, _e392.w).xy;
let _e399 = given.uRes;
let _e403 = ((_e397 - (_e399 * 0.5f)) / vec2(_e388));
let _e405 = given.uSize;
let _e408 = (_e403 / vec2((0.5f + _e405)));
let _e410 = given.uWorld;
let _e411 = (_e410 > 0.5f);
phi_6419_ = _e408;
if _e411 {
param_274 = _e408;
let _e412 = worldStand_f((&param_274));
phi_6419_ = _e412;
}
let _e414 = phi_6419_;
param_275 = _e414;
let _e415 = render_f((&param_275));
let _e416 = max(_e415, vec3<f32>(0f, 0f, 0f));
phi_6420_ = _e416;
if _e411 {
param_276 = _e416;
param_277 = _e403;
let _e417 = worldColour_f((&param_276), (&param_277));
phi_6420_ = _e417;
}
let _e419 = phi_6420_;
param_278 = _e419;
let _e421 = given.uHue;
param_279 = _e421;
let _e422 = hueShift_f((&param_278), (&param_279));
param_280 = _e422;
let _e423 = grade_f((&param_280));
let _e425 = given.uTime;
param_281 = (_e397 + vec2((fract(_e425) * 91.7f)));
let _e430 = hash21_f((&param_281));
let _e435 = clamp((_e423 + vec3(((_e430 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e435.x, _e435.y, _e435.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
