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
var<private> brCell: f32;
var<private> brGrow: f32;
var<private> brSite: array<vec2<f32>, 3>;
var<private> brId: array<vec2<f32>, 3>;
var<private> brWay: array<vec3<f32>, 3>;
var<private> brSlipK: i32;
var<private> brSlip: vec4<f32>;
var<private> brTurn: array<mat2x2<f32>, 3>;
var<private> brSlipId: vec2<f32>;
var<private> brLong: f32;
var<private> brHome: f32;
var<private> brFrom: f32;
var<private> brShore: vec2<f32>;
var<private> brScale: f32;
var<private> brFoam: f32;
var<private> brDye: f32;
var<private> brNight: f32;
var<private> brOwn: f32;
var<private> brOff: f32;
var<private> brRad: f32;
var<private> brMid: vec2<f32>;
var<private> brGlint: f32;
var<private> brGrain: i32;
var<private> brNext: f32;
var<private> brMost: i32;
var<private> brGo: f32;
var<private> brPx: f32;
var<private> brSun: f32;
var<private> brCap: f32;
var<private> brHigh: f32;
var<private> brSky: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e374 = (*p);
(*p) = fract((_e374 * vec2<f32>(105.354f, 406.228f)));
let _e377 = (*p);
let _e378 = (*p);
let _e381 = (*p);
(*p) = (_e381 + vec2(dot(_e377, (_e378 + vec2<f32>(47.04f, 47.04f)))));
let _e385 = (*p)[0u];
let _e387 = (*p)[1u];
return fract((_e385 * _e387));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e374 = (*c);
let _e382 = (*c)[2u];
let _e386 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e374.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e386)) * _e382);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e376 = (*c_1);
let _e381 = (*c_1);
let _e387 = (*c_1)[2u];
let _e389 = (*c_1)[1u];
let _e392 = mix(vec4<f32>(_e376.z, _e376.y, -1f, 0.6666667f), vec4<f32>(_e381.y, _e381.z, 0f, -0.33333334f), vec4(step(_e387, _e389)));
q = _e392;
let _e395 = (*c_1)[0u];
let _e400 = (*c_1)[0u];
let _e405 = q[0u];
let _e406 = (*c_1)[0u];
r = mix(vec4<f32>(_e392.x, _e392.y, _e392.w, _e395), vec4<f32>(_e400, _e392.y, _e392.z, _e392.x), vec4(step(_e405, _e406)));
let _e411 = r[0u];
let _e413 = r[3u];
let _e415 = r[1u];
let _e417 = (_e411 - min(_e413, _e415));
let _e419 = r[2u];
let _e420 = r[3u];
let _e421 = r[1u];
let _e428 = r[0u];
let _e431 = r[0u];
return vec3<f32>(abs((_e419 + ((_e420 - _e421) / ((6f * _e417) + 0.000001f)))), (_e417 / (_e428 + 0.000001f)), _e431);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4364_: bool;
let _e378 = given.uCalm;
let _e379 = (_e378 <= 0f);
phi_4364_ = _e379;
if _e379 {
let _e381 = given.uPull;
phi_4364_ = (_e381 <= 0f);
}
let _e384 = phi_4364_;
if _e384 {
let _e385 = (*c_2);
return _e385;
}
let _e386 = (*c_2);
param = _e386;
let _e387 = gradeToHsv_f((&param));
h = _e387;
let _e389 = given.uArcMid;
let _e391 = given.uArcWide;
let _e393 = h[0u];
let _e401 = h[1u];
let _e404 = h[2u];
param_1 = vec3<f32>(fract((_e389 + (_e391 * sin((6.2831855f * (_e393 - 0.32f)))))), (_e401 * 0.9f), _e404);
let _e406 = gradeToRgb_f((&param_1));
let _e407 = (*c_2);
let _e409 = given.uPull;
(*c_2) = mix(_e407, _e406, vec3(_e409));
let _e412 = (*c_2);
let _e414 = (*c_2);
(*c_2) = mix(_e414, vec3(dot(_e412, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e378));
let _e418 = min(_e378, 0.5f);
let _e419 = (*c_2);
return ((_e419 * (1f - (0.2f * _e418))) + vec3((0.024f * _e418)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e375 = (*turn);
let _e376 = (_e375 * 6.2831855f);
let _e377 = cos(_e376);
let _e378 = (*c_3);
let _e380 = (*c_3);
let _e385 = (*c_3);
return (((_e378 * _e377) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e380) * sin(_e376))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e385)) * (1f - _e377)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e374 = (*c_4);
return dot(_e374, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4745_: f32;
var phi_4746_: vec3<f32>;
var phi_4747_: f32;
let _e378 = (*c_5);
let _e382 = given.uTouch[0u];
(*c_5) = (min(_e378, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e382)));
let _e386 = (*c_5);
let _e389 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e386, vec3((1f + (select(1.1f, 0.7f, (_e389 < 0f)) * _e389)))), vec3<f32>(0f, 0f, 0f));
let _e397 = (*c_5);
param_2 = _e397;
let _e398 = worldLight_f((&param_2));
let _e401 = given.uTouch[3u];
phi_4745_ = _e398;
if (_e401 > 0f) {
let _e403 = (*c_5);
(*c_5) = max((_e403 + vec3((_e401 * (1f - (2f * min(_e398, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e411 = (*c_5);
param_3 = _e411;
let _e412 = worldLight_f((&param_3));
phi_4745_ = _e412;
}
let _e414 = phi_4745_;
let _e416 = given.uToned;
if (_e416 > 0f) {
let _e418 = clamp(_e414, 0f, 1f);
if (_e418 < 0.5f) {
let _e422 = given.uTones[0i];
let _e425 = given.uTones[1i];
phi_4746_ = mix(_e422, _e425, vec3(smoothstep(0f, 0.5f, _e418)));
} else {
let _e431 = given.uTones[1i];
let _e434 = given.uTones[2i];
phi_4746_ = mix(_e431, _e434, vec3(smoothstep(0.5f, 1f, _e418)));
}
let _e439 = phi_4746_;
let _e440 = (*c_5);
(*c_5) = mix(_e440, _e439, vec3(_e416));
}
let _e443 = (*c_5);
param_4 = _e443;
let _e444 = worldLight_f((&param_4));
let _e446 = (*c_5);
let _e449 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e444), _e446, vec3((1f + (select(1.2f, 1f, (_e449 < 0f)) * _e449)))), vec3<f32>(0f, 0f, 0f));
let _e459 = given.uMist[3u];
if (_e459 > 0f) {
let _e462 = (*p_1)[1u];
let _e464 = clamp((0.5f + _e462), 0f, 1f);
let _e466 = given.uMistFrom;
if (_e466 < 0f) {
phi_4747_ = mix(1f, (1f - _e464), -(_e466));
} else {
phi_4747_ = mix(1f, _e464, _e466);
}
let _e473 = phi_4747_;
let _e474 = (*c_5);
let _e476 = given.uMist;
(*c_5) = mix(_e474, _e476.xyz, vec3(clamp((_e459 * mix(1f, (1.4f * _e473), abs(_e466))), 0f, 1f)));
}
let _e485 = (*c_5);
let _e487 = given.uEdge;
let _e488 = (*p_1);
return (_e485 * (1f - (_e487 * smoothstep(0.3f, 1.05f, length((_e488 * vec2<f32>(0.8f, 1.1f)))))));
}
fn brKeyed_f() -> f32 {
let _e374 = given.uKeys;
let _e376 = brOwn;
return ((0.6f * _e374) * step(0.88f, _e376));
}
fn brWindow_f(a: ptr<function, vec2<f32>>, soft: ptr<function, f32>, grow: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var m: vec2<f32>;
var phi_4712_: f32;
let _e378 = (*soft);
let _e380 = (*soft);
let _e381 = (*a);
let _e384 = (*grow);
q_1 = (vec2<f32>(1f, 1f) - smoothstep(vec2(-(_e378)), vec2(_e380), (abs((_e381 - vec2<f32>(0.2f, 0.52f))) - (vec2<f32>(0.3f, 0.44f) * _e384))));
let _e391 = (*a);
m = abs((_e391 - vec2<f32>(0.2f, 0.3f)));
let _e394 = (*soft);
let _e396 = (*soft);
let _e399 = m[0u];
let _e401 = m[1u];
let _e406 = q_1[0u];
let _e408 = q_1[1u];
let _e411 = (*soft);
let _e416 = ((_e406 * _e408) * (1f - (((1f - smoothstep((0.016f - _e394), (0.016f + _e396), min(_e399, _e401))) * 0.02f) / (0.02f + (0.4f * _e411)))));
let _e417 = brSun;
let _e418 = brNight;
let _e419 = (_e417 + _e418);
if (_e419 > 0f) {
let _e421 = (*soft);
let _e423 = (*soft);
let _e424 = (*a);
let _e427 = given.uOwn[7i];
let _e434 = (*grow);
phi_4712_ = mix(_e416, (1f - smoothstep(-(_e421), _e423, (length((_e424 - vec2<f32>(0.2f, (0.2f - (0.1f * min(_e427, 0f)))))) - (0.13f * _e434)))), _e419);
} else {
phi_4712_ = _e416;
}
let _e441 = phi_4712_;
return _e441;
}
fn brStuff_f(was: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, dye: ptr<function, vec3<f32>>, from_: ptr<function, vec3<f32>>, tone: ptr<function, f32>, t: ptr<function, f32>) -> vec3<f32> {
let _e381 = given.uOwn[4i];
let _e382 = max(_e381, 0f);
let _e384 = max(-(_e381), 0f);
if (_e382 > 0f) {
let _e386 = (*n);
let _e387 = (*from_);
let _e388 = dot(_e386, _e387);
let _e389 = (*from_);
let _e391 = (*n);
let _e394 = clamp(reflect(-(_e389), _e391).z, 0f, 1f);
let _e395 = (*dye);
let _e400 = (*tone);
let _e406 = brNight;
let _e409 = brOwn;
let _e413 = brNight;
let _e416 = (*dye);
let _e418 = (*t);
let _e420 = (*t);
let _e422 = (*dye);
let _e427 = (*t);
let _e441 = (*was);
(*was) = mix(_e441, ((((_e395 * (0.3f + ((0.9f * clamp(((_e388 * 0.8f) + 0.2f), 0f, 1f)) * (0.55f + (0.6f * _e400))))) * mix(1f, 0.75f, _e406)) * (0.94f + (0.12f * _e409))) + ((((((_e416 * ((1f - _e413) * 0.28f)) * _e418) * _e420) + (((_e422 * 0.1f) * clamp(-(_e388), 0f, 1f)) * clamp((1.5f * _e427), 0f, 1f))) + (vec3<f32>(1f, 0.98f, 0.95f) * (0.24f * smoothstep(0.75f, 1f, _e394)))) + vec3((0.35f * pow(_e394, 40f))))), vec3(_e382));
}
if (_e384 > 0f) {
let _e445 = (*was);
let _e446 = (*dye);
let _e447 = (*tone);
let _e451 = brNight;
(*was) = mix(_e445, ((_e446 * (0.72f + (0.35f * _e447))) * mix(1f, 0.5f, _e451)), vec3(_e384));
}
let _e456 = (*was);
return _e456;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e374 = (*k);
(*k) = clamp(_e374, 0f, 4f);
let _e376 = (*k);
let _e378 = i32(floor(_e376));
let _e381 = given.uKind[_e378];
let _e386 = given.uKind[min((_e378 + 1i), 4i)];
let _e387 = (*k);
return mix(_e381, _e386, vec3(fract(_e387)));
}
fn brPaint_f(id: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var phi_4545_: vec3<f32>;
let _e378 = given.uOwn[5i];
if (_e378 > 0f) {
let _e381 = (*id)[0u];
let _e383 = (*id)[1u];
let _e385 = (_e381 + (2f * _e383));
param_5 = (_e385 - (floor((_e385 / 5f)) * 5f));
let _e390 = kindColour_f((&param_5));
phi_4545_ = _e390;
} else {
let _e391 = brDye;
param_6 = floor((fract((_e391 * 43.7f)) * 5f));
let _e396 = kindColour_f((&param_6));
phi_4545_ = _e396;
}
let _e398 = phi_4545_;
return _e398;
}
fn pal_f(t_1: ptr<function, f32>, a_1: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e378 = (*a_1);
let _e379 = (*b);
let _e380 = (*c_6);
let _e381 = (*t_1);
let _e383 = (*d);
return (_e378 + (_e379 * cos((((_e380 * _e381) + _e383) * 6.2831855f))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e374 = (*x);
let _e376 = (clamp(_e374, 0f, 1f) * 15f);
let _e378 = i32(floor(_e376));
let _e381 = given.uBands[_e378];
let _e386 = given.uBands[min((_e378 + 1i), 15i)];
return mix(_e381, _e386, fract(_e376));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e379 = (*p_2);
let _e380 = floor(_e379);
let _e381 = (*p_2);
let _e382 = fract(_e381);
f = ((_e382 * _e382) * (vec2<f32>(3f, 3f) - (_e382 * 2f)));
param_7 = _e380;
let _e387 = hash21_f((&param_7));
param_8 = (_e380 + vec2<f32>(1f, 0f));
let _e389 = hash21_f((&param_8));
let _e391 = f[0u];
param_9 = (_e380 + vec2<f32>(0f, 1f));
let _e394 = hash21_f((&param_9));
param_10 = (_e380 + vec2<f32>(1f, 1f));
let _e396 = hash21_f((&param_10));
let _e397 = f[0u];
let _e400 = f[1u];
return mix(mix(_e387, _e389, _e391), mix(_e394, _e396, _e397), _e400);
}
fn brWall_f(a_2: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var phi_4713_: vec3<f32>;
let _e379 = (*a_2);
let _e384 = exp((-1.7f * length(((_e379 - vec2<f32>(0.2f, 0.25f)) * vec2<f32>(1f, 0.8f)))));
let _e386 = mix(vec3<f32>(0.56f, 0.585f, 0.61f), vec3<f32>(0.93f, 0.93f, 0.91f), vec3(_e384));
let _e387 = brSun;
let _e388 = brNight;
phi_4713_ = _e386;
if ((_e387 + _e388) > 0f) {
let _e392 = (*a_2)[1u];
let _e395 = (*a_2);
param_11 = (_e395 * vec2<f32>(2f, 9f));
let _e397 = noise_f((&param_11));
let _e400 = clamp((((_e392 * 1.6f) + 0.15f) + (0.12f * _e397)), 0f, 1f);
let _e403 = given.uKind[0i];
let _e406 = given.uKind[1i];
let _e413 = given.uKind[2i];
let _e422 = given.uKind[4i];
let _e424 = (mix(mix(_e403, _e406, vec3(smoothstep(0f, 0.45f, _e400))), ((_e406 * 0.75f) + (_e413 * 0.1f)), vec3(smoothstep(0.4f, 1f, _e400))) + (_e422 * (0.25f * _e384)));
let _e425 = brSun;
let _e431 = brNight;
phi_4713_ = mix(mix(_e386, _e424, vec3(_e425)), (((_e424 * _e424) * 0.28f) + vec3<f32>(0.012f, 0.012f, 0.012f)), vec3(_e431));
}
let _e435 = phi_4713_;
let _e438 = given.uKind[4i];
let _e441 = brSun;
let _e444 = (*a_2);
param_12 = _e444;
let _e445 = (*soft_1);
param_13 = _e445;
param_14 = 1f;
let _e446 = brWindow_f((&param_12), (&param_13), (&param_14));
return mix(_e435, mix(vec3<f32>(0.97f, 0.975f, 0.965f), ((_e438 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e441)), vec3(_e446));
}
fn brTurnOf_f(id_1: ptr<function, vec2<f32>>) -> f32 {
let _e375 = given.uCue;
let _e379 = (*id_1)[0u];
let _e382 = (*id_1)[1u];
let _e387 = (((1f - _e375) * 1.15f) - fract((((_e379 * 0.29f) + (_e382 * 0.53f)) + 0.1f)));
return (_e375 * exp(((-(_e387) * _e387) * 30f)));
}
fn brAngle_f(id_2: ptr<function, vec2<f32>>) -> f32 {
let _e375 = (*id_2)[0u];
let _e378 = (*id_2)[1u];
let _e382 = fract((((_e375 * 0.382f) + (_e378 * 0.236f)) + 0.17f));
return (_e382 * 1.0471976f);
}
fn brKind_f(id_3: ptr<function, vec2<f32>>) -> f32 {
let _e375 = (*id_3)[0u];
let _e377 = (*id_3)[1u];
let _e379 = (_e375 + (2f * _e377));
return (_e379 - (floor((_e379 / 4f)) * 4f));
}
fn brLean_f(id_4: ptr<function, vec2<f32>>) -> f32 {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var phi_4602_: f32;
var phi_4603_: f32;
var phi_4604_: f32;
let _e376 = (*id_4);
param_15 = _e376;
let _e377 = brKind_f((&param_15));
if (_e377 < 0.5f) {
let _e380 = given.uDrone;
phi_4604_ = -(_e380);
} else {
if (_e377 < 1.5f) {
let _e384 = given.uPad;
phi_4603_ = _e384;
} else {
if (_e377 < 2.5f) {
let _e387 = given.uTexture;
phi_4602_ = -(_e387);
} else {
let _e390 = given.uPhrase;
phi_4602_ = _e390;
}
let _e392 = phi_4602_;
phi_4603_ = _e392;
}
let _e394 = phi_4603_;
phi_4604_ = _e394;
}
let _e396 = phi_4604_;
let _e397 = (*id_4);
param_16 = _e397;
let _e398 = brAngle_f((&param_16));
let _e402 = given.uTime;
let _e408 = given.uCue;
return ((0.5f + (0.5f * cos(((((_e398 * 6f) + 1.1f) + (0.45f * sin((_e402 * 0.045f)))) + ((2.4f * _e408) * (1f - _e408)))))) + (0.38f * _e396));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_368_: bool;
var phi_375_: bool;
var phi_382_: bool;
let _e375 = (*uv)[0u];
let _e376 = (_e375 < 0f);
phi_368_ = _e376;
if !(_e376) {
let _e378 = (*uv)[0u];
phi_368_ = (_e378 > 1f);
}
let _e381 = phi_368_;
phi_375_ = _e381;
if !(_e381) {
let _e384 = (*uv)[1u];
phi_375_ = (_e384 < 0f);
}
let _e387 = phi_375_;
phi_382_ = _e387;
if !(_e387) {
let _e390 = (*uv)[1u];
phi_382_ = (_e390 > 1f);
}
let _e393 = phi_382_;
if _e393 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e394 = (*uv);
let _e395 = textureSample(uMapT, uMapS, _e394);
return _e395;
}
fn brDome_f(p_3: ptr<function, vec2<f32>>, ray: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, hit: ptr<function, vec3<f32>>, here: ptr<function, vec2<f32>>) -> vec3<f32> {
var nrm: vec3<f32>;
var r1_: vec3<f32>;
var rel: vec2<f32>;
var on: vec2<f32>;
var pc: vec4<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var g: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var phi_4714_: vec3<f32>;
var phi_4715_: f32;
var phi_4716_: vec3<f32>;
var phi_4717_: vec3<f32>;
var phi_4719_: vec3<f32>;
var phi_4720_: f32;
var phi_4721_: vec3<f32>;
let _e406 = (*hit);
let _e409 = (*hit)[2u];
let _e410 = brCap;
let _e415 = normalize(vec3<f32>(_e406.x, _e406.y, (_e409 / _e410)));
nrm = _e415;
let _e416 = (*ray);
let _e417 = reflect(_e416, _e415);
r1_ = _e417;
let _e418 = (*ray);
let _e421 = clamp(-(dot(_e418, _e415)), 0f, 1f);
let _e422 = (1f - _e421);
let _e423 = brMid;
let _e424 = (*here);
rel = (_e423 - _e424);
let _e427 = rel[1u];
let _e431 = rel[0u];
let _e432 = brHigh;
on = (vec2<f32>(_e431, -(_e432)) / vec2((max(_e427, 0.5f) * 0.6896551f)));
let _e438 = on[0u];
let _e441 = given.uRes[1u];
let _e445 = given.uRes[0u];
let _e449 = on[1u];
let _e451 = brSky;
param_17 = vec2<f32>((((_e438 * _e441) / _e445) + 0.5f), clamp((-(_e449) / (_e451 + 0.5f)), 0f, 1f));
let _e456 = piece_f((&param_17));
pc = _e456;
let _e458 = pc[3u];
let _e460 = given.uEnergy;
let _e464 = clamp((_e458 * (0.6f + (0.5f * _e460))), 0f, 1f);
let _e465 = pc[3u];
if (_e465 > 0.01f) {
let _e468 = pc[3u];
phi_4714_ = (_e456.xyz / vec3(_e468));
} else {
phi_4714_ = vec3<f32>(0.5f, 0.5f, 0.5f);
}
let _e472 = phi_4714_;
let _e475 = mix(vec3(dot(_e472, vec3<f32>(0.3f, 0.6f, 0.1f))), _e472, vec3<f32>(0.8f, 0.8f, 0.8f));
let _e476 = brGrain;
let _e478 = brId[_e476];
param_18 = _e478;
let _e479 = brLean_f((&param_18));
let _e482 = given.uLow;
let _e485 = rel[1u];
let _e487 = rel[0u];
let _e491 = given.uTime;
param_19 = _e478;
let _e497 = brTurnOf_f((&param_19));
let _e499 = ((mix(0.68f, 1.03f, _e479) + ((0.06f * (0.4f + _e482)) * sin((((_e485 * 0.35f) + (_e487 * 0.2f)) + (_e491 * 0.13f))))) + (0.25f * _e497));
let _e500 = (*hit);
let _e502 = (*rd);
let _e504 = (*hit)[2u];
let _e507 = (*rd)[2u];
let _e511 = brRad;
let _e513 = ((_e500.xy - ((_e502.xy * _e504) / vec2(_e507))) / vec2(_e511));
g = _e513;
let _e514 = length(_e513);
let _e516 = (*p_3)[0u];
let _e518 = g[0u];
let _e521 = brSky;
let _e523 = (*p_3)[1u];
let _e526 = g[1u];
param_20 = ((vec2<f32>((_e516 + (0.05f * _e518)), ((_e521 - _e523) + (0.06f * _e526))) * vec2<f32>(0.6896551f, 0.6896551f)) * 1.3f);
param_21 = 0.16f;
let _e532 = brWall_f((&param_20), (&param_21));
if (_e514 < 1f) {
let _e535 = g[1u];
phi_4715_ = (0.86f - (0.1f * _e535));
} else {
phi_4715_ = 1f;
}
let _e539 = phi_4715_;
let _e547 = g[1u];
let _e554 = on[0u];
param_22 = (((_e554 * _e441) / _e445) + 0.5f);
let _e558 = band_f((&param_22));
let _e562 = given.uMic;
let _e575 = (*hit)[2u];
let _e578 = brOwn;
let _e583 = on[0u];
let _e586 = given.uHigh;
param_23 = ((((((1.3f * _e422) + (0.5f * _e575)) + (0.15f * _e578)) + (_e479 * 0.6f)) + _e583) + (0.25f * _e586));
param_24 = vec3<f32>(1f, 1f, 1f);
param_25 = vec3<f32>(0.06f, 0.045f, 0.065f);
param_26 = vec3<f32>(1f, 1f, 1f);
param_27 = vec3<f32>(0f, 0.33f, 0.62f);
let _e589 = pal_f((&param_23), (&param_24), (&param_25), (&param_26), (&param_27));
let _e590 = (((((_e532 * _e499) * _e539) + vec3(((((0.4f * _e499) * (1f - smoothstep(0f, 0.5f, abs((_e514 - 0.62f))))) * smoothstep(0.1f, 1f, (-(_e547) / max(_e514, 0.05f)))) * (((1f + _e464) + (0.9f * _e558)) + _e562)))) * (1f - (0.38f * (1f - smoothstep(0f, 0.16f, abs((_e514 - 0.97f))))))) * _e589);
let _e597 = vec3((_e464 * 0.7f));
let _e600 = given.uTone;
let _e609 = (mix(_e590, (((_e590 * 0.9f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e475 * 1.25f))), _e597) * (1f - (((0.42f + (0.2f * _e600)) * smoothstep(0.5f, 0.95f, _e422)) * (1f - smoothstep(0.9f, 1.05f, _e422)))));
let _e610 = brNight;
phi_4716_ = _e609;
if (_e610 > 0f) {
let _e616 = brNight;
phi_4716_ = mix(_e609, (_e609 * (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e475 * (1.2f * _e464)))), vec3(_e616));
}
let _e620 = phi_4716_;
let _e623 = given.uOwn[5i];
phi_4717_ = _e620;
if (_e623 != 0f) {
let _e626 = brNight;
param_28 = _e478;
let _e631 = brPaint_f((&param_28));
phi_4717_ = mix(_e620, (((_e620 * 0.8f) + vec3((0.12f * (1f - _e626)))) * (vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e631, _e475, vec3((_e464 * 0.6f))) * 1.35f))), vec3(abs(_e623)));
}
let _e642 = phi_4717_;
let _e645 = given.uOwn[4i];
let _e646 = (_e645 != 0f);
phi_4719_ = _e642;
if _e646 {
let _e652 = given.uKind[1i];
let _e653 = brSun;
param_29 = _e478;
let _e657 = brPaint_f((&param_29));
let _e662 = nrm[0u];
let _e664 = nrm[2u];
let _e666 = nrm[1u];
param_30 = _e642;
param_31 = vec3<f32>(_e662, _e664, -(_e666));
param_32 = mix(mix(mix((vec3<f32>(0.93f, 0.91f, 0.88f) * (0.75f + (0.3f * _e479))), _e652, vec3((0.6f * _e653))), _e657, vec3(abs(_e623))), _e475, _e597);
param_33 = vec3<f32>(0.30151135f, 0.90453404f, 0.30151135f);
param_34 = (_e499 * 0.9f);
param_35 = _e422;
let _e671 = brStuff_f((&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
phi_4719_ = _e671;
}
let _e673 = phi_4719_;
let _e677 = (0.1f + (((0.6f * _e422) * _e422) * _e422));
phi_4720_ = _e677;
if _e646 {
phi_4720_ = (_e677 * (1f - (0.75f * abs(_e645))));
}
let _e683 = phi_4720_;
let _e686 = given.uKind[1i];
let _e687 = brSun;
let _e692 = brNight;
let _e696 = r1_[2u];
let _e702 = mix(_e673, (mix(mix(vec3<f32>(0.8f, 0.82f, 0.83f), _e686, vec3(_e687)), ((_e686 * 0.3f) * _e686), vec3(_e692)) * (0.6f + (0.4f * _e696))), vec3((_e683 * 0.8f)));
let _e704 = r1_[1u];
phi_4721_ = _e702;
if (_e704 > 0.02f) {
let _e707 = r1_[1u];
let _e711 = brPx;
let _e717 = given.uMid;
param_36 = ((_e417.xz / vec2(_e707)) * vec2<f32>(1.25f, 1f));
param_37 = (0.045f + (1.5f * _e711));
param_38 = ((1f + (0.4f * _e464)) + (0.15f * _e717));
let _e720 = brWindow_f((&param_36), (&param_37), (&param_38));
let _e725 = brKeyed_f();
phi_4721_ = mix(_e702, vec3<f32>(1f, 0.995f, 0.97f), vec3((((_e720 * clamp((((0.6f + (0.3f * _e600)) + (0.3f * _e464)) + _e725), 0f, 1f)) * (1f - (0.85f * max(-(_e645), 0f)))) * (1f - (0.9f * max(_e645, 0f))))));
}
let _e741 = phi_4721_;
let _e742 = brGlint;
let _e745 = given.uKind[4i];
return (_e741 + (((vec3<f32>(0.12f, 0.12f, 0.12f) + (_e745 * 0.36f)) * _e742) * (1.4f - _e421)));
}
fn brFit_f(rad: ptr<function, f32>, m_1: ptr<function, vec2<f32>>, dye_1: ptr<function, f32>) -> f32 {
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var phi_938_: bool;
let _e380 = given.uOwn[2i];
let _e381 = max(_e380, 0f);
let _e382 = (0.72f * _e381);
let _e383 = (*dye_1);
let _e385 = fract((_e383 * 71.3f));
let _e388 = (*dye_1);
let _e395 = (*rad);
(*rad) = (_e395 * (smoothstep((_e382 - 0.02f), (_e382 + 0.01f), (_e388 + (0.03f * _e381))) * (1f - (0.1f * _e381))));
let _e402 = given.uOwn[6i];
let _e405 = (*rad);
(*rad) = (_e405 * mix(1f, (0.3f + ((0.7f * _e385) * _e385)), max(_e402, 0f)));
let _e408 = given.uVar;
let _e409 = (_e408 < 0.5f);
phi_938_ = _e409;
if _e409 {
let _e412 = given.uOwn[7i];
phi_938_ = (_e412 < 0f);
}
let _e415 = phi_938_;
if _e415 {
let _e416 = (*m_1);
let _e417 = brShore;
let _e419 = brScale;
let _e420 = ((_e416 - _e417) * _e419);
let _e426 = given.uOwn[7i];
param_39 = ((_e420 * 3.1f) + vec2<f32>(40f, 40f));
let _e432 = noise_f((&param_39));
param_40 = (_e420 * 9f);
let _e436 = noise_f((&param_40));
let _e444 = (*rad);
(*rad) = (_e444 * smoothstep(0f, 0.03f, (((((mix(1.4f, 0.33f, -(_e426)) - length(((_e420 * vec2<f32>(0.72f, 1f)) - vec2<f32>(-0.06f, 0.02f)))) + (0.13f * _e432)) + (0.06f * _e436)) - 0.1f) + (0.07f * (_e385 - 0.5f)))));
}
let _e446 = (*rad);
let _e447 = brFoam;
return (_e446 * (1f + (0.1f * _e447)));
}
fn brDeep_f(k_1: ptr<function, i32>, b_1: ptr<function, vec2<f32>>) -> f32 {
var d_1: vec3<f32>;
var phi_4543_: f32;
var phi_4544_: f32;
let _e376 = (*b_1);
let _e378 = brWay[0i];
let _e381 = (*b_1);
let _e383 = brWay[1i];
let _e386 = (*b_1);
let _e388 = brWay[2i];
let _e394 = brWay[0i][2u];
let _e397 = brWay[1i][2u];
let _e400 = brWay[2i][2u];
d_1 = (vec3<f32>(dot(_e376, _e378.xy), dot(_e381, _e383.xy), dot(_e386, _e388.xy)) - vec3<f32>(_e394, _e397, _e400));
let _e403 = (*k_1);
if (_e403 == 0i) {
let _e406 = d_1[0u];
let _e408 = d_1[1u];
phi_4544_ = min(_e406, _e408);
} else {
let _e410 = (*k_1);
if (_e410 == 1i) {
let _e413 = d_1[0u];
let _e416 = d_1[2u];
phi_4543_ = min(-(_e413), _e416);
} else {
let _e419 = d_1[1u];
let _e422 = d_1[2u];
phi_4543_ = min(-(_e419), -(_e422));
}
let _e426 = phi_4543_;
phi_4544_ = _e426;
}
let _e428 = phi_4544_;
return _e428;
}
fn brWave_f(x_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e374 = (*x_1);
(*x_1) = ((fract(_e374) * 2f) - vec2<f32>(1f, 1f));
let _e378 = (*x_1);
let _e380 = (*x_1);
return ((_e378 * 4f) * (abs(_e380) - vec2<f32>(1f, 1f)));
}
fn brBend_f(c_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_41: vec2<f32>;
var param_42: vec2<f32>;
let _e376 = (*c_7);
let _e377 = (*c_7);
param_41 = ((_e377.yx * 0.0493f) + vec2<f32>(0.064f, 0.318f));
let _e381 = brWave_f((&param_41));
let _e384 = (*c_7);
param_42 = ((_e384.yx * 0.1321f) + vec2<f32>(0.493f, 0.111f));
let _e388 = brWave_f((&param_42));
return ((_e376 + (_e381 * 1.1f)) + (_e388 * 0.5f));
}
fn brFind_f(w: ptr<function, vec2<f32>>) {
var other: vec2<f32>;
var param_43: vec2<f32>;
var param_44: i32;
var param_45: vec2<f32>;
var q_2: vec2<f32>;
var c_8: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: i32;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var e: vec2<f32>;
var phi_4546_: i32;
var phi_4547_: i32;
var phi_1225_: bool;
var phi_1254_: bool;
var phi_4551_: f32;
var phi_4554_: f32;
var phi_1328_: bool;
var phi_4562_: f32;
var phi_4565_: f32;
var phi_1408_: bool;
var phi_4569_: f32;
var phi_4567_: f32;
var phi_4578_: f32;
var phi_4579_: f32;
var phi_1550_: bool;
brOff = 1000f;
brRad = 0.5f;
let _e389 = (*w);
brMid = _e389;
brOwn = 0.5f;
brGlint = 0f;
brGrain = 0i;
brDye = 0.5f;
brNext = 1000f;
other = vec2<f32>(1000f, 1000f);
let _e390 = (*w);
param_43 = _e390;
let _e391 = brBend_f((&param_43));
phi_4546_ = 0i;
loop {
let _e393 = phi_4546_;
if (_e393 < 3i) {
param_44 = _e393;
param_45 = _e391;
let _e395 = brDeep_f((&param_44), (&param_45));
if (_e395 < -1.1f) {
continue;
}
let _e397 = (*w);
let _e399 = brTurn[_e393];
q_2 = (_e397 * _e399);
let _e401 = brLong;
let _e403 = q_2[1u];
q_2[1u] = (_e403 * _e401);
let _e405 = q_2[1u];
phi_4547_ = 0i;
loop {
let _e409 = phi_4547_;
if (_e409 < 4i) {
let _e412 = brFoam;
let _e415 = brLong;
let _e417 = (((_e395 > 1.35f) && (_e412 == 0f)) && (_e415 == 1f));
phi_1225_ = _e417;
if _e417 {
let _e420 = given.uOwn[2i];
phi_1225_ = (_e420 <= 0f);
}
let _e423 = phi_1225_;
let _e424 = brMost;
if (_e409 >= select(_e424, 2i, _e423)) {
break;
}
let _e429 = (floor((_e405 * 1.1547005f)) + f32((_e409 & 1i)));
let _e434 = (0.5f * (_e429 - (floor((_e429 / 2f)) * 2f)));
let _e435 = brSlipK;
let _e436 = (_e393 == _e435);
phi_1254_ = _e436;
if _e436 {
let _e438 = brSlip[2u];
phi_1254_ = (_e429 == _e438);
}
let _e441 = phi_1254_;
let _e443 = q_2[0u];
if _e441 {
let _e445 = q_2[0u];
let _e447 = brSlip[0u];
let _e451 = brGo;
phi_4551_ = ((1f - smoothstep(-4f, 4f, (_e445 - _e447))) * _e451);
} else {
phi_4551_ = 0f;
}
let _e454 = phi_4551_;
let _e455 = ((_e443 - _e434) - _e454);
let _e457 = floor((_e455 + 0.5f));
phi_4554_ = _e457;
if (_e409 > 1i) {
phi_4554_ = (_e457 + select(-1f, 1f, (_e455 > _e457)));
}
let _e463 = phi_4554_;
c_8 = vec2<f32>((_e463 + _e434), (_e429 * 0.8660254f));
if _e441 {
let _e468 = c_8[0u];
let _e470 = brSlip[0u];
let _e474 = brGo;
let _e476 = c_8[0u];
c_8[0u] = (_e476 + ((1f - smoothstep(-4f, 4f, (_e468 - _e470))) * _e474));
}
let _e478 = brSlipK;
let _e479 = (_e393 == _e478);
phi_1328_ = _e479;
if _e479 {
let _e480 = brHome;
phi_1328_ = (abs((_e429 - _e480)) < 3.5f);
}
let _e485 = phi_1328_;
if _e485 {
phi_4562_ = 0.5f;
} else {
let _e488 = brId[_e393];
param_46 = ((vec2<f32>(_e463, _e429) + (_e488 * 37f)) + vec2<f32>(400f, 400f));
let _e492 = hash21_f((&param_46));
phi_4562_ = _e492;
}
let _e494 = phi_4562_;
if (_e494 < 0.005f) {
continue;
}
let _e498 = brId[_e393];
param_47 = ((vec2<f32>(_e463, _e429) + (_e498 * 37f)) + vec2<f32>(400f, 400f));
let _e502 = hash21_f((&param_47));
let _e503 = brTurn[_e393];
let _e505 = c_8[0u];
let _e507 = c_8[1u];
let _e508 = brLong;
let _e511 = (_e503 * vec2<f32>(_e505, (_e507 / _e508)));
if (_e395 > 1.5f) {
phi_4565_ = 0.49f;
} else {
param_48 = _e511;
let _e513 = brBend_f((&param_48));
param_49 = _e393;
param_50 = _e513;
let _e514 = brDeep_f((&param_49), (&param_50));
phi_4565_ = (0.49f * smoothstep(0.25f, 0.3f, _e514));
}
let _e518 = phi_4565_;
let _e519 = brGo;
let _e521 = brFoam;
let _e523 = ((_e519 < 1f) || (_e521 != 0f));
phi_1408_ = _e523;
if !(_e523) {
let _e527 = given.uOwn[7i];
phi_1408_ = (_e527 < 0f);
}
let _e530 = phi_1408_;
phi_4569_ = _e518;
if _e530 {
param_51 = _e518;
param_52 = _e511;
param_53 = _e502;
let _e531 = brFit_f((&param_51), (&param_52), (&param_53));
phi_4569_ = _e531;
}
let _e533 = phi_4569_;
let _e534 = brLong;
if (_e534 == 1f) {
let _e536 = (*w);
phi_4567_ = length((_e536 - _e511));
} else {
let _e539 = q_2;
let _e540 = c_8;
phi_4567_ = length((_e539 - _e540));
}
let _e544 = phi_4567_;
let _e545 = (_e544 - _e533);
let _e546 = brFoam;
let _e548 = (_e533 > 0.02f);
let _e550 = brOff;
let _e553 = brNext;
if ((((_e546 != 0f) && _e548) && (_e545 >= _e550)) && (_e545 < _e553)) {
brNext = _e545;
other = _e511;
}
let _e556 = brOff;
if (_e548 && (_e545 < _e556)) {
let _e559 = brFoam;
let _e561 = brOff;
if ((_e559 != 0f) && (_e561 < 100f)) {
let _e564 = brOff;
brNext = _e564;
let _e565 = brMid;
other = _e565;
}
brOff = _e545;
brMid = _e511;
brRad = _e533;
brOwn = _e494;
brGrain = _e393;
brGlint = 0f;
brDye = _e502;
let _e566 = brSlipK;
if (_e393 == _e566) {
let _e568 = c_8;
let _e569 = brSlip;
let _e571 = (_e568 - _e569.xy);
e = _e571;
if _e441 {
let _e573 = e[0u];
let _e575 = e[0u];
phi_4578_ = (smoothstep(-24f, 0f, _e573) * (1f - smoothstep(-1f, 2f, _e575)));
} else {
phi_4578_ = 0f;
}
let _e580 = phi_4578_;
let _e582 = brSlip[3u];
let _e583 = brGo;
if _e441 {
phi_4579_ = 0f;
} else {
let _e592 = e[1u];
phi_4579_ = ((0.62f * exp((-0.045f * dot(_e571, _e571)))) * clamp((_e592 * 0.9f), -0.8f, 1f));
}
let _e597 = phi_4579_;
brGlint = ((_e582 * (2.2f - (1.2f * _e583))) * (_e580 + _e597));
}
}
continue;
} else {
break;
}
continuing {
phi_4547_ = (_e409 + 1i);
}
}
if (_e395 > 1.1f) {
break;
}
continue;
} else {
break;
}
continuing {
phi_4546_ = (_e393 + 1i);
}
}
let _e603 = brFoam;
let _e604 = (_e603 != 0f);
phi_1550_ = _e604;
if _e604 {
let _e606 = other[0u];
phi_1550_ = (_e606 < 100f);
}
let _e609 = phi_1550_;
if _e609 {
let _e610 = other;
let _e611 = brMid;
let _e612 = (_e610 - _e611);
let _e614 = max(length(_e612), 0.001f);
let _e615 = brMid;
let _e618 = (*w);
brNext = (dot((((_e615 + _e610) * 0.5f) - _e618), (_e612 / vec2(_e614))) / max((0.5f * _e614), 0.001f));
}
return;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e374 = (*n_1);
return fract((sin((_e374 * 127.1f)) * 43758.547f));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e374 = (*a_3);
let _e375 = cos(_e374);
let _e376 = (*a_3);
let _e377 = sin(_e376);
return mat2x2<f32>(vec2<f32>(_e375, -(_e377)), vec2<f32>(_e377, _e375));
}
fn brMidway_f(a_4: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e375 = (*a_4);
let _e376 = (*b_2);
let _e378 = (*a_4);
let _e379 = (*b_2);
let _e384 = ((_e375 - _e376) / vec2(max(length((_e378 - _e379)), 0.001f)));
let _e385 = (*a_4);
let _e386 = (*b_2);
return vec3<f32>(_e384.x, _e384.y, dot(((_e385 + _e386) * 0.5f), _e384));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_54: vec2<f32>;
var param_55: vec2<f32>;
let _e376 = (*p_4);
param_54 = _e376;
let _e377 = hash21_f((&param_54));
let _e378 = (*p_4);
param_55 = ((_e378 + vec2(_e377)) + vec2<f32>(17.3f, 17.3f));
let _e382 = hash21_f((&param_55));
return vec2<f32>(_e377, _e382);
}
fn brGrains_f(w_1: ptr<function, vec2<f32>>) {
var param_56: vec2<f32>;
var creep: vec2<f32>;
var best: vec3<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var mid: vec2<f32>;
var param_66: f32;
var phi_4537_: i32;
var phi_4538_: i32;
let _e388 = (*w_1);
param_56 = _e388;
let _e389 = brBend_f((&param_56));
let _e390 = brCell;
let _e394 = brGrow;
let _e398 = given.uTravel;
let _e399 = (_e398 * 0.013f);
let _e403 = (vec2<f32>(sin(_e399), cos(_e399)) * (3.4f * min(_e394, 1f)));
creep = _e403;
best = vec3<f32>(1000000000f, 1000000000f, 1000000000f);
phi_4537_ = 0i;
loop {
let _e405 = phi_4537_;
if (_e405 < 9i) {
let _e418 = (floor((_e389 / vec2(_e390))) + vec2<f32>(f32((_e405 - (i32(floor((f32(_e405) / f32(3i)))) * 3i))), f32((_e405 / 3i))));
let _e419 = (_e418 - vec2<f32>(1f, 1f));
param_57 = (_e418 + vec2<f32>(30.7f, 30.7f));
let _e421 = hash22_f((&param_57));
let _e423 = (_e421 - vec2<f32>(0.5f, 0.5f));
let _e426 = brCell;
let _e432 = creep[1u];
let _e434 = creep[0u];
let _e439 = ((((_e418 + vec2<f32>(-0.5f, -0.5f)) + (_e423 * 0.74f)) * _e426) + vec2<f32>(dot(_e423, _e403), dot((_e421.yx - vec2<f32>(0.5f, 0.5f)), vec2<f32>(_e432, -(_e434)))));
let _e440 = (_e389 - _e439);
let _e441 = dot(_e440, _e440);
let _e443 = best[0u];
if (_e441 < _e443) {
let _e445 = best;
best = vec3<f32>(_e441, _e445.x, _e445.y);
let _e451 = brSite[1i];
brSite[2i] = _e451;
let _e454 = brId[1i];
brId[2i] = _e454;
let _e457 = brSite[0i];
brSite[1i] = _e457;
let _e459 = brId[0i];
brId[1i] = _e459;
brSite[0i] = _e439;
brId[0i] = _e419;
} else {
let _e461 = best[1u];
if (_e441 < _e461) {
let _e463 = best[0u];
let _e464 = best[1u];
best = vec3<f32>(_e463, _e441, _e464);
let _e467 = brSite[1i];
brSite[2i] = _e467;
let _e470 = brId[1i];
brId[2i] = _e470;
brSite[1i] = _e439;
brId[1i] = _e419;
} else {
let _e473 = best[2u];
if (_e441 < _e473) {
best[2u] = _e441;
brSite[2i] = _e439;
brId[2i] = _e419;
}
}
}
continue;
} else {
break;
}
continuing {
phi_4537_ = (_e405 + 1i);
}
}
let _e479 = given.uTime;
let _e480 = (_e479 * 0.07692308f);
let _e486 = fract(_e480);
let _e492 = brSite[0i];
param_58 = _e492;
let _e494 = brSite[1i];
param_59 = _e494;
let _e495 = brMidway_f((&param_58), (&param_59));
brWay[0i] = _e495;
let _e497 = brSite[0i];
param_60 = _e497;
let _e499 = brSite[2i];
param_61 = _e499;
let _e500 = brMidway_f((&param_60), (&param_61));
brWay[1i] = _e500;
let _e502 = brSite[1i];
param_62 = _e502;
let _e503 = brSite[2i];
param_63 = _e503;
let _e504 = brMidway_f((&param_62), (&param_63));
brWay[2i] = _e504;
brSlipK = -1i;
brSlip = vec4<f32>(0f, 0f, 0f, 0f);
phi_4538_ = 0i;
loop {
let _e507 = phi_4538_;
if (_e507 < 3i) {
let _e510 = brId[_e507];
param_64 = _e510;
let _e511 = brAngle_f((&param_64));
param_65 = _e511;
let _e512 = rot_f((&param_65));
brTurn[_e507] = _e512;
let _e514 = brId[_e507];
let _e515 = brSlipId;
if all((_e514 == _e515)) {
brSlipK = _e507;
let _e518 = brSlipId;
let _e520 = brCell;
let _e522 = brTurn[_e507];
mid = (((_e518 + vec2<f32>(0.5f, 0.5f)) * _e520) * _e522);
let _e524 = brLong;
let _e526 = mid[1u];
mid[1u] = (_e526 * _e524);
let _e528 = mid[1u];
brHome = floor((_e528 * 1.1547005f));
let _e531 = brHome;
param_66 = (floor((_e480 - (floor((_e480 / 400f)) * 400f))) + 3f);
let _e533 = hash11_f((&param_66));
let _e537 = ((_e531 + floor((5f * _e533))) - 2f);
let _e539 = mid[0u];
let _e540 = brFrom;
let _e543 = given.uHits;
brSlip = vec4<f32>(((_e539 + _e540) + (26f * (1f - _e543))), (_e537 * 0.8660254f), _e537, ((smoothstep(0f, 0.04f, _e486) * (1f - smoothstep(0.97f, 1f, _e486))) * _e543));
}
continue;
} else {
break;
}
continuing {
phi_4538_ = (_e507 + 1i);
}
}
return;
}
fn brLow_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_67: vec2<f32>;
var param_68: f32;
var ray_1: vec3<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: i32;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var hit_1: vec3<f32>;
var param_80: vec2<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var phi_4736_: vec3<f32>;
var phi_4735_: vec3<f32>;
var phi_4726_: vec3<f32>;
var phi_4725_: f32;
var phi_4724_: vec2<f32>;
var phi_4723_: i32;
var phi_4740_: vec3<f32>;
var phi_4739_: f32;
var phi_4738_: vec2<f32>;
var phi_4728_: vec3<f32>;
var phi_4727_: f32;
var phi_4733_: vec3<f32>;
var phi_4734_: vec3<f32>;
let _e397 = brGrow;
brCell = (13f * _e397);
brScale = 0.03f;
let _e399 = brSky;
let _e401 = (*p_5)[1u];
let _e402 = (_e399 - _e401);
let _e404 = (*p_5)[0u];
let _e405 = -(_e402);
param_67 = ((vec2<f32>(_e404, _e405) * vec2<f32>(0.6896551f, 0.6896551f)) * 1.3f);
param_68 = 0.05f;
let _e409 = brWall_f((&param_67), (&param_68));
if (_e402 < 0.002f) {
return _e409;
}
let _e411 = (*p_5)[0u];
let _e413 = normalize(vec3<f32>(_e411, 1.45f, _e405));
ray_1 = _e413;
let _e414 = brHigh;
let _e415 = (_e414 / _e402);
let _e416 = (1f / _e415);
let _e419 = given.uRes[1u];
brPx = (_e415 / _e419);
let _e421 = brGrow;
let _e424 = brGrow;
let _e429 = given.uTime;
let _e437 = (vec2<f32>((10.5f - (6.5f * _e421)), ((19.5f * _e424) - 16.5f)) + vec2<f32>((0.4f * sin((_e429 * 0.011f))), (0.3f * sin((_e429 * 0.014f)))));
let _e438 = (*p_5)[0u];
let _e441 = ((vec2<f32>(_e438, 1.45f) * _e415) + _e437);
brSlipId = vec2<f32>(-1f, 1f);
brFrom = 4f;
brMost = 2i;
param_69 = _e441;
brGrains_f((&param_69));
param_70 = _e441;
let _e442 = brBend_f((&param_70));
param_71 = 0i;
param_72 = _e442;
let _e443 = brDeep_f((&param_71), (&param_72));
let _e445 = brHigh;
let _e448 = (((_e415 * _e415) / (_e419 * _e445)) * 2f);
let _e450 = (*p_5)[0u];
param_73 = ((vec2<f32>(_e450, _e402) * vec2<f32>(0.6896551f, 0.6896551f)) * 1.3f);
param_74 = 0.14f;
let _e454 = brWall_f((&param_73), (&param_74));
let _e456 = brId[0i];
param_75 = _e456;
let _e457 = brLean_f((&param_75));
let _e458 = smoothstep(0.006f, 0.02f, _e416);
let _e461 = brId[0i];
param_76 = _e461;
let _e462 = brTurnOf_f((&param_76));
let _e472 = ((_e454 * (mix(0.84f, 1.06f, mix(0.5f, _e457, _e458)) + (0.25f * _e462))) * (1f - ((0.12f * (1f - smoothstep(0f, (_e448 + 0.70000005f), _e443))) * _e458)));
let _e475 = given.uOwn[0i];
let _e479 = smoothstep(0.022f, 0.036f, (_e416 * mix(1f, 1.5f, max(_e475, 0f))));
let _e482 = given.uOwn[2i];
phi_4736_ = _e472;
if (_e482 > 0f) {
let _e484 = (*p_5)[0u];
param_77 = ((vec2<f32>(_e484, _e402) * vec2<f32>(0.6896551f, 0.6896551f)) * 1.3f);
param_78 = 0.12f;
let _e488 = brWall_f((&param_77), (&param_78));
phi_4736_ = mix(_e472, (_e488 * 0.92f), vec3(_e482));
}
let _e493 = phi_4736_;
let _e494 = brSun;
phi_4735_ = _e493;
if (_e494 > 0f) {
let _e498 = given.uKind[0i];
let _e503 = brSun;
phi_4735_ = mix(_e493, (_e493 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e498 * 0.8f)), vec3<f32>(0.5f, 0.5f, 0.5f))), vec3(_e503));
}
let _e507 = phi_4735_;
phi_4734_ = _e507;
if (_e479 > 0f) {
phi_4726_ = vec3<f32>(0f, 0f, 0f);
phi_4725_ = 1f;
phi_4724_ = vec2<f32>(1000f, 1000f);
phi_4723_ = 0i;
loop {
let _e510 = phi_4726_;
let _e512 = phi_4725_;
let _e514 = phi_4724_;
let _e516 = phi_4723_;
phi_4728_ = _e510;
phi_4727_ = _e512;
if (_e516 < 4i) {
let _e518 = brCap;
let _e524 = ((0.48f * _e518) * (1f - ((f32(_e516) + 0.35f) * 0.25f)));
let _e527 = ray_1[2u];
let _e532 = (_e441 - ((_e413.xy / vec2(-(_e527))) * _e524));
param_79 = _e532;
brFind_f((&param_79));
let _e533 = brOff;
let _e535 = brMid;
if ((_e533 > 0.7f) || all((_e535 == _e514))) {
phi_4740_ = _e510;
phi_4739_ = _e512;
phi_4738_ = _e514;
continue;
}
let _e539 = brMid;
let _e540 = brCap;
let _e542 = (_e413 / vec3<f32>(1f, 1f, _e540));
let _e543 = brMid;
let _e544 = (_e532 - _e543);
let _e545 = brCap;
let _e549 = vec3<f32>(_e544.x, _e544.y, (_e524 / _e545));
let _e550 = dot(_e542, _e542);
let _e551 = dot(_e549, _e542);
let _e557 = sqrt(max((dot(_e549, _e549) - ((_e551 * _e551) / _e550)), 0f));
let _e558 = brPx;
let _e561 = brPx;
let _e563 = brRad;
let _e566 = (1f - smoothstep((_e558 * -0.8f), (_e561 * 0.8f), (_e557 - _e563)));
if (_e566 <= 0f) {
phi_4740_ = _e510;
phi_4739_ = _e512;
phi_4738_ = _e539;
continue;
}
let _e568 = brRad;
let _e569 = brRad;
let _e580 = (_e549 - ((_e542 * (_e551 + sqrt((_e550 * max(((_e568 * _e569) - (_e557 * _e557)), 0f))))) / vec3(_e550)));
hit_1 = _e580;
let _e581 = brPx;
let _e583 = brPx;
let _e585 = hit_1[2u];
let _e587 = (_e566 * smoothstep(-(_e581), _e583, _e585));
if (_e587 <= 0f) {
phi_4740_ = _e510;
phi_4739_ = _e512;
phi_4738_ = _e539;
continue;
}
let _e590 = (*p_5);
param_80 = _e590;
param_81 = _e413;
param_82 = _e542;
param_83 = _e580;
param_84 = _e437;
let _e591 = brDome_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e593 = (_e510 + (_e591 * (_e512 * _e587)));
let _e595 = (_e512 * (1f - _e587));
if (_e595 < 0.02f) {
phi_4728_ = _e593;
phi_4727_ = _e595;
break;
}
phi_4740_ = _e593;
phi_4739_ = _e595;
phi_4738_ = _e539;
continue;
} else {
break;
}
continuing {
let _e598 = phi_4740_;
let _e600 = phi_4739_;
let _e602 = phi_4738_;
phi_4726_ = _e598;
phi_4725_ = _e600;
phi_4724_ = _e602;
phi_4723_ = (_e516 + 1i);
}
}
let _e605 = phi_4728_;
let _e607 = phi_4727_;
phi_4733_ = _e605;
if (_e607 > 0.01f) {
brMost = 4i;
param_85 = _e441;
brFind_f((&param_85));
let _e609 = (*p_5)[0u];
param_86 = ((vec2<f32>(_e609, _e402) * vec2<f32>(0.6896551f, 0.6896551f)) * 1.3f);
param_87 = 0.12f;
let _e613 = brWall_f((&param_86), (&param_87));
let _e615 = brOff;
let _e622 = given.uKind[0i];
let _e625 = brSun;
phi_4733_ = (_e605 + (((_e613 * _e607) * (0.5f + (0.42f * smoothstep(0f, 0.36f, _e615)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e622 * 0.8f)), vec3((_e625 * 0.7f)))));
}
let _e632 = phi_4733_;
phi_4734_ = mix(_e507, _e632, vec3(_e479));
}
let _e636 = phi_4734_;
let _e638 = given.uSpace;
return mix(_e409, mix(_e636, _e409, vec3(((0.7f * _e638) * exp((-9f * _e402))))), vec3(smoothstep(0.002f, 0.03f, _e402)));
}
fn brAbove_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var at: vec2<f32>;
var pc_1: vec4<f32>;
var param_92: vec2<f32>;
var v: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec2<f32>;
var param_100: f32;
var wq: vec2<f32>;
var we: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: f32;
var phi_4605_: f32;
var phi_4709_: f32;
var phi_4691_: f32;
var phi_4609_: vec2<f32>;
var phi_1841_: bool;
var phi_4611_: vec2<f32>;
var phi_4610_: vec2<f32>;
var phi_4614_: vec2<f32>;
var phi_4613_: f32;
var phi_4645_: vec2<f32>;
var phi_4630_: f32;
var phi_2065_: bool;
var phi_4617_: f32;
var phi_2100_: bool;
var phi_4618_: f32;
var phi_4669_: vec3<f32>;
var phi_4638_: f32;
var phi_4646_: vec3<f32>;
var phi_4648_: vec3<f32>;
var phi_4652_: vec3<f32>;
var phi_4655_: vec3<f32>;
var phi_4672_: vec3<f32>;
var phi_4671_: vec3<f32>;
var phi_4673_: f32;
var phi_4711_: vec3<f32>;
let _e401 = given.uOwn[0i];
let _e407 = (0.03f * exp2((-(_e401) * select(2.3f, 1.1f, (_e401 > 0f)))));
let _e408 = brGrow;
brCell = (19f * _e408);
let _e412 = given.uRes[1u];
brPx = (1f / (_e412 * _e407));
brScale = _e407;
let _e416 = given.uTime;
let _e423 = vec2<f32>((1.2f * sin((_e416 * 0.011f))), (0.8f * sin((_e416 * 0.014f))));
let _e424 = brGrow;
let _e427 = brGrow;
brShore = (_e423 + vec2<f32>(((9.5f * _e424) - 0.5f), ((9.5f * _e427) - 2.5f)));
let _e432 = (*p_6);
let _e435 = given.uOwn[7i];
let _e436 = (_e435 > 0f);
phi_4709_ = 0f;
phi_4691_ = 1f;
phi_4609_ = _e432;
if _e436 {
let _e439 = mix(2.2f, 0.42f, sqrt(max(_e435, 0.0001f)));
let _e440 = (*p_6);
let _e442 = (length(_e440) / _e439);
let _e443 = min(_e442, 0.998f);
let _e448 = sqrt((1f - (_e443 * _e443)));
let _e449 = (*p_6);
if (_e442 > 0.001f) {
phi_4605_ = (asin(_e443) / _e442);
} else {
phi_4605_ = 1f;
}
let _e454 = phi_4605_;
let _e457 = brPx;
brPx = (_e457 / max(_e448, 0.12f));
let _e467 = brShore;
brShore = (_e467 + (vec2<f32>((14f * sin((_e416 * 0.016f))), (6f * sin((_e416 * 0.021f)))) * _e435));
phi_4709_ = ((_e442 - 1f) * _e439);
phi_4691_ = _e448;
phi_4609_ = (_e449 * _e454);
}
let _e470 = phi_4709_;
let _e472 = phi_4691_;
let _e474 = phi_4609_;
let _e475 = (*p_6);
let _e479 = (_e401 != 0f);
phi_1841_ = _e479;
if !(_e479) {
let _e483 = given.uOwn[1i];
phi_1841_ = (_e483 != 0f);
}
let _e486 = phi_1841_;
phi_4611_ = (((_e475 * vec2<f32>(33.333336f, 33.333336f)) + _e423) + vec2<f32>(9f, 7f));
if _e486 {
let _e487 = (*p_6);
let _e490 = brShore;
phi_4611_ = ((_e487 / vec2(_e407)) + _e490);
}
let _e493 = phi_4611_;
phi_4610_ = _e493;
if _e436 {
let _e496 = brShore;
phi_4610_ = ((_e474 / vec2(_e407)) + _e496);
}
let _e499 = phi_4610_;
brSlipId = vec2<f32>(0f, 0f);
brFrom = -2f;
brMost = 4i;
param_88 = _e499;
brGrains_f((&param_88));
param_89 = _e499;
brFind_f((&param_89));
let _e502 = given.uRes[0u];
let _e503 = (_e502 / _e412);
let _e504 = brGrain;
let _e506 = brId[_e504];
param_90 = _e506;
let _e507 = brLean_f((&param_90));
param_91 = _e506;
let _e508 = brTurnOf_f((&param_91));
let _e509 = (*p_6);
let _e510 = brMid;
let _e513 = (_e509 + ((_e510 - _e499) * _e407));
at = _e513;
let _e515 = at[0u];
let _e519 = at[1u];
param_92 = vec2<f32>(((_e515 / _e503) + 0.5f), (0.5f - _e519));
let _e522 = piece_f((&param_92));
pc_1 = _e522;
let _e524 = pc_1[3u];
let _e526 = given.uEnergy;
let _e530 = clamp((_e524 * (0.6f + (0.5f * _e526))), 0f, 1f);
let _e531 = brMid;
let _e533 = brRad;
let _e535 = ((_e499 - _e531) / vec2(_e533));
let _e537 = brPx;
let _e539 = brRad;
let _e540 = ((_e537 * 1.3f) / _e539);
let _e541 = brLong;
phi_4614_ = _e535;
phi_4613_ = length(_e535);
if (_e541 != 1f) {
let _e543 = brGrain;
let _e545 = brTurn[_e543];
v = (_e535 * _e545);
let _e547 = brLong;
let _e549 = v[1u];
v[1u] = (_e549 * _e547);
let _e551 = brGrain;
let _e553 = brTurn[_e551];
let _e554 = v;
let _e555 = (_e553 * _e554);
phi_4614_ = _e555;
phi_4613_ = length(_e555);
}
let _e558 = phi_4614_;
let _e560 = phi_4613_;
let _e561 = brFoam;
phi_4645_ = _e558;
phi_4630_ = _e560;
if (_e561 != 0f) {
let _e563 = brNext;
let _e569 = brFoam;
let _e570 = mix(_e560, max((1f - clamp(_e563, 0f, 1f)), ((1.1f * _e560) - 0.45f)), _e569);
let _e574 = brOff;
let _e577 = brFoam;
brOff = mix(_e574, ((_e570 - 1f) * 0.5f), _e577);
phi_4645_ = (_e558 * (_e570 / max(_e560, 0.001f)));
phi_4630_ = _e570;
}
let _e580 = phi_4645_;
let _e582 = phi_4630_;
let _e583 = dot(_e513, vec2<f32>(-0.5523804f, 0.8335922f));
let _e592 = (sin((dot(_e513, vec2<f32>(4.3f, -3.1f)) + (_e416 * 0.13f))) + sin((dot(_e513, vec2<f32>(2.1f, 5.7f)) - (_e416 * 0.09f))));
let _e594 = given.uSpace;
let _e596 = (0.38f + (0.16f * _e594));
let _e601 = given.uLow;
let _e604 = ((0.5f + (_e596 * _e583)) + ((0.03f * _e592) * (0.6f + _e601)));
let _e606 = (_e604 - 0.5f);
let _e610 = ((mix(0.51f, 0.9f, _e507) + (0.75f * _e606)) + (0.2f * _e508));
let _e617 = max(min(_e610, (0.72f + (0.35f * (_e610 - 0.72f)))), (0.2f + (0.58f * _e610)));
let _e620 = given.uOwn[2i];
let _e621 = (_e620 > 0f);
let _e622 = !(_e621);
phi_2065_ = _e621;
if _e622 {
phi_2065_ = (_e435 < 0f);
}
let _e625 = phi_2065_;
phi_4617_ = _e583;
if _e625 {
let _e626 = (*p_6);
phi_4617_ = mix(_e583, dot(_e626, vec2<f32>(-0.5523804f, 0.8335922f)), clamp((4f * max(_e620, -(_e435))), 0f, 1f));
}
let _e634 = phi_4617_;
let _e635 = brOff;
phi_2100_ = _e621;
if _e622 {
phi_2100_ = (_e435 < 0f);
}
let _e642 = phi_2100_;
if _e642 {
phi_4618_ = (0.5f + (_e596 * _e634));
} else {
phi_4618_ = _e604;
}
let _e646 = phi_4618_;
let _e649 = ((vec3<f32>(0.9f, 0.93f, 0.95f) * (0.46f + (0.46f * smoothstep(0f, 0.36f, _e635)))) * (0.75f + (0.5f * _e646)));
let _e650 = brSun;
let _e651 = brNight;
phi_4669_ = _e649;
if ((_e650 + _e651) > 0f) {
let _e656 = given.uKind[0i];
let _e659 = given.uKind[1i];
param_93 = (_e499 * vec2<f32>(0.5f, 1.3f));
let _e667 = noise_f((&param_93));
let _e671 = brOff;
let _e676 = brSun;
let _e684 = brNight;
phi_4669_ = mix(mix(_e649, ((mix(_e656, _e659, vec3((0.35f * clamp(_e604, 0f, 1f)))) * ((0.8f + (0.5f * _e606)) + (0.06f * _e667))) * (0.72f + (0.28f * smoothstep(0f, 0.5f, _e671)))), vec3(_e676)), ((vec3<f32>(0.02f, 0.02f, 0.02f) + ((_e656 * 0.2f) * _e656)) * (0.5f + _e604)), vec3(_e684));
}
let _e688 = phi_4669_;
let _e692 = sqrt(max((1f - (_e582 * _e582)), 0f));
let _e699 = brOwn;
let _e705 = given.uHigh;
param_94 = ((((((1.6f * _e634) + (0.5f * _e507)) + ((0.5f * _e582) * _e582)) + (0.12f * _e699)) + (0.06f * _e592)) + (0.25f * _e705));
param_95 = vec3<f32>(1f, 1f, 1f);
param_96 = vec3<f32>(0.04f, 0.03f, 0.05f);
param_97 = vec3<f32>(1f, 1f, 1f);
param_98 = vec3<f32>(0f, 0.33f, 0.62f);
let _e708 = pal_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98));
let _e709 = brNight;
phi_4638_ = _e617;
if (_e709 > 0f) {
let _e711 = brNight;
phi_4638_ = (_e617 * (1f - (0.45f * _e711)));
}
let _e716 = phi_4638_;
let _e717 = brOwn;
let _e724 = ((_e716 * (0.97f + (0.06f * _e717))) * (1f - (0.14f * dot(_e580, vec2<f32>(-0.5523804f, 0.8335922f)))));
let _e726 = ((vec3<f32>(0.97f, 0.99f, 1f) * _e724) * _e708);
let _e727 = pc_1[3u];
if (_e727 > 0.01f) {
let _e730 = pc_1[3u];
phi_4646_ = (_e522.xyz / vec3(_e730));
} else {
phi_4646_ = vec3<f32>(0.5f, 0.5f, 0.5f);
}
let _e734 = phi_4646_;
let _e737 = mix(vec3(dot(_e734, vec3<f32>(0.3f, 0.6f, 0.1f))), _e734, vec3<f32>(0.8f, 0.8f, 0.8f));
let _e744 = vec3((_e530 * 0.8f));
let _e745 = mix(_e726, (((_e726 * 0.9f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e737 * 1.25f))), _e744);
let _e746 = brSun;
phi_4648_ = _e745;
if (_e746 > 0f) {
let _e750 = given.uKind[1i];
let _e756 = given.uKind[0i];
let _e760 = brSun;
phi_4648_ = mix(_e745, ((_e745 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e750 * 0.9f))) * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e756 * 0.5f))), vec3((_e760 * 0.75f)));
}
let _e765 = phi_4648_;
let _e766 = brNight;
phi_4652_ = _e765;
if (_e766 > 0f) {
let _e771 = given.uKind[1i];
let _e785 = brNight;
phi_4652_ = mix(_e765, ((((_e765 * _e765) * (vec3<f32>(0.07f, 0.07f, 0.07f) + ((_e771 * 0.6f) * _e771))) + (((_e737 * _e737) * _e530) * 0.7f)) + ((_e737 * (0.35f * _e530)) * (1f - _e582))), vec3(_e785));
}
let _e789 = phi_4652_;
let _e792 = given.uOwn[5i];
phi_4655_ = _e789;
if (_e792 != 0f) {
param_99 = _e506;
let _e796 = brPaint_f((&param_99));
let _e804 = brNight;
phi_4655_ = mix(_e789, (((_e789 * 0.8f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * (vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e796, _e737, vec3((_e530 * 0.6f))) * 1.35f))), vec3((abs(_e792) * (1f - (0.3f * _e804)))));
}
let _e811 = phi_4655_;
let _e812 = brPx;
let _e814 = (1f - smoothstep(0.06f, 0.32f, _e812));
let _e815 = brKeyed_f();
let _e822 = given.uTone;
let _e847 = at[0u];
param_100 = ((_e847 / _e503) + 0.5f);
let _e850 = band_f((&param_100));
let _e854 = given.uMic;
let _e863 = given.uMid;
let _e866 = brGlint;
let _e869 = (((0.34f + (0.12f * _e530)) + (0.05f * _e863)) + (0.06f * max(_e866, 0f)));
let _e873 = ((_e580 * (2f * _e692)) - vec2<f32>(-0.42f, 0.56f));
wq = _e873;
we = (abs(_e873) - vec2<f32>((_e869 * 0.95f), _e869));
let _e880 = we[0u];
let _e882 = we[1u];
let _e886 = (0.5f * _e540);
let _e895 = wq[0u];
let _e898 = wq[1u];
let _e920 = mix((((_e811 * (1f - ((0.5f + (0.16f * _e822)) * ((_e814 * smoothstep(0.66f, 0.86f, _e582)) * (1f - smoothstep(0.92f, 1.04f, _e582)))))) + vec3(((0.3f * smoothstep(0.9f, 1f, _e582)) * _e724))) + vec3((((((0.3f * _e724) + 0.05f) * (1f - smoothstep(0f, 0.16f, abs((_e582 - 0.68f))))) * smoothstep(0.1f, 1f, (dot(_e580, vec2<f32>(0.5523804f, -0.8335922f)) / max(_e582, 0.05f)))) * (((1f + (0.6f * _e530)) + (1.4f * _e850)) + (1.5f * _e854))))), vec3<f32>(1f, 1f, 1f), vec3((((((1f - smoothstep((_e540 * -1.7f), (_e540 * 1.7f), max(_e880, _e882))) * (1f - smoothstep((0.71f - _e886), (0.71f + _e886), _e582))) * (1f - ((0.5f * (1f - smoothstep(0f, ((_e540 * 1.36f) + 0.03f), min(abs(_e895), abs(_e898))))) * (1f - smoothstep(0.05f, 0.17f, _e540))))) * _e814) * clamp(((((0.78f + (0.2f * _e507)) + (0.3f * _e530)) + (0.3f * _e508)) + _e815), 0f, 1f))));
let _e923 = given.uOwn[4i];
phi_4672_ = _e688;
phi_4671_ = _e920;
if (_e923 != 0f) {
let _e930 = given.uKind[1i];
let _e931 = brSun;
param_101 = _e506;
let _e935 = brPaint_f((&param_101));
param_102 = _e920;
param_103 = vec3<f32>(_e580.x, _e580.y, _e692);
param_104 = mix(mix(mix((vec3<f32>(0.93f, 0.91f, 0.88f) * (0.75f + (0.3f * _e507))), _e930, vec3((0.6f * _e931))), _e935, vec3(abs(_e792))), _e737, _e744);
param_105 = normalize(vec3<f32>(-0.4419043f, 0.66687375f, 0.62f));
param_106 = _e716;
param_107 = _e582;
let _e944 = brStuff_f((&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
let _e945 = brOff;
let _e947 = (1f - smoothstep(-0.02f, 0.36f, _e945));
phi_4672_ = (_e688 * (1f - ((((0.25f * max(_e923, 0f)) * _e947) * _e947) * 0.7f)));
phi_4671_ = _e944;
}
let _e956 = phi_4672_;
let _e958 = phi_4671_;
let _e959 = brGlint;
let _e962 = given.uKind[4i];
let _e973 = brOff;
if (_e973 > 10f) {
phi_4673_ = 1f;
} else {
phi_4673_ = smoothstep(-(_e540), _e540, (_e582 - 1f));
}
let _e979 = phi_4673_;
let _e981 = mix((_e958 + ((((vec3<f32>(0.16f, 0.16f, 0.16f) + (_e962 * 0.6f)) * _e959) + vec3((0.4f * _e815))) * (1f - (_e582 * 0.5f)))), _e956, vec3(_e979));
phi_4711_ = _e981;
if _e436 {
let _e982 = (*p_6);
let _e983 = (*p_6);
let _e991 = ((_e982 / vec2(max(length(_e983), 0.001f))) * sqrt((1f - (_e472 * _e472))));
let _e997 = (*p_6);
let _e1004 = given.uKind[0i];
let _e1007 = given.uKind[1i];
let _e1008 = (*p_6);
let _e1014 = brSun;
let _e1021 = (*p_6)[1u];
let _e1024 = brNight;
let _e1027 = (*p_6);
let _e1032 = max((length(((_e1027 + vec2<f32>(-0.05523804f, 0.08335922f)) * vec2<f32>(0.9f, 1f))) - 0.4f), 0f);
let _e1037 = brNight;
phi_4711_ = mix(mix(_e981, (_e981 * mix(1f, (0.3f + (0.85f * clamp(((dot(vec3<f32>(_e991.x, _e991.y, _e472), normalize(vec3<f32>(-0.4142853f, 0.62519413f, 0.66f))) * 0.8f) + 0.3f), 0f, 1f))), _e435)), vec3(smoothstep(0f, 0.2f, _e435))), (mix(mix((vec3<f32>(0.8f, 0.82f, 0.83f) * (0.75f + (0.4f * dot(_e997, vec2<f32>(-0.5523804f, 0.8335922f))))), mix(_e1004, _e1007, vec3(clamp((0.5f + dot(_e1008, vec2<f32>(-0.5523804f, 0.8335922f))), 0f, 1f))), vec3(_e1014)), ((vec3<f32>(0.015f, 0.015f, 0.015f) + ((_e1004 * 0.1f) * _e1004)) * (0.6f + _e1021)), vec3(_e1024)) * (1f - ((0.45f * exp((_e1032 * -9f))) * (1f - _e1037)))), vec3(smoothstep(-1f, 1f, (_e470 * _e412))));
}
let _e1057 = phi_4711_;
return _e1057;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var phi_4742_: f32;
var phi_4743_: vec3<f32>;
let _e378 = given.uOwn[1i];
brGrow = exp2((1.4f * _e378));
let _e383 = given.uOwn[5i];
let _e387 = given.uOwn[6i];
let _e391 = given.uOwn[2i];
brGo = (1f - clamp((20f * max(max(-(_e383), _e387), _e391)), 0f, 1f));
brFoam = max(-(_e391), 0f);
let _e399 = given.uVar;
let _e400 = (_e399 < 0.5f);
if _e400 {
phi_4742_ = (1f + (1.1f * max(-(_e387), 0f)));
} else {
phi_4742_ = 1f;
}
let _e406 = phi_4742_;
brLong = _e406;
let _e409 = given.uOwn[3i];
brSun = max(_e409, 0f);
brNight = max(-(_e409), 0f);
let _e415 = given.uOwn[7i];
brSky = (0.275f + (select(0.3f, 0.35f, (_e415 > 0f)) * _e415));
let _e422 = given.uOwn[0i];
brHigh = (3.5f * exp2((1.2f * _e422)));
brCap = (0.72f - (0.52f * max(-(_e387), 0f)));
if _e400 {
let _e430 = (*p_7);
param_108 = _e430;
let _e431 = brAbove_f((&param_108));
phi_4743_ = _e431;
} else {
let _e432 = (*p_7);
param_109 = _e432;
let _e433 = brLow_f((&param_109));
phi_4743_ = _e433;
}
let _e435 = phi_4743_;
return _e435;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_110: f32;
var phi_4744_: f32;
let _e377 = given.uStand[0u];
param_110 = _e377;
let _e378 = rot_f((&param_110));
let _e379 = (*p_8);
(*p_8) = (_e378 * _e379);
let _e383 = given.uBend[0u];
if (_e383 > 1.5f) {
let _e385 = (6.2831855f / _e383);
let _e386 = (*p_8);
let _e387 = length(_e386);
if (_e387 > 0.00001f) {
let _e390 = (*p_8)[1u];
let _e392 = (*p_8)[0u];
phi_4744_ = atan2(_e390, _e392);
} else {
phi_4744_ = 0f;
}
let _e395 = phi_4744_;
let _e402 = abs(((_e395 - (floor((_e395 / _e385)) * _e385)) - (3.1415927f / _e383)));
(*p_8) = (vec2<f32>(cos(_e402), sin(_e402)) * _e387);
}
let _e409 = given.uBend[1u];
let _e411 = (*p_8);
let _e412 = (*p_8);
let _e417 = (*p_8);
(*p_8) = (_e417 * max(0.2f, (1f + ((0.55f * _e409) * dot(_e411, _e412)))));
let _e421 = given.uBend[2u];
let _e424 = (*p_8)[1u];
let _e427 = given.uTime;
let _e431 = (*p_8)[1u];
let _e439 = (*p_8)[0u];
let _e444 = (*p_8)[0u];
let _e453 = (*p_8);
(*p_8) = (_e453 + (vec2<f32>((sin(((_e424 * 9f) + (_e427 * 0.53f))) + (0.6f * sin(((_e431 * 21f) - (_e427 * 0.71f))))), (sin(((_e439 * 8f) - (_e427 * 0.47f))) + (0.6f * sin(((_e444 * 19f) + (_e427 * 0.67f)))))) * (0.02f * _e421)));
let _e455 = (*p_8);
let _e458 = given.uStand[3u];
let _e462 = given.uStand;
return ((_e455 / vec2(_e458)) + _e462.yz);
}
fn main_1() {
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec2<f32>;
var phi_4535_: vec2<f32>;
var phi_4536_: vec3<f32>;
let _e382 = gl_FragCoord_1[0u];
let _e385 = given.uRes[1u];
let _e387 = gl_FragCoord_1[1u];
let _e389 = gl_FragCoord_1;
let _e394 = vec4<f32>(_e382, (_e385 - _e387), _e389.z, _e389.w).xy;
let _e396 = given.uRes;
let _e400 = ((_e394 - (_e396 * 0.5f)) / vec2(_e385));
let _e402 = given.uSize;
let _e405 = (_e400 / vec2((0.5f + _e402)));
let _e407 = given.uWorld;
let _e408 = (_e407 > 0.5f);
phi_4535_ = _e405;
if _e408 {
param_111 = _e405;
let _e409 = worldStand_f((&param_111));
phi_4535_ = _e409;
}
let _e411 = phi_4535_;
param_112 = _e411;
let _e412 = render_f((&param_112));
let _e413 = max(_e412, vec3<f32>(0f, 0f, 0f));
phi_4536_ = _e413;
if _e408 {
param_113 = _e413;
param_114 = _e400;
let _e414 = worldColour_f((&param_113), (&param_114));
phi_4536_ = _e414;
}
let _e416 = phi_4536_;
param_115 = _e416;
let _e418 = given.uHue;
param_116 = _e418;
let _e419 = hueShift_f((&param_115), (&param_116));
param_117 = _e419;
let _e420 = grade_f((&param_117));
let _e422 = given.uTime;
param_118 = (_e394 + vec2((fract(_e422) * 91.7f)));
let _e427 = hash21_f((&param_118));
let _e432 = clamp((_e420 + vec3(((_e427 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e432.x, _e432.y, _e432.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
