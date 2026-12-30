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
var<private> hbShape: bool;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> hbL: f32;
var<private> hbK: f32;
var<private> hbDir: vec2<f32>;
var<private> hbRow: f32;
var<private> hbWide: f32;
var<private> hbA: vec2<f32>;
var<private> hbW: f32;
var<private> hbFat: f32;
var<private> hbBow: f32;
var<private> hbDrops: vec2<f32>;
var<private> hbSeed: f32;
var<private> hbG: f32;
var<private> hbLoad: f32;
var<private> hbLen: f32;
var<private> hbWet: f32;
var<private> hbPx: f32;
var<private> hbThick: f32;
var<private> hbHair: f32;
var<private> hbRag: vec2<f32>;
var<private> hbAt: vec2<f32>;
var<private> hbN1_: f32;
var<private> hbMap: f32;
var<private> hbCast: f32;
var<private> hbEven: f32;
var<private> hbTooth: f32;
var<private> hbLand: f32;
var<private> hbCloud: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e383 = (*p);
(*p) = fract((_e383 * vec2<f32>(105.354f, 406.228f)));
let _e386 = (*p);
let _e387 = (*p);
let _e390 = (*p);
(*p) = (_e390 + vec2(dot(_e386, (_e387 + vec2<f32>(47.04f, 47.04f)))));
let _e394 = (*p)[0u];
let _e396 = (*p)[1u];
return fract((_e394 * _e396));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e383 = (*c);
let _e391 = (*c)[2u];
let _e395 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e383.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e395)) * _e391);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e385 = (*c_1);
let _e390 = (*c_1);
let _e396 = (*c_1)[2u];
let _e398 = (*c_1)[1u];
let _e401 = mix(vec4<f32>(_e385.z, _e385.y, -1f, 0.6666667f), vec4<f32>(_e390.y, _e390.z, 0f, -0.33333334f), vec4(step(_e396, _e398)));
q = _e401;
let _e404 = (*c_1)[0u];
let _e409 = (*c_1)[0u];
let _e414 = q[0u];
let _e415 = (*c_1)[0u];
r = mix(vec4<f32>(_e401.x, _e401.y, _e401.w, _e404), vec4<f32>(_e409, _e401.y, _e401.z, _e401.x), vec4(step(_e414, _e415)));
let _e420 = r[0u];
let _e422 = r[3u];
let _e424 = r[1u];
let _e426 = (_e420 - min(_e422, _e424));
let _e428 = r[2u];
let _e429 = r[3u];
let _e430 = r[1u];
let _e437 = r[0u];
let _e440 = r[0u];
return vec3<f32>(abs((_e428 + ((_e429 - _e430) / ((6f * _e426) + 0.000001f)))), (_e426 / (_e437 + 0.000001f)), _e440);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4278_: bool;
let _e387 = given.uCalm;
let _e388 = (_e387 <= 0f);
phi_4278_ = _e388;
if _e388 {
let _e390 = given.uPull;
phi_4278_ = (_e390 <= 0f);
}
let _e393 = phi_4278_;
if _e393 {
let _e394 = (*c_2);
return _e394;
}
let _e395 = (*c_2);
param = _e395;
let _e396 = gradeToHsv_f((&param));
h = _e396;
let _e398 = given.uArcMid;
let _e400 = given.uArcWide;
let _e402 = h[0u];
let _e410 = h[1u];
let _e413 = h[2u];
param_1 = vec3<f32>(fract((_e398 + (_e400 * sin((6.2831855f * (_e402 - 0.32f)))))), (_e410 * 0.9f), _e413);
let _e415 = gradeToRgb_f((&param_1));
let _e416 = (*c_2);
let _e418 = given.uPull;
(*c_2) = mix(_e416, _e415, vec3(_e418));
let _e421 = (*c_2);
let _e423 = (*c_2);
(*c_2) = mix(_e423, vec3(dot(_e421, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e387));
let _e427 = min(_e387, 0.5f);
let _e428 = (*c_2);
return ((_e428 * (1f - (0.2f * _e427))) + vec3((0.024f * _e427)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e384 = (*turn);
let _e385 = (_e384 * 6.2831855f);
let _e386 = cos(_e385);
let _e387 = (*c_3);
let _e389 = (*c_3);
let _e394 = (*c_3);
return (((_e387 * _e386) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e389) * sin(_e385))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e394)) * (1f - _e386)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e383 = (*c_4);
return dot(_e383, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4957_: f32;
var phi_4958_: vec3<f32>;
var phi_4959_: f32;
let _e387 = (*c_5);
let _e391 = given.uTouch[0u];
(*c_5) = (min(_e387, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e391)));
let _e395 = (*c_5);
let _e398 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e395, vec3((1f + (select(1.1f, 0.7f, (_e398 < 0f)) * _e398)))), vec3<f32>(0f, 0f, 0f));
let _e406 = (*c_5);
param_2 = _e406;
let _e407 = worldLight_f((&param_2));
let _e410 = given.uTouch[3u];
phi_4957_ = _e407;
if (_e410 > 0f) {
let _e412 = (*c_5);
(*c_5) = max((_e412 + vec3((_e410 * (1f - (2f * min(_e407, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e420 = (*c_5);
param_3 = _e420;
let _e421 = worldLight_f((&param_3));
phi_4957_ = _e421;
}
let _e423 = phi_4957_;
let _e425 = given.uToned;
if (_e425 > 0f) {
let _e427 = clamp(_e423, 0f, 1f);
if (_e427 < 0.5f) {
let _e431 = given.uTones[0i];
let _e434 = given.uTones[1i];
phi_4958_ = mix(_e431, _e434, vec3(smoothstep(0f, 0.5f, _e427)));
} else {
let _e440 = given.uTones[1i];
let _e443 = given.uTones[2i];
phi_4958_ = mix(_e440, _e443, vec3(smoothstep(0.5f, 1f, _e427)));
}
let _e448 = phi_4958_;
let _e449 = (*c_5);
(*c_5) = mix(_e449, _e448, vec3(_e425));
}
let _e452 = (*c_5);
param_4 = _e452;
let _e453 = worldLight_f((&param_4));
let _e455 = (*c_5);
let _e458 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e453), _e455, vec3((1f + (select(1.2f, 1f, (_e458 < 0f)) * _e458)))), vec3<f32>(0f, 0f, 0f));
let _e468 = given.uMist[3u];
if (_e468 > 0f) {
let _e471 = (*p_1)[1u];
let _e473 = clamp((0.5f + _e471), 0f, 1f);
let _e475 = given.uMistFrom;
if (_e475 < 0f) {
phi_4959_ = mix(1f, (1f - _e473), -(_e475));
} else {
phi_4959_ = mix(1f, _e473, _e475);
}
let _e482 = phi_4959_;
let _e483 = (*c_5);
let _e485 = given.uMist;
(*c_5) = mix(_e483, _e485.xyz, vec3(clamp((_e468 * mix(1f, (1.4f * _e482), abs(_e475))), 0f, 1f)));
}
let _e494 = (*c_5);
let _e496 = given.uEdge;
let _e497 = (*p_1);
return (_e494 * (1f - (_e496 * smoothstep(0.3f, 1.05f, length((_e497 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hbSq_f(x: ptr<function, f32>) -> f32 {
let _e383 = (*x);
let _e384 = (*x);
return (_e383 * _e384);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e383 = (*x_1);
let _e385 = (clamp(_e383, 0f, 1f) * 15f);
let _e387 = i32(floor(_e385));
let _e390 = given.uBands[_e387];
let _e395 = given.uBands[min((_e387 + 1i), 15i)];
return mix(_e390, _e395, fract(_e385));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_291_: bool;
var phi_298_: bool;
var phi_305_: bool;
let _e384 = (*uv)[0u];
let _e385 = (_e384 < 0f);
phi_291_ = _e385;
if !(_e385) {
let _e387 = (*uv)[0u];
phi_291_ = (_e387 > 1f);
}
let _e390 = phi_291_;
phi_298_ = _e390;
if !(_e390) {
let _e393 = (*uv)[1u];
phi_298_ = (_e393 < 0f);
}
let _e396 = phi_298_;
phi_305_ = _e396;
if !(_e396) {
let _e399 = (*uv)[1u];
phi_305_ = (_e399 > 1f);
}
let _e402 = phi_305_;
if _e402 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e403 = (*uv);
let _e404 = textureSample(uMapT, uMapS, _e403);
return _e404;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e388 = (*p_2);
let _e389 = floor(_e388);
let _e390 = (*p_2);
let _e391 = fract(_e390);
f = ((_e391 * _e391) * (vec2<f32>(3f, 3f) - (_e391 * 2f)));
param_5 = _e389;
let _e396 = hash21_f((&param_5));
param_6 = (_e389 + vec2<f32>(1f, 0f));
let _e398 = hash21_f((&param_6));
let _e400 = f[0u];
param_7 = (_e389 + vec2<f32>(0f, 1f));
let _e403 = hash21_f((&param_7));
param_8 = (_e389 + vec2<f32>(1f, 1f));
let _e405 = hash21_f((&param_8));
let _e406 = f[0u];
let _e409 = f[1u];
return mix(mix(_e396, _e398, _e400), mix(_e403, _e405, _e406), _e409);
}
fn hbOn_f(x_2: ptr<function, f32>) -> vec2<f32> {
let _e383 = hbL;
let _e384 = (*x_2);
let _e385 = (_e383 * _e384);
let _e386 = hbK;
if (_e386 == 0f) {
let _e388 = hbDir;
return (_e388 * _e385);
}
let _e390 = hbDir;
let _e391 = hbK;
let _e396 = hbDir[1u];
let _e399 = hbDir[0u];
let _e401 = hbK;
let _e407 = hbK;
return (((_e390 * sin((_e385 * _e391))) + (vec2<f32>(-(_e396), _e399) * (1f - cos((_e385 * _e401))))) / vec2(_e407));
}
fn hbDrip_f(d: ptr<function, vec2<f32>>, high: ptr<function, f32>) -> f32 {
var o: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var phi_4485_: f32;
var phi_4484_: i32;
var phi_1339_: bool;
var phi_4489_: f32;
var local: f32;
(*high) = 0f;
let _e388 = hbLoad;
let _e389 = smoothstep(0.86f, 1.06f, _e388);
phi_4485_ = 0f;
phi_4484_ = 0i;
loop {
let _e391 = phi_4485_;
let _e393 = phi_4484_;
local = _e391;
if (_e393 < 2i) {
let _e395 = (*d);
let _e397 = hbDrops[_e393];
param_9 = _e397;
let _e398 = hbOn_f((&param_9));
o = (_e395 - _e398);
let _e400 = f32(_e393);
let _e401 = hbW;
let _e404 = hbLoad;
let _e409 = given.uOwn[5i];
let _e414 = (_e401 + (((0.14f + (0.12f * _e400)) * smoothstep(0.86f, 1.2f, _e404)) * (1f + (1.1f * max(_e409, 0f)))));
let _e416 = o[1u];
let _e417 = -(_e416);
let _e418 = o[1u];
let _e420 = hbSeed;
let _e424 = hbW;
let _e427 = hbDir[1u];
let _e431 = o[0u];
o[0u] = (_e431 + ((0.0025f * sin(((_e418 * 31f) + _e420))) - ((0.3f * _e424) * _e427)));
let _e433 = o[0u];
let _e437 = ((abs(_e433) > 0.014f) || (_e417 < 0f));
phi_1339_ = _e437;
if !(_e437) {
phi_1339_ = (_e417 > (_e414 + 0.02f));
}
let _e442 = phi_1339_;
if _e442 {
phi_4489_ = _e391;
continue;
}
let _e444 = given.uTravel;
let _e446 = hbSeed;
let _e451 = fract((((_e444 * 0.03f) + (0.37f * _e446)) + (0.5f * _e400)));
param_10 = ((_e417 - (_e451 * _e414)) * 90.90909f);
let _e464 = hbSq_f((&param_10));
let _e471 = ((((0.0026f + (0.002f * _e400)) + (0.002f * smoothstep((_e414 - 0.05f), _e414, _e417))) + ((0.003f * sin((3.1415927f * _e451))) * exp(-(_e464)))) * (0.15f + (0.85f * _e389)));
let _e472 = o[0u];
let _e476 = length(vec2<f32>(_e472, max((_e417 - _e414), 0f)));
let _e478 = hbPx;
let _e485 = (*high);
param_11 = (_e476 / _e471);
let _e487 = hbSq_f((&param_11));
(*high) = max(_e485, (1.3f * sqrt(clamp((1f - _e487), 0f, 1f))));
phi_4489_ = max(_e391, (_e389 * clamp((0.5f - ((_e476 - _e471) / (1.6f * _e478))), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e494 = phi_4489_;
phi_4485_ = _e494;
phi_4484_ = (_e393 + 1i);
}
}
let _e498 = given.uOwn[6i];
let _e503 = given.uOwn[7i];
let _e508 = given.uOwn[2i];
let _e513 = local;
return (_e513 * clamp((((1f - abs(_e498)) + min(_e503, 0f)) + min(_e508, 0f)), 0f, 1f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e383 = (*a);
let _e384 = cos(_e383);
let _e385 = (*a);
let _e386 = sin(_e385);
return mat2x2<f32>(vec2<f32>(_e384, -(_e386)), vec2<f32>(_e386, _e384));
}
fn hbAlong_f(d_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var phi_4470_: f32;
var phi_4471_: f32;
var phi_4473_: f32;
var phi_4472_: f32;
let _e383 = (*d_1);
let _e384 = hbDir;
let _e385 = dot(_e383, _e384);
let _e386 = (*d_1);
let _e388 = hbDir[1u];
let _e391 = hbDir[0u];
let _e393 = dot(_e386, vec2<f32>(-(_e388), _e391));
let _e394 = hbK;
phi_4473_ = _e393;
phi_4472_ = _e385;
if (_e394 != 0f) {
let _e396 = hbK;
let _e397 = (1f / _e396);
let _e399 = select(1f, -1f, (_e397 < 0f));
let _e400 = (_e397 - _e393);
let _e402 = length(vec2<f32>(_e385, _e400));
if (_e402 > 0.00001f) {
phi_4470_ = atan2(_e385, (_e400 * _e399));
} else {
phi_4470_ = 0f;
}
let _e407 = phi_4470_;
phi_4471_ = _e407;
if (_e407 < -0.4f) {
phi_4471_ = (_e407 + 6.2831855f);
}
let _e411 = phi_4471_;
phi_4473_ = (_e397 - (_e399 * _e402));
phi_4472_ = (_e411 * abs(_e397));
}
let _e417 = phi_4473_;
let _e419 = phi_4472_;
return vec2<f32>(_e419, _e417);
}
fn hbLay_f(p_3: ptr<function, vec2<f32>>, first: ptr<function, bool>, cov: ptr<function, f32>) -> f32 {
var sv: vec2<f32>;
var param_12: vec2<f32>;
var shift: vec2<f32>;
var param_13: vec2<f32>;
var h_1: vec2<f32>;
var param_14: f32;
var o_1: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var at: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var phi_4527_: f32;
var phi_4499_: f32;
var phi_4493_: f32;
var phi_4492_: f32;
var phi_4666_: f32;
var phi_4494_: f32;
var phi_4500_: f32;
var phi_4501_: f32;
var phi_4505_: f32;
var phi_4504_: f32;
var phi_1809_: bool;
var phi_4565_: f32;
var phi_4548_: f32;
var phi_4559_: f32;
var phi_4558_: f32;
var phi_4554_: f32;
var phi_4543_: f32;
var phi_4551_: f32;
var phi_4567_: f32;
var phi_4582_: f32;
var phi_4583_: f32;
var phi_4603_: f32;
var phi_4635_: f32;
var phi_4614_: f32;
var phi_4671_: f32;
let _e409 = (*p_3);
let _e410 = hbA;
let _e411 = (_e409 - _e410);
param_12 = _e411;
let _e412 = hbAlong_f((&param_12));
sv = _e412;
shift = vec2<f32>(0f, 0f);
let _e414 = sv[0u];
let _e416 = sv[1u];
let _e417 = hbL;
let _e418 = hbSeed;
let _e421 = given.uOwn[2i];
let _e422 = (_e421 < 0f);
phi_4527_ = 1f;
phi_4499_ = _e416;
phi_4493_ = _e417;
phi_4492_ = _e414;
if _e422 {
let _e423 = -(_e421);
let _e424 = hbL;
let _e425 = hbW;
let _e428 = hbL;
let _e431 = mix(_e424, min(max((3.9f * _e425), 0.12f), _e428), sqrt(_e423));
let _e433 = hbSeed;
let _e437 = (_e414 + ((_e423 * _e431) * fract((_e433 * 0.37f))));
let _e439 = floor((_e437 / _e431));
let _e440 = hbSeed;
param_13 = vec2<f32>(_e439, _e440);
let _e442 = hash21_f((&param_13));
h_1 = vec2<f32>(_e442, fract((_e442 * 57.31f)));
let _e446 = hbLen;
let _e447 = hbG;
let _e450 = mix(_e446, (0.62f + (0.5f * _e447)), _e423);
let _e454 = ((_e439 + 0.5f) * _e431);
let _e455 = hbL;
let _e462 = hbSeed;
hbSeed = (_e462 + (7.3f * _e439));
let _e465 = h_1[0u];
param_14 = (((_e465 - 0.5f) * 1.7f) * _e423);
let _e469 = rot_f((&param_14));
let _e472 = given.uOwn[7i];
if (_e472 > 0f) {
let _e474 = (vec2<f32>(-0.02f, 0.023f) * _e472);
let _e475 = hbDir;
let _e478 = hbDir[1u];
let _e481 = hbDir[0u];
shift = (_e469 * vec2<f32>(dot(_e474, _e475), dot(_e474, vec2<f32>(-(_e478), _e481))));
}
let _e488 = h_1[1u];
let _e491 = hbW;
o_1 = (_e469 * vec2<f32>((_e437 - _e454), (_e416 + ((((_e488 - 0.5f) * 1.8f) * _e491) * _e423))));
let _e498 = o_1[0u];
let _e504 = o_1[1u];
let _e505 = h_1[0u];
phi_4527_ = ((1f - smoothstep((_e450 - 0.1f), (_e450 + 0.1f), (_e454 / _e455))) * step(-0.5f, _e439));
phi_4499_ = (_e504 * mix(1f, (1.1f + (0.5f * _e505)), _e423));
phi_4493_ = _e431;
phi_4492_ = ((_e498 * mix(1f, 1.15f, _e423)) + (0.5f * _e431));
}
let _e511 = phi_4527_;
let _e513 = phi_4499_;
let _e515 = phi_4493_;
let _e517 = phi_4492_;
let _e518 = (_e517 / _e515);
let _e519 = clamp(_e518, 0f, 1f);
let _e521 = hbDrops[0u];
phi_4666_ = 0f;
phi_4494_ = 0f;
if (_e521 < 1f) {
param_15 = _e411;
let _e523 = hbDrip_f((&param_15), (&param_16));
let _e524 = param_16;
phi_4666_ = _e524;
phi_4494_ = _e523;
}
let _e526 = phi_4666_;
let _e528 = phi_4494_;
(*cov) = _e528;
hbThick = 1f;
hbHair = 0.5f;
let _e529 = hbBow;
let _e535 = hbSeed;
let _e540 = (_e513 - ((((_e529 * 4f) * _e519) * (1f - _e519)) + (0.004f * sin(((_e517 * 7f) + _e535)))));
let _e541 = hbW;
let _e543 = hbSeed;
let _e551 = (_e541 * ((1f + (0.03f * sin(((_e517 * 5f) + (_e543 * 3f))))) - (0.06f * _e519)));
let _e554 = given.uOwn[6i];
let _e555 = max(_e554, 0f);
let _e557 = max(-(_e554), 0f);
let _e560 = given.uOwn[7i];
let _e562 = max(-(_e560), 0f);
let _e563 = (_e555 > 0f);
phi_4500_ = _e551;
if _e563 {
phi_4500_ = max((_e551 * mix(1f, (0.03f + ((1.1f * smoothstep(-0.02f, 0.4f, _e518)) * sqrt(clamp((1.02f - _e518), 0f, 1f)))), _e555)), 0.0015f);
}
let _e575 = phi_4500_;
phi_4501_ = _e575;
if (_e554 != 0f) {
let _e577 = hbG;
phi_4501_ = (_e575 * mix(1f, (0.66f + (0.42f * _e577)), abs(_e554)));
}
let _e584 = phi_4501_;
let _e585 = (_e562 > 0f);
let _e586 = hbShape;
phi_4505_ = _e584;
phi_4504_ = _e540;
if (_e585 && !(_e586)) {
let _e593 = hbW;
param_17 = (_e593 * 12f);
let _e595 = hbSq_f((&param_17));
let _e597 = hbW;
param_18 = (_e597 * 12f);
let _e599 = hbSq_f((&param_18));
let _e603 = hbRag[0u];
let _e605 = hbSeed;
let _e612 = hbRag[1u];
phi_4505_ = (_e584 * (1f + (0.22f * _e562)));
phi_4504_ = (_e540 + ((((((_e562 * 0.06f) * _e595) / (0.4f + _e599)) * _e603) * select(-1f, 1f, (fract(_e605) > 0.5f))) + ((_e562 * 0.008f) * _e612)));
}
let _e617 = phi_4505_;
let _e619 = phi_4504_;
let _e620 = (_e619 / _e617);
let _e621 = abs(_e620);
hbAt = vec2<f32>(_e518, _e620);
let _e623 = hbShape;
if _e623 {
let _e628 = hbLen;
(*cov) = ((((1f - smoothstep(0.8f, 1.02f, _e621)) * smoothstep(-0.02f, 0.02f, _e518)) * (1f - smoothstep(0.95f, 1f, (_e518 / mix(_e628, 1f, clamp((abs(_e554) - _e421), 0f, 1f)))))) * _e511);
hbSeed = _e418;
return 0f;
}
let _e638 = (*first);
if _e638 {
hbN1_ = 0.5f;
hbMap = 0f;
}
phi_1809_ = _e422;
if _e422 {
phi_1809_ = (_e560 > 0f);
}
let _e641 = phi_1809_;
if _e641 {
let _e643 = shift[0u];
let _e647 = shift[1u];
at = vec2<f32>(((_e517 + _e643) / _e515), (abs((_e619 + (_e647 * 1.2f))) / _e617));
let _e654 = at[1u];
let _e658 = at[0u];
let _e661 = at[0u];
hbCast = ((((1f - smoothstep(0.8f, 1.02f, _e654)) * smoothstep(-0.02f, 0.02f, _e658)) * (1f - smoothstep(0.95f, 1f, _e661))) * _e511);
}
if ((((_e518 < -0.06f) || (_e518 > 1.18f)) || (_e621 > 1.06f)) || (_e511 <= 0f)) {
hbSeed = _e418;
return (_e528 * _e526);
}
let _e674 = (1f - _e621);
phi_4565_ = _e674;
if (_e621 > 0.8f) {
let _e678 = select(8.7f, 3.1f, (_e619 > 0f));
let _e680 = hbSeed;
param_19 = vec2<f32>((_e517 * 37f), ((_e680 * 2f) + _e678));
let _e684 = noise_f((&param_19));
let _e686 = hbSeed;
param_20 = vec2<f32>((_e517 * 6f), (_e686 + _e678));
let _e689 = noise_f((&param_20));
phi_4565_ = (_e674 + (((0.04f - (0.06f * _e689)) - (((0.07f * _e684) * _e684) * _e684)) * (1f - _e557)));
}
let _e700 = phi_4565_;
phi_4548_ = (_e517 - 0.01f);
if ((_e517 < 0.1f) && (_e557 < 1f)) {
let _e705 = hbSeed;
param_21 = vec2<f32>((_e620 * 3f), _e705);
let _e707 = noise_f((&param_21));
let _e711 = hbSeed;
param_22 = vec2<f32>((_e620 * 14f), _e711);
let _e713 = noise_f((&param_22));
phi_4548_ = (((_e517 - (0.022f * _e707)) - (0.008f * _e713)) - ((((0.012f * _e620) * _e620) * _e620) * _e620));
}
let _e722 = phi_4548_;
let _e723 = (*first);
if _e723 {
let _e725 = hbSeed;
let _e728 = hbSeed;
param_23 = vec2<f32>(((_e517 * 2f) + _e725), ((_e620 * 6f) + (_e728 * 5f)));
let _e732 = noise_f((&param_23));
hbN1_ = _e732;
let _e733 = hbRow;
param_24 = vec2<f32>(_e519, _e733);
let _e735 = piece_f((&param_24));
hbMap = _e735.w;
}
let _e737 = hbN1_;
let _e738 = (_e562 < 1f);
phi_4558_ = 0.5f;
phi_4554_ = 0.5f;
if _e738 {
let _e741 = hbSeed;
param_25 = vec2<f32>((_e517 * 4.5f), ((_e619 * 160f) + (_e741 * 9f)));
let _e745 = noise_f((&param_25));
let _e746 = hbEven;
phi_4559_ = 0.5f;
if (_e746 < 1f) {
let _e751 = hbSeed;
param_26 = vec2<f32>(((_e517 * 9f) + 3f), ((_e619 * 70f) + (_e751 * 4f)));
let _e755 = noise_f((&param_26));
let _e756 = hbEven;
phi_4559_ = mix(_e755, 0.5f, _e756);
}
let _e759 = phi_4559_;
phi_4558_ = _e759;
phi_4554_ = _e745;
}
let _e761 = phi_4558_;
let _e763 = phi_4554_;
let _e767 = (_e737 - 0.5f);
let _e771 = hbSeed;
let _e775 = (((((_e620 * 0.5f) + 0.5f) * 16f) + (2.2f * _e767)) + (0.35f * sin(((_e620 * 17f) + _e771))));
let _e777 = (fract(_e775) - 0.5f);
param_27 = (_e775 * 0.0625f);
let _e781 = band_f((&param_27));
let _e785 = hbLoad;
let _e786 = hbLen;
param_28 = (_e519 / _e786);
let _e788 = hbSq_f((&param_28));
let _e792 = hbLen;
let _e794 = hbLen;
let _e798 = ((_e785 * (1f - (0.5f * _e788))) - (1.7f * smoothstep((_e792 - 0.12f), (_e794 + 0.16f), _e518)));
phi_4543_ = _e798;
if _e422 {
let _e799 = hbLoad;
phi_4543_ = (mix(_e798, (((_e799 * 1.1f) - (0.35f * _e519)) - (1.7f * smoothstep(0.86f, 1.06f, (_e518 + (0.1f * _e767))))), -(_e421)) - (2f * (1f - _e511)));
}
let _e814 = phi_4543_;
phi_4551_ = _e814;
if _e563 {
let _e815 = hbLoad;
phi_4551_ = mix(_e814, (((_e815 + 0.1f) - (0.2f * _e519)) - (2f * smoothstep(0.98f, 1.02f, _e518))), _e555);
}
let _e824 = phi_4551_;
let _e825 = max(_e722, 0f);
let _e830 = hbMap;
let _e833 = (_e824 + ((0.3f * exp((_e825 * -14f))) + (0.18f * _e830)));
let _e840 = hbTooth;
let _e850 = ((((((_e833 - (0.5f * _e737)) - (0.26f * _e763)) - (0.24f * _e761)) - (0.2f * _e840)) - (((4f * _e777) * _e777) * (0.3f - (0.4f * _e781)))) - ((0.25f * (1f - smoothstep(0f, 0.2f, _e700))) * clamp((1.3f - _e833), 0f, 1f)));
let _e851 = hbPx;
let _e852 = (_e851 * 1.2f);
let _e855 = given.uOwn[5i];
phi_4567_ = _e850;
if (_e855 < 0f) {
phi_4567_ = (_e850 - (-(_e855) * ((0.5f * abs((_e763 - 0.5f))) + (0.35f * smoothstep(0.35f, 0.75f, _e761)))));
}
let _e867 = phi_4567_;
phi_4582_ = _e867;
if _e585 {
let _e868 = hbLoad;
let _e872 = hbLen;
let _e874 = hbLen;
phi_4582_ = mix(_e867, (((_e868 * (0.75f - (0.35f * _e519))) - (1.7f * smoothstep((_e872 - 0.12f), (_e874 + 0.16f), _e518))) - (0.3f * _e737)), _e562);
}
let _e883 = phi_4582_;
let _e884 = (_e852 / _e617);
let _e892 = ((smoothstep(0f, (_e884 + 0.02f), _e700) * smoothstep((_e851 * -0.6f), _e852, _e722)) * smoothstep(-0.05f, 0.1f, _e883));
phi_4583_ = _e892;
if _e585 {
phi_4583_ = mix(_e892, ((smoothstep(-0.02f, 0.42f, _e700) * smoothstep(0f, 0.05f, (_e722 + 0.02f))) * smoothstep(-0.25f, 0.35f, _e883)), _e562);
}
let _e901 = phi_4583_;
phi_4635_ = _e883;
phi_4614_ = _e901;
if (_e557 > 0f) {
if _e422 {
phi_4603_ = mix(1f, 0.9f, -(_e421));
} else {
phi_4603_ = 1f;
}
let _e907 = phi_4603_;
phi_4635_ = mix(_e883, 1f, _e557);
phi_4614_ = mix(_e901, (smoothstep(0f, _e884, _e674) * smoothstep(0f, _e852, min(_e517, ((_e515 * _e907) - _e517)))), _e557);
}
let _e916 = phi_4635_;
let _e918 = phi_4614_;
phi_4671_ = 0f;
if _e738 {
param_29 = ((_e700 - 0.07f) * 20f);
let _e921 = hbSq_f((&param_29));
param_30 = ((_e722 - 0.008f) * 142.85713f);
let _e926 = hbSq_f((&param_30));
phi_4671_ = (exp(-(_e921)) + (0.8f * exp(-(_e926))));
}
let _e932 = phi_4671_;
let _e934 = (_e528 * (1f - _e918));
let _e935 = clamp(_e916, 0f, 1f);
hbThick = max(_e935, _e934);
hbHair = (0.5f * (_e763 + _e761));
hbLand = clamp(_e700, 0f, 1f);
(*cov) = max(_e934, _e918);
hbSeed = _e418;
return ((_e934 * _e526) + (((((1f + (0.9f * max(_e855, 0f))) * (1f - max(max(_e557, _e562), smoothstep(0.8f, 1f, -(_e421))))) * _e918) * sqrt(clamp(((_e700 * 20f) + 0.05f), 0f, 1f))) * (((((0.3f + (0.35f * _e935)) + (0.2f * _e763)) + (0.4f * _e761)) + (((0.5f * _e761) * _e777) * _e777)) + (_e932 * (0.2f + (0.7f * clamp(_e833, 0f, 1f)))))));
}
fn hbGo_f(v: ptr<function, f32>) -> f32 {
let _e383 = (*v);
return sqrt(clamp(_e383, 0f, 1f));
}
fn hbHear_f(k0_: ptr<function, i32>) {
var param_31: f32;
var param_32: f32;
var phi_4474_: f32;
var phi_4475_: f32;
var phi_4476_: f32;
var phi_4477_: f32;
var phi_4478_: f32;
var phi_4479_: f32;
var phi_4480_: f32;
var phi_4481_: f32;
var phi_4482_: f32;
var phi_4483_: f32;
let _e385 = (*k0_);
let _e392 = (_e385 - (i32(floor((f32(_e385) / f32(5i)))) * 5i));
if (_e392 == 0i) {
let _e395 = given.uDrone;
phi_4477_ = _e395;
} else {
if (_e392 == 1i) {
let _e398 = given.uPad;
phi_4476_ = _e398;
} else {
if (_e392 == 2i) {
let _e401 = given.uTexture;
phi_4475_ = _e401;
} else {
if (_e392 == 3i) {
let _e404 = given.uPhrase;
let _e406 = given.uKeys;
phi_4474_ = max(_e404, (0.6f * _e406));
} else {
let _e410 = given.uHits;
let _e412 = given.uLevel;
phi_4474_ = max(_e410, (0.35f * _e412));
}
let _e416 = phi_4474_;
phi_4475_ = _e416;
}
let _e418 = phi_4475_;
phi_4476_ = _e418;
}
let _e420 = phi_4476_;
phi_4477_ = _e420;
}
let _e422 = phi_4477_;
let _e425 = given.uOwn[0i];
phi_4480_ = _e422;
if (_e425 < 0f) {
if (_e392 == 1i) {
let _e429 = given.uTexture;
phi_4479_ = max(_e422, _e429);
} else {
if (_e392 == 4i) {
let _e433 = given.uPhrase;
phi_4478_ = max(_e422, _e433);
} else {
phi_4478_ = _e422;
}
let _e436 = phi_4478_;
phi_4479_ = _e436;
}
let _e438 = phi_4479_;
phi_4480_ = mix(_e422, _e438, -(_e425));
}
let _e442 = phi_4480_;
param_31 = _e442;
let _e443 = hbGo_f((&param_31));
let _e445 = given.uEnergy;
let _e447 = (_e443 * mix(0.8f, 1.2f, _e445));
let _e449 = given.uCue;
let _e453 = clamp(_e447, 0f, 1f);
hbG = _e453;
let _e462 = given.uTime;
let _e464 = hbSeed;
hbLoad = ((((0.8f - select(0f, 0.08f, (_e392 == 2i))) + (0.38f * _e447)) + (0.22f * ((4f * _e449) * (1f - _e449)))) + (0.03f * sin(((_e462 * 0.07f) + _e464))));
let _e469 = (_e392 == 4i);
if _e469 {
let _e471 = given.uLevel;
param_32 = (0.35f * _e471);
let _e473 = hbGo_f((&param_32));
phi_4481_ = _e473;
} else {
phi_4481_ = _e453;
}
let _e475 = phi_4481_;
hbLen = (0.8f + (0.16f * _e475));
if _e469 {
let _e483 = given.uHits;
phi_4482_ = _e483;
} else {
phi_4482_ = 0f;
}
let _e485 = phi_4482_;
if (_e392 == 3i) {
let _e489 = given.uKeys;
phi_4483_ = (0.5f * _e489);
} else {
phi_4483_ = 0f;
}
let _e492 = phi_4483_;
hbWet = ((((0.45f + (0.35f * _e447)) + (0.8f * _e449)) + _e485) + _e492);
let _e496 = given.uOwn[5i];
if (_e496 != 0f) {
let _e498 = max(_e496, 0f);
let _e503 = hbLoad;
hbLoad = (_e503 + ((0.5f * _e498) + (0.42f * min(_e496, 0f))));
let _e507 = hbWet;
hbWet = (_e507 * (1f + (0.5f * _e496)));
let _e510 = hbLen;
hbLen = (_e510 + (0.12f * _e498));
}
let _e514 = given.uOwn[6i];
if (_e514 != 0f) {
let _e516 = hbLen;
hbLen = mix(_e516, 1f, abs(_e514));
let _e521 = hbLoad;
hbLoad = (_e521 + (0.25f * max(_e514, 0f)));
}
return;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_33: vec2<f32>;
var param_34: vec2<f32>;
let _e385 = (*p_4);
param_33 = _e385;
let _e386 = hash21_f((&param_33));
let _e387 = (*p_4);
param_34 = ((_e387 + vec2(_e386)) + vec2<f32>(17.3f, 17.3f));
let _e391 = hash21_f((&param_34));
return vec2<f32>(_e386, _e391);
}
fn hbFlecks_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
let _e388 = hbDir[1u];
let _e391 = hbDir[0u];
let _e392 = vec2<f32>(-(_e388), _e391);
let _e393 = (*p_5);
let _e395 = floor((_e393 * vec2<f32>(33.333336f, 33.333336f)));
param_35 = (_e395 + vec2<f32>(7f, 7f));
let _e397 = hash22_f((&param_35));
h_2 = _e397;
param_36 = (_e395 + vec2<f32>(31f, 31f));
let _e400 = hash22_f((&param_36));
let _e404 = (((_e395 + vec2<f32>(0.5f, 0.5f)) + ((_e400 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * 0.03f);
let _e405 = (*p_5);
let _e406 = (_e405 - _e404);
let _e407 = hbA;
let _e409 = hbDir;
let _e410 = hbL;
let _e412 = ((_e404 - _e407) - (_e409 * _e410));
let _e413 = length(_e412);
if (_e413 > 0.5f) {
return 0f;
}
param_37 = (dot(_e412, _e392) * 6.25f);
let _e417 = hbSq_f((&param_37));
let _e420 = hbDir;
let _e426 = ((exp(-(_e417)) * smoothstep(-0.12f, 0.02f, dot(_e412, _e420))) * (1f - smoothstep(0f, 0.5f, _e413)));
let _e428 = h_2[1u];
let _e431 = h_2[1u];
let _e435 = given.uHits;
let _e445 = h_2[0u];
let _e446 = h_2[0u];
let _e448 = h_2[0u];
let _e453 = ((0.03f * mix(0.03f, 0.22f, ((_e445 * _e446) * _e448))) * max(step(_e428, (0.22f * _e426)), ((step(_e431, (0.75f * _e426)) * smoothstep(0f, 0.5f, _e435)) * smoothstep(0f, 0.08f, ((((1f - _e435) * 0.6f) + 0.2f) - _e413)))));
let _e454 = hbDir;
let _e462 = hbPx;
let _e467 = hbPx;
return (clamp((0.5f - ((length(vec2<f32>((dot(_e406, _e454) * 0.75f), (dot(_e406, _e392) * 1.15f))) - _e453) / (1.6f * _e462))), 0f, 1f) * clamp((_e453 / _e467), 0f, 1f));
}
fn hbPlace_f(k0_1: ptr<function, i32>) {
var f_1: vec4<f32>;
var h_3: vec3<f32>;
var half: vec2<f32>;
var phi_4455_: vec4<f32>;
var phi_4454_: vec4<f32>;
var phi_4453_: vec4<f32>;
var phi_4452_: vec4<f32>;
var phi_532_: bool;
var phi_539_: bool;
var phi_4460_: vec4<f32>;
var phi_4458_: vec4<f32>;
var phi_4461_: f32;
var phi_4462_: f32;
var phi_4466_: vec4<f32>;
var phi_4467_: f32;
var phi_4465_: vec4<f32>;
let _e386 = (*k0_1);
let _e393 = (_e386 - (i32(floor((f32(_e386) / f32(5i)))) * 5i));
let _e395 = given.uVar;
let _e396 = (_e395 > 0.5f);
if (_e393 == 0i) {
let _e398 = vec4(_e396);
f_1 = select(vec4<f32>(0.148f, 0.016f, 0.82f, 2f), vec4<f32>(0.125f, 0.02f, 0.244f, 0.556f), _e398);
hbRow = 0.85f;
phi_4452_ = select(vec4<f32>(-0.45f, 0.62f, -0.5f, -0.33f), vec4<f32>(1.02f, 0.524f, -0.8f, -0.46f), _e398);
} else {
if (_e393 == 1i) {
let _e402 = vec4(_e396);
f_1 = select(vec4<f32>(0.1f, -0.02f, 0.57f, 0.2f), vec4<f32>(0.09f, -0.02f, 2f, 2f), _e402);
hbRow = 0.5f;
phi_4453_ = select(vec4<f32>(1.02f, 0.2f, -0.16f, 0.25f), vec4<f32>(-0.46f, 0.58f, -0.16f, -0.5f), _e402);
} else {
if (_e393 == 2i) {
let _e406 = vec4(_e396);
f_1 = select(vec4<f32>(0.082f, 0.012f, 2f, 2f), vec4<f32>(0.066f, 0.016f, 2f, 2f), _e406);
hbRow = 0.68f;
phi_4454_ = select(vec4<f32>(0.5f, -0.06f, 0.45f, -0.6f), vec4<f32>(-0.98f, -0.02f, 0.66f, -0.2f), _e406);
} else {
if (_e393 == 3i) {
let _e410 = vec4(_e396);
f_1 = select(vec4<f32>(0.052f, -0.012f, 2f, 2f), vec4<f32>(0.056f, 0.016f, 2f, 2f), _e410);
hbRow = 0.18f;
phi_4455_ = select(vec4<f32>(-0.98f, -0.42f, 0.2f, -0.4f), vec4<f32>(0.02f, 0.43f, -0.48f, -0.47f), _e410);
} else {
let _e413 = vec4(_e396);
f_1 = select(vec4<f32>(0.046f, 0.016f, 2f, 2f), vec4<f32>(0.042f, 0.016f, 2f, 2f), _e413);
hbRow = 0.29f;
phi_4455_ = select(vec4<f32>(-0.02f, -0.22f, 0.24f, 0.06f), vec4<f32>(-0.74f, 0.12f, -0.5f, 0.33f), _e413);
}
let _e417 = phi_4455_;
phi_4454_ = _e417;
}
let _e419 = phi_4454_;
phi_4453_ = _e419;
}
let _e421 = phi_4453_;
phi_4452_ = _e421;
}
let _e423 = phi_4452_;
let _e424 = hbWide;
let _e425 = hbWide;
let _e427 = (_e423 * vec4<f32>(_e424, 1f, _e425, 1f));
hbK = 0f;
let _e430 = given.uOwn[0i];
let _e431 = (_e430 != 0f);
phi_532_ = _e431;
if !(_e431) {
let _e435 = given.uOwn[1i];
phi_532_ = (_e435 != 0f);
}
let _e438 = phi_532_;
phi_539_ = _e438;
if !(_e438) {
let _e442 = given.uOwn[2i];
phi_539_ = (_e442 != 0f);
}
let _e445 = phi_539_;
phi_4467_ = 0f;
phi_4465_ = _e427;
if _e445 {
let _e446 = (*k0_1);
let _e447 = f32(_e446);
let _e448 = max(_e430, 0f);
let _e450 = max(-(_e430), 0f);
let _e453 = given.uOwn[1i];
let _e454 = abs(_e453);
h_3 = fract(((vec3<f32>(0.7549f, 0.5698f, 0.4301f) * (((vec3<f32>(1f, 3f, 7f) * _e447) + vec3<f32>(2f, 2f, 2f)) + vec3((5f * _e395)))) + vec3(fract((_e447 * 0.37f)))));
let _e466 = (*k0_1);
phi_4460_ = _e427;
if (_e466 > 4i) {
let _e470 = (_e427.zw - _e427.xy);
half = _e470;
let _e472 = h_3[1u];
let _e475 = hbWide;
let _e478 = h_3[2u];
let _e481 = vec2<f32>((((_e472 - 0.5f) * 1.7f) * _e475), ((_e478 - 0.5f) * 0.95f));
let _e483 = half[1u];
let _e486 = half[0u];
let _e490 = h_3[0u];
let _e494 = h_3[1u];
let _e497 = ((_e470 + ((vec2<f32>(-(_e483), _e486) * 1.3f) * (_e490 - 0.5f))) * (0.25f + (0.2f * _e494)));
half = _e497;
let _e498 = (_e481 - _e497);
let _e499 = (_e481 + _e497);
let _e510 = f_1[0u];
f_1[0u] = (_e510 * smoothstep(0f, 0.15f, (_e448 - (0.2f * (_e447 - 5f)))));
f_1[2u] = 2f;
f_1[3u] = 2f;
let _e514 = h_3[0u];
let _e518 = f_1[1u];
f_1[1u] = (_e518 * select(-1f, 1f, (_e514 > 0.5f)));
phi_4460_ = vec4<f32>(_e498.x, _e498.y, _e499.x, _e499.y);
}
let _e521 = phi_4460_;
let _e525 = (fract(((_e447 * 0.618f) + 0.21f)) - 0.5f);
if (_e453 > 0f) {
let _e527 = hbWide;
let _e531 = h_3[0u];
let _e536 = h_3[1u];
let _e540 = hbWide;
let _e543 = h_3[1u];
let _e548 = h_3[2u];
phi_4458_ = vec4<f32>((((1.72f * _e527) * _e525) + (0.1f * (_e531 - 0.5f))), (0.58f - ((0.16f * _e536) * _e450)), (((1.72f * _e540) * _e525) + (0.2f * (_e543 - 0.5f))), (-0.62f + (0.3f * _e548)));
} else {
let _e552 = hbWide;
let _e555 = h_3[0u];
let _e559 = (0.94f * _e525);
let _e561 = h_3[1u];
let _e565 = hbWide;
let _e566 = h_3[1u];
let _e571 = h_3[2u];
phi_4458_ = vec4<f32>((-(_e552) * (1f - (0.35f * _e555))), (_e559 + (0.03f * (_e561 - 0.5f))), (_e565 * (1.05f - (0.3f * _e566))), (_e559 + (0.05f * (_e571 - 0.5f))));
}
let _e577 = phi_4458_;
let _e579 = mix(_e521, _e577, vec4(_e454));
let _e581 = f_1[0u];
let _e583 = h_3[2u];
let _e586 = (*k0_1);
if (_e586 > 4i) {
phi_4461_ = smoothstep(0f, 0.15f, (_e448 - (0.2f * (_e447 - 5f))));
} else {
phi_4461_ = 1f;
}
let _e593 = phi_4461_;
f_1[0u] = mix(_e581, ((0.06f + (0.06f * _e583)) * _e593), _e454);
let _e596 = f_1;
let _e599 = h_3[1u];
let _e606 = mix(_e596.zw, vec2<f32>(0.75f, (0.3f + (4f * step(_e599, 0.5f)))), vec2(step(0.5f, _e453)));
f_1[2u] = _e606.x;
f_1[3u] = _e606.y;
let _e613 = f_1[0u];
f_1[0u] = (_e613 * (1f - (0.6f * _e448)));
phi_4466_ = _e579;
if (_e450 > 0f) {
let _e616 = (*k0_1);
let _e618 = (*k0_1);
if ((_e616 == 2i) || (_e618 == 3i)) {
phi_4462_ = (1f - clamp((_e450 * 1.4f), 0f, 1f));
} else {
phi_4462_ = (1f + (0.75f * _e450));
}
let _e627 = phi_4462_;
let _e628 = f_1[0u];
f_1[0u] = (_e628 * _e627);
let _e630 = _e579.xy;
let _e631 = _e579.zw;
let _e633 = ((_e630 + _e631) * 0.5f);
let _e639 = given.uOwn[2i];
let _e643 = (((_e631 - _e630) * 0.5f) * (1f + ((0.3f * _e450) * max(_e639, 0f))));
let _e644 = (_e633 - _e643);
let _e645 = (_e633 + _e643);
phi_4466_ = vec4<f32>(_e644.x, _e644.y, _e645.x, _e645.y);
}
let _e652 = phi_4466_;
let _e655 = given.uOwn[2i];
let _e658 = h_3[0u];
let _e662 = h_3[2u];
phi_4467_ = ((max(_e655, 0f) * (3.6f + (1.7f * _e658))) * select(-1f, 1f, (_e662 > 0.4f)));
phi_4465_ = _e652;
}
let _e667 = phi_4467_;
let _e669 = phi_4465_;
let _e670 = _e669.xy;
hbA = _e670;
hbDir = (_e669.zw - _e670);
let _e673 = hbDir;
hbL = length(_e673);
let _e675 = hbL;
let _e676 = hbDir;
hbDir = (_e676 / vec2(_e675));
let _e679 = abs(_e667);
if (_e679 > 0.01f) {
let _e681 = hbL;
hbK = (_e667 / _e681);
let _e683 = hbDir;
let _e684 = hbL;
let _e688 = hbDir[1u];
let _e691 = hbDir[0u];
let _e693 = hbK;
let _e699 = hbA;
hbA = (_e699 + ((((_e683 * _e684) * 0.5f) - (vec2<f32>(-(_e688), _e691) / vec2(_e693))) * smoothstep(0.8f, 3.5f, _e679)));
}
let _e702 = f_1[0u];
let _e703 = hbFat;
hbW = (_e702 * _e703);
let _e706 = f_1[1u];
hbBow = _e706;
let _e707 = f_1;
hbDrops = _e707.zw;
let _e709 = (*k0_1);
hbSeed = (3.7f + (11.3f * f32(_e709)));
let _e715 = given.uOwn[2i];
if (_e715 < 0f) {
let _e718 = hbBow;
hbBow = (_e718 * (1f + _e715));
}
let _e722 = given.uOwn[6i];
let _e726 = given.uOwn[7i];
if (((abs(_e722) - min(_e726, 0f)) - min(_e715, 0f)) > 0.99f) {
hbDrops = vec2<f32>(2f, 2f);
}
return;
}
fn hbNoise_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
let _e388 = (*p_6);
let _e389 = floor(_e388);
let _e390 = (*p_6);
let _e391 = (_e390 - _e389);
let _e395 = ((_e391 * _e391) * (vec2<f32>(3f, 3f) - (_e391 * 2f)));
u = _e395;
param_38 = _e389;
let _e399 = hash21_f((&param_38));
param_39 = (_e389 + vec2<f32>(1f, 0f));
let _e401 = hash21_f((&param_39));
param_40 = (_e389 + vec2<f32>(0f, 1f));
let _e403 = hash21_f((&param_40));
param_41 = (_e389 + vec2<f32>(1f, 1f));
let _e405 = hash21_f((&param_41));
let _e408 = (((_e399 - _e401) - _e403) + _e405);
let _e409 = (_e401 - _e399);
let _e411 = u[0u];
let _e414 = (_e403 - _e399);
let _e416 = u[1u];
let _e419 = u[0u];
let _e421 = u[1u];
let _e428 = (((_e391 * 6f) * (vec2<f32>(1f, 1f) - _e391)) * (vec2<f32>(_e409, _e414) + (_e395.yx * _e408)));
return vec3<f32>((((_e399 + (_e409 * _e411)) + (_e414 * _e416)) + ((_e408 * _e419) * _e421)), _e428.x, _e428.y);
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ta: vec3<f32>;
var param_42: vec2<f32>;
var tb: vec3<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: i32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: i32;
var m: vec2<f32>;
var param_54: vec2<f32>;
var o_2: vec2<f32>;
var param_55: f32;
var param_56: f32;
var on: array<i32, 9>;
var param_57: i32;
var param_58: i32;
var param_59: vec2<f32>;
var param_60: bool;
var param_61: f32;
var was: vec4<f32>;
var param_62: vec2<f32>;
var param_63: bool;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: bool;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var wp: vec2<f32>;
var pane: vec2<f32>;
var phi_4678_: vec3<f32>;
var phi_4683_: vec3<f32>;
var phi_4679_: vec2<f32>;
var phi_4727_: vec3<f32>;
var phi_4702_: i32;
var phi_4684_: i32;
var phi_2958_: bool;
var phi_3010_: bool;
var phi_4686_: f32;
var phi_4687_: f32;
var phi_3106_: bool;
var phi_4689_: bool;
var phi_4688_: bool;
var phi_3113_: bool;
var phi_3190_: bool;
var phi_3209_: bool;
var phi_4694_: bool;
var phi_4692_: bool;
var phi_4918_: i32;
var phi_4917_: i32;
var phi_4809_: f32;
var phi_4788_: vec3<f32>;
var phi_4765_: f32;
var phi_4742_: f32;
var phi_4724_: vec3<f32>;
var phi_4721_: i32;
var local_1: i32;
var phi_3271_: bool;
var phi_4859_: vec3<f32>;
var phi_4858_: vec3<f32>;
var phi_4840_: f32;
var phi_4839_: f32;
var phi_4841_: vec3<f32>;
var phi_4842_: vec3<f32>;
var phi_4843_: vec3<f32>;
var phi_4849_: vec3<f32>;
var phi_4850_: vec3<f32>;
var phi_4864_: vec3<f32>;
var phi_4873_: f32;
var phi_4865_: vec3<f32>;
var phi_4866_: vec3<f32>;
var phi_4870_: vec3<f32>;
var phi_4955_: f32;
var phi_4954_: vec3<f32>;
var phi_4944_: f32;
var phi_4934_: f32;
var phi_4933_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
let _e420 = given.uVar;
let _e421 = (_e420 > 0.5f);
let _e424 = given.uRes[1u];
hbPx = (1f / _e424);
let _e428 = given.uRes[0u];
let _e430 = ((_e428 / _e424) * 0.56179774f);
hbWide = clamp(_e430, 0.34f, 1.25f);
hbFat = mix(0.6f, 1f, clamp(((_e430 - 0.3f) * 1.4285715f), 0f, 1f));
let _e436 = hbPx;
let _e437 = max(_e436, 0.0016f);
let _e438 = (*p_7);
let _e441 = (*p_7);
param_42 = (_e441 * vec2<f32>(380f, 100f));
let _e443 = hbNoise_f((&param_42));
ta = _e443;
let _e444 = (*p_7);
param_43 = ((_e444 * vec2<f32>(100f, 380f)) + vec2<f32>(40f, 40f));
let _e447 = hbNoise_f((&param_43));
tb = _e447;
let _e449 = ta[0u];
let _e451 = tb[0u];
hbTooth = (0.5f * (_e449 + _e451));
let _e463 = (*p_7)[0u];
let _e466 = (*p_7)[1u];
let _e468 = (*p_7)[0u];
param_44 = vec2<f32>((_e463 * 2.4f), ((_e466 * 62f) + (5f * _e468)));
let _e472 = noise_f((&param_44));
let _e473 = (*p_7)[0u];
let _e475 = (*p_7)[1u];
let _e478 = (*p_7)[1u];
param_45 = vec2<f32>(((_e473 * 70f) + (_e475 * 12f)), (_e478 * 2.2f));
let _e481 = noise_f((&param_45));
let _e482 = (*p_7)[0u];
let _e484 = (*p_7)[1u];
let _e496 = smoothstep(-0.12f, 0.12f, (sin((((_e482 * 4.7f) + (1.6f * sin(((_e484 * 4.1f) + 0.7f)))) + 0.6f)) + (0.9f * (mix(_e481, _e472, 0.5f) - 0.5f))));
let _e501 = hbTooth;
let _e505 = mix(vec3<f32>(0.875f, 0.85f, 0.8f), vec3<f32>(0.935f, 0.93f, 0.905f), vec3((((mix(_e472, _e481, _e496) * 0.5f) + (0.35f * _e496)) + (0.15f * _e501))));
let _e508 = given.uOwn[3i];
let _e509 = max(_e508, 0f);
let _e511 = max(-(_e508), 0f);
let _e512 = (_e509 > 0f);
phi_4678_ = _e505;
if _e512 {
let _e513 = hbTooth;
phi_4678_ = mix(_e505, ((vec3<f32>(0.022f, 0.023f, 0.027f) + vec3((0.02f * _e513))) + vec3((0.012f * _e472))), vec3(_e509));
}
let _e523 = phi_4678_;
let _e524 = (_e511 > 0f);
phi_4683_ = _e523;
if _e524 {
let _e525 = (*p_7)[1u];
let _e527 = (*p_7)[0u];
let _e529 = (*p_7)[1u];
let _e538 = (*p_7)[0u];
param_46 = vec2<f32>((_e538 * 14f), (((_e525 * 5f) + (0.12f * sin(((_e527 * 2.3f) + (1.7f * sin((_e529 * 5f))))))) * 60f));
let _e542 = noise_f((&param_46));
let _e547 = given.uKind[0i];
let _e554 = hbTooth;
phi_4683_ = mix(_e523, ((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e547 * 0.8f)) * (((0.6f + (0.4f * ((_e472 * 0.6f) + (_e542 * 0.4f)))) + (0.15f * _e472)) + (0.16f * _e554))), vec3(_e511));
}
let _e561 = phi_4683_;
let _e564 = given.uOwn[6i];
let _e567 = given.uOwn[7i];
let _e573 = given.uOwn[2i];
hbEven = max(max(-(min(_e564, _e567)), 0f), smoothstep(0.8f, 1f, -(_e573)));
let _e577 = (_e567 < 0f);
if _e577 {
let _e578 = (*p_7);
param_47 = (_e578 * 11f);
let _e580 = noise_f((&param_47));
let _e581 = (*p_7);
param_48 = (_e581 * 40f);
let _e583 = noise_f((&param_48));
hbRag = (vec2<f32>(_e580, _e583) - vec2<f32>(0.5f, 0.5f));
}
let _e588 = given.uOwn[4i];
let _e589 = (_e588 < 0f);
if _e589 {
let _e590 = (*p_7);
param_49 = ((_e590 * vec2<f32>(5f, 7f)) + vec2<f32>(3f, 3f));
let _e593 = noise_f((&param_49));
hbCloud = _e593;
}
param_50 = 4i;
hbPlace_f((&param_50));
let _e594 = hbK;
if (_e594 == 0f) {
let _e596 = hbDir;
phi_4679_ = _e596;
} else {
param_51 = 1f;
let _e597 = hbOn_f((&param_51));
phi_4679_ = normalize((_e597 + vec2<f32>(0.0001f, 0.0001f)));
}
let _e601 = phi_4679_;
hbDir = _e601;
let _e602 = (*p_7);
param_52 = _e602;
let _e603 = hbFlecks_f((&param_52));
let _e604 = (*p_7);
let _e605 = hbA;
let _e607 = hbDir;
let _e608 = hbL;
let _e611 = ((_e604 - _e605) - ((_e607 * _e608) * 0.6f));
let _e613 = given.uHits;
let _e615 = dot(_e611, _e611);
let _e621 = (_e561 * (1f - ((0.16f * _e613) * exp((_e615 * -26f)))));
phi_4727_ = _e621;
if _e512 {
let _e625 = given.uKind[4i];
phi_4727_ = (_e621 + (((_e625 * (_e509 * 0.2f)) * _e613) * exp((_e615 * -12f))));
}
let _e633 = phi_4727_;
let _e636 = given.uOwn[0i];
phi_4702_ = 0i;
phi_4684_ = 0i;
loop {
let _e640 = phi_4702_;
let _e642 = phi_4684_;
local_1 = _e640;
if (_e642 < select(5i, 9i, (_e636 > 0f))) {
let _e644 = (_e642 > 4i);
phi_2958_ = _e644;
if _e644 {
phi_2958_ = (_e636 < ((0.2f * f32((_e642 - 5i))) + 0.01f));
}
let _e651 = phi_2958_;
if _e651 {
break;
}
param_53 = _e642;
hbPlace_f((&param_53));
let _e652 = hbW;
if (_e652 < 0.003f) {
phi_4917_ = _e640;
continue;
}
let _e654 = (*p_7);
let _e655 = hbA;
let _e657 = hbDir;
let _e658 = hbL;
let _e661 = ((_e654 - _e655) - ((_e657 * _e658) * 0.5f));
m = _e661;
let _e662 = hbDir;
let _e665 = hbL;
let _e667 = (abs(dot(_e661, _e662)) > (_e665 * 0.69f));
phi_3010_ = _e667;
if !(_e667) {
let _e670 = m[1u];
let _e672 = hbDir[0u];
let _e675 = m[0u];
let _e677 = hbDir[1u];
let _e681 = hbW;
let _e683 = hbBow;
phi_3010_ = (abs(((_e670 * _e672) - (_e675 * _e677))) > (((_e681 * 1.1f) + abs(_e683)) + 0.01f));
}
let _e689 = phi_3010_;
if _e577 {
let _e693 = hbW;
phi_4686_ = (-(_e567) * (0.035f + (0.25f * _e693)));
} else {
phi_4686_ = 0f;
}
let _e698 = phi_4686_;
if (_e573 < 0f) {
let _e702 = hbW;
phi_4687_ = ((-1.3f * _e573) * _e702);
} else {
phi_4687_ = 0f;
}
let _e705 = phi_4687_;
let _e706 = (((0.05f * max(_e567, 0f)) + _e698) + _e705);
let _e707 = hbK;
if (_e707 != 0f) {
let _e709 = (*p_7);
let _e710 = hbA;
param_54 = (_e709 - _e710);
let _e712 = hbAlong_f((&param_54));
let _e715 = hbW;
let _e717 = hbBow;
phi_4688_ = (abs(_e712.y) > ((((_e715 * 1.1f) + abs(_e717)) + 0.01f) + _e706));
} else {
phi_4689_ = _e689;
if (_e706 > 0f) {
let _e724 = hbDir;
let _e727 = hbL;
let _e730 = (abs(dot(_e661, _e724)) > ((_e727 * 0.69f) + _e706));
phi_3106_ = _e730;
if !(_e730) {
let _e733 = m[1u];
let _e735 = hbDir[0u];
let _e738 = m[0u];
let _e740 = hbDir[1u];
let _e744 = hbW;
let _e746 = hbBow;
phi_3106_ = (abs(((_e733 * _e735) - (_e738 * _e740))) > ((((_e744 * 1.1f) + abs(_e746)) + 0.01f) + _e706));
}
let _e753 = phi_3106_;
phi_4689_ = _e753;
}
let _e755 = phi_4689_;
phi_4688_ = _e755;
}
let _e757 = phi_4688_;
phi_3113_ = _e757;
if _e757 {
let _e759 = hbDrops[0u];
phi_3113_ = (_e759 < 1f);
}
let _e762 = phi_3113_;
phi_4692_ = _e757;
if _e762 {
let _e763 = (*p_7)[0u];
let _e765 = hbA[0u];
let _e767 = hbW;
let _e770 = hbDir[1u];
let _e774 = hbA[1u];
let _e775 = (*p_7)[1u];
o_2 = vec2<f32>(((_e763 - _e765) - ((0.3f * _e767) * _e770)), (_e774 - _e775));
let _e778 = hbK;
if (_e778 != 0f) {
let _e781 = o_2[0u];
let _e783 = hbDrops[0u];
param_55 = _e783;
let _e784 = hbOn_f((&param_55));
let _e788 = o_2[0u];
let _e790 = hbDrops[1u];
param_56 = _e790;
let _e791 = hbOn_f((&param_56));
phi_4694_ = (min(abs((_e781 - _e784.x)), abs((_e788 - _e791.x))) > 0.025f);
} else {
let _e798 = o_2[0u];
let _e800 = hbDir[0u];
let _e801 = hbL;
let _e804 = hbDrops[0u];
let _e808 = o_2[0u];
let _e809 = hbDir[0u];
let _e810 = hbL;
let _e813 = hbDrops[1u];
let _e818 = (min(abs((_e798 - ((_e800 * _e801) * _e804))), abs((_e808 - ((_e809 * _e810) * _e813)))) > 0.025f);
phi_3190_ = _e818;
if !(_e818) {
let _e821 = o_2[1u];
phi_3190_ = (_e821 < -0.02f);
}
let _e824 = phi_3190_;
phi_3209_ = _e824;
if !(_e824) {
let _e827 = o_2[1u];
let _e828 = hbDir[1u];
let _e830 = hbL;
let _e836 = given.uOwn[5i];
phi_3209_ = (_e827 > ((max(0f, (-(_e828) * _e830)) + 0.45f) + (0.3f * max(_e836, 0f))));
}
let _e842 = phi_3209_;
phi_4694_ = _e842;
}
let _e844 = phi_4694_;
phi_4692_ = _e844;
}
let _e846 = phi_4692_;
phi_4918_ = _e640;
if !(_e846) {
on[_e640] = _e642;
phi_4918_ = (_e640 + 1i);
}
let _e851 = phi_4918_;
phi_4917_ = _e851;
continue;
} else {
break;
}
continuing {
let _e853 = phi_4917_;
phi_4702_ = _e853;
phi_4684_ = (_e642 + 1i);
}
}
phi_4809_ = 0f;
phi_4788_ = vec3<f32>(0f, 0f, 0f);
phi_4765_ = ((0.0455f * _e437) * dot(vec2<f32>(-0.91f, 0.414f), ((_e443.yz * vec2<f32>(380f, 100f)) + (_e447.yz * vec2<f32>(100f, 380f)))));
phi_4742_ = 0f;
phi_4724_ = _e633;
phi_4721_ = 0i;
loop {
let _e856 = phi_4809_;
let _e858 = phi_4788_;
let _e860 = phi_4765_;
let _e862 = phi_4742_;
let _e864 = phi_4724_;
let _e866 = phi_4721_;
local_2 = _e864;
local_3 = _e862;
local_4 = _e860;
local_5 = _e858;
local_6 = _e856;
let _e868 = local_1;
if (_e866 < _e868) {
let _e871 = on[_e866];
let _e878 = (_e871 - (i32(floor((f32(_e871) / f32(5i)))) * 5i));
param_57 = _e871;
hbPlace_f((&param_57));
param_58 = _e871;
hbHear_f((&param_58));
hbCast = 0f;
let _e879 = (*p_7);
param_59 = _e879;
param_60 = true;
let _e880 = hbLay_f((&param_59), (&param_60), (&param_61));
let _e881 = param_61;
let _e882 = hbAt;
let _e883 = hbThick;
let _e884 = hbHair;
let _e887 = vec4<f32>(_e882.x, _e882.y, _e883, _e884);
was = _e887;
let _e888 = (_e573 < 0f);
phi_3271_ = _e888;
if _e888 {
phi_3271_ = (_e567 > 0f);
}
let _e891 = phi_3271_;
if _e891 {
let _e893 = hbCast;
phi_4858_ = (_e864 * (1f - ((0.55f * _e567) * _e893)));
} else {
phi_4859_ = _e864;
if ((_e567 > 0f) && (_e881 < 0.97f)) {
hbShape = true;
let _e900 = (*p_7);
param_62 = (_e900 + (vec2<f32>(-0.02f, 0.023f) * _e567));
param_63 = true;
let _e903 = hbLay_f((&param_62), (&param_63), (&param_64));
let _e904 = param_64;
hbShape = false;
phi_4859_ = (_e864 * (1f - ((0.55f * _e567) * _e904)));
}
let _e910 = phi_4859_;
phi_4858_ = _e910;
}
let _e912 = phi_4858_;
if (_e881 < 0.002f) {
phi_4955_ = _e856;
phi_4954_ = _e858;
phi_4944_ = _e860;
phi_4934_ = _e862;
phi_4933_ = _e912;
continue;
}
let _e914 = hbEven;
phi_4840_ = _e881;
phi_4839_ = _e880;
if (_e914 < 0.999f) {
param_65 = (_e438 + (vec2<f32>(-0.91f, 0.414f) * _e437));
param_66 = false;
let _e916 = hbLay_f((&param_65), (&param_66), (&param_67));
let _e917 = param_67;
phi_4840_ = _e917;
phi_4839_ = _e916;
}
let _e919 = phi_4840_;
let _e921 = phi_4839_;
let _e931 = given.uKind[_e878];
hbAt = _e887.xy;
let _e934 = was[2u];
hbThick = _e934;
let _e936 = was[3u];
hbHair = _e936;
let _e937 = hbThick;
let _e938 = smoothstep(0.02f, 0.4f, _e937);
let _e943 = vec3(_e938);
let _e945 = hbHair;
let _e946 = smoothstep(0.35f, 0.7f, _e945);
phi_4841_ = mix((mix(vec3<f32>(0.16f, 0.16f, 0.16f), _e931, vec3<f32>(0.33f, 0.33f, 0.33f)) * 0.55f), mix(vec3<f32>(0.03f, 0.03f, 0.03f), (_e931 * 0.1f), vec3<f32>(0.5f, 0.5f, 0.5f)), _e943);
if (_e421 && (_e871 == 1i)) {
let _e950 = hbAt[0u];
phi_4841_ = mix(mix(vec3<f32>(0.62f, 0.62f, 0.62f), vec3<f32>(0.93f, 0.925f, 0.9f), _e943), (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e931 * 0.12f)), vec3(((smoothstep(0.5f, 0.62f, _e950) * (0.35f + (0.65f * _e946))) * 0.75f)));
}
let _e962 = phi_4841_;
phi_4842_ = _e962;
if (_e421 && (_e871 == 2i)) {
let _e966 = hbAt[0u];
let _e969 = hbAt[0u];
let _e971 = max((_e969 - 0.42f), 0f);
phi_4842_ = mix(_e962, vec3<f32>(0.62f, 0.62f, 0.62f), vec3((((_e946 * smoothstep(0.38f, 0.44f, _e966)) * exp((_e971 * -4f))) * 0.6f)));
}
let _e980 = phi_4842_;
phi_4843_ = _e980;
if (_e421 && (_e871 == 3i)) {
let _e984 = hbAt[0u];
phi_4843_ = mix(_e980, vec3<f32>(0.6f, 0.6f, 0.6f), vec3(((_e946 * smoothstep(0.5f, 0.6f, _e984)) * 0.4f)));
}
let _e991 = phi_4843_;
let _e993 = (_e881 * mix(0.8f, 1f, _e938));
phi_4849_ = _e991;
if _e512 {
phi_4849_ = mix(_e991, (mix((vec3<f32>(0.25f, 0.25f, 0.25f) + (_e931 * 0.6f)), (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e931 * 0.95f)), _e943) * (0.8f + (0.25f * _e946))), vec3(_e509));
}
let _e1005 = phi_4849_;
phi_4850_ = _e931;
if (_e524 && (_e878 == 0i)) {
let _e1010 = given.uKind[3i];
phi_4850_ = mix(_e931, _e1010, vec3((0.5f * _e511)));
}
let _e1015 = phi_4850_;
phi_4864_ = _e1005;
if (_e588 > 0f) {
let _e1017 = hbG;
let _e1020 = hbMap;
phi_4864_ = mix(_e1005, ((((_e1015 * ((0.6f + (0.4f * _e1017)) + (0.3f * _e1020))) * mix(0.82f, 1f, _e938)) * (1f + (((0.24f * _e946) - 0.12f) * (1f + min(_e564, 0f))))) + vec3((0.04f * (_e946 - 0.5f)))), vec3(_e588));
}
let _e1040 = phi_4864_;
phi_4873_ = _e993;
phi_4865_ = _e1040;
if _e589 {
let _e1041 = -(_e588);
let _e1042 = hbLand;
let _e1046 = hbCloud;
let _e1048 = hbTooth;
let _e1055 = hbThick;
let _e1060 = hbG;
let _e1063 = (clamp((((0.25f + (0.85f * ((0.65f * _e1046) + (0.35f * _e1048)))) + (0.5f * exp((_e1042 * -11f)))) * (0.5f + (0.6f * _e1055))), 0f, 1f) * (0.7f + (0.45f * _e1060)));
let _e1072 = hbG;
let _e1075 = hbMap;
phi_4873_ = mix(_e993, _e881, _e1041);
phi_4865_ = mix(_e1040, mix((_e912 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.06f, 0.06f, 0.06f) + ((_e1015 * _e1015) * 1.05f)), vec3(_e1063))), (_e912 + ((((vec3<f32>(0.15f, 0.15f, 0.15f) + _e1015) * _e1015) * ((0.75f + (0.6f * _e1072)) + (0.5f * _e1075))) * _e1063)), vec3(_e509)), vec3(_e1041));
}
let _e1087 = phi_4873_;
let _e1089 = phi_4865_;
phi_4866_ = _e1089;
if (_e878 == 4i) {
phi_4866_ = (_e1089 * (1f + (_e613 * max((0.9f * _e509), (0.45f * abs(_e588))))));
}
let _e1099 = phi_4866_;
phi_4870_ = _e1099;
if (_e564 < 0f) {
let _e1102 = (*p_7);
param_68 = (_e1102 * 190f);
let _e1104 = noise_f((&param_68));
phi_4870_ = (_e1099 * (1f + (((0.06f * _e564) * (_e1104 - 0.5f)) * 4f)));
}
let _e1111 = phi_4870_;
let _e1115 = hbAt[0u];
let _e1118 = given.uLoop;
let _e1121 = given.uTime;
let _e1131 = hbWet;
phi_4955_ = mix(_e856, ((_e1131 * (0.55f + (0.45f * cos(((6.2831855f * (((_e1115 * 0.8f) - _e1118) - (_e1121 * 0.015f))) + (f32(_e878) * 1.7f)))))) * (1f - (0.9f * max(-(min(min(_e588, _e564), _e567)), 0f)))), _e881);
phi_4954_ = mix(_e858, _e1015, vec3(_e881));
phi_4944_ = mix(_e860, ((_e860 * 0.05f) + _e921), (_e881 * _e919));
phi_4934_ = mix(_e862, ((_e862 * 0.05f) + _e880), _e881);
phi_4933_ = mix(_e912, _e1111, vec3(_e1087));
continue;
} else {
break;
}
continuing {
let _e1144 = phi_4955_;
let _e1146 = phi_4954_;
let _e1148 = phi_4944_;
let _e1150 = phi_4934_;
let _e1152 = phi_4933_;
phi_4809_ = _e1144;
phi_4788_ = _e1146;
phi_4765_ = _e1148;
phi_4742_ = _e1150;
phi_4724_ = _e1152;
phi_4721_ = (_e866 + 1i);
}
}
let _e1156 = given.uKind[4i];
let _e1165 = local_2;
let _e1166 = mix(_e1165, mix((vec3<f32>(0.035f, 0.035f, 0.035f) + (_e1156 * 0.06f)), _e1156, vec3(max(_e509, abs(_e588)))), vec3(_e603));
let _e1168 = local_3;
let _e1170 = local_4;
let _e1173 = (((_e1168 - _e1170) * 0.006f) / _e437);
let _e1182 = given.uTone;
param_69 = ((min(_e1173, 0.6f) - 0.5f) / mix(0.4f, 0.22f, _e1182));
let _e1185 = hbSq_f((&param_69));
let _e1191 = local_5;
let _e1196 = local_6;
let _e1204 = (*p_7)[0u];
let _e1205 = hbWide;
let _e1208 = (*p_7)[1u];
let _e1213 = given.uTime;
let _e1218 = (*p_7)[1u];
let _e1219 = (*p_7)[0u];
let _e1223 = vec2<f32>(((((_e1204 / max(_e1205, 0.5f)) + (0.22f * _e1208)) + 0.42f) + (0.02f * sin((_e1213 * 0.011f)))), ((_e1218 - (0.18f * _e1219)) - 0.06f));
wp = _e1223;
let _e1225 = given.uSpace;
let _e1226 = mix(0.03f, 0.12f, _e1225);
let _e1227 = vec2(_e1226);
pane = (vec2<f32>(1f, 1f) - smoothstep((vec2<f32>(0.46f, 0.36f) - _e1227), (vec2<f32>(0.46f, 0.36f) + _e1227), abs(_e1223)));
let _e1234 = pane[0u];
let _e1236 = pane[1u];
let _e1241 = wp[0u];
let _e1248 = (*p_7)[0u];
let _e1249 = hbWide;
let _e1252 = (*p_7)[1u];
let _e1264 = given.uMic;
return min((((_e1166 * (1f + clamp((_e1173 * 0.4f), -0.35f, 0.1f))) + ((((vec3<f32>(0.8f, 0.88f, 0.95f) * (1f - dot(_e1166, vec3<f32>(0.333f, 0.333f, 0.333f)))) * mix(vec3<f32>(1f, 1f, 1f), (_e1191 * 1.5f), vec3<f32>(0.25f, 0.25f, 0.25f))) * _e1196) * ((0.9f * exp(-(_e1185))) + (0.08f * smoothstep(-0.3f, 0.3f, _e1173))))) * (vec3((0.97f - (0.15f * smoothstep(-0.9f, 1.1f, ((_e1248 / max(_e1249, 0.5f)) - (0.35f * _e1252)))))) + (((vec3<f32>(0.085f, 0.07f, 0.04f) * ((_e1234 * _e1236) * (0.2f + (0.8f * smoothstep(0f, (0.02f + (_e1226 * 0.5f)), abs((_e1241 - 0.04f))))))) * (1f - (0.6f * _e509))) * (1f + (0.5f * _e1264))))), vec3<f32>(0.97f, 0.97f, 0.97f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_70: f32;
var phi_4956_: f32;
let _e386 = given.uStand[0u];
param_70 = _e386;
let _e387 = rot_f((&param_70));
let _e388 = (*p_8);
(*p_8) = (_e387 * _e388);
let _e392 = given.uBend[0u];
if (_e392 > 1.5f) {
let _e394 = (6.2831855f / _e392);
let _e395 = (*p_8);
let _e396 = length(_e395);
if (_e396 > 0.00001f) {
let _e399 = (*p_8)[1u];
let _e401 = (*p_8)[0u];
phi_4956_ = atan2(_e399, _e401);
} else {
phi_4956_ = 0f;
}
let _e404 = phi_4956_;
let _e411 = abs(((_e404 - (floor((_e404 / _e394)) * _e394)) - (3.1415927f / _e392)));
(*p_8) = (vec2<f32>(cos(_e411), sin(_e411)) * _e396);
}
let _e418 = given.uBend[1u];
let _e420 = (*p_8);
let _e421 = (*p_8);
let _e426 = (*p_8);
(*p_8) = (_e426 * max(0.2f, (1f + ((0.55f * _e418) * dot(_e420, _e421)))));
let _e430 = given.uBend[2u];
let _e433 = (*p_8)[1u];
let _e436 = given.uTime;
let _e440 = (*p_8)[1u];
let _e448 = (*p_8)[0u];
let _e453 = (*p_8)[0u];
let _e462 = (*p_8);
(*p_8) = (_e462 + (vec2<f32>((sin(((_e433 * 9f) + (_e436 * 0.53f))) + (0.6f * sin(((_e440 * 21f) - (_e436 * 0.71f))))), (sin(((_e448 * 8f) - (_e436 * 0.47f))) + (0.6f * sin(((_e453 * 19f) + (_e436 * 0.67f)))))) * (0.02f * _e430)));
let _e464 = (*p_8);
let _e467 = given.uStand[3u];
let _e471 = given.uStand;
return ((_e464 / vec2(_e467)) + _e471.yz);
}
fn main_1() {
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec3<f32>;
var param_74: vec2<f32>;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec2<f32>;
var phi_4450_: vec2<f32>;
var phi_4451_: vec3<f32>;
hbShape = false;
let _e391 = gl_FragCoord_1[0u];
let _e394 = given.uRes[1u];
let _e396 = gl_FragCoord_1[1u];
let _e398 = gl_FragCoord_1;
let _e403 = vec4<f32>(_e391, (_e394 - _e396), _e398.z, _e398.w).xy;
let _e405 = given.uRes;
let _e409 = ((_e403 - (_e405 * 0.5f)) / vec2(_e394));
let _e411 = given.uSize;
let _e414 = (_e409 / vec2((0.5f + _e411)));
let _e416 = given.uWorld;
let _e417 = (_e416 > 0.5f);
phi_4450_ = _e414;
if _e417 {
param_71 = _e414;
let _e418 = worldStand_f((&param_71));
phi_4450_ = _e418;
}
let _e420 = phi_4450_;
param_72 = _e420;
let _e421 = render_f((&param_72));
let _e422 = max(_e421, vec3<f32>(0f, 0f, 0f));
phi_4451_ = _e422;
if _e417 {
param_73 = _e422;
param_74 = _e409;
let _e423 = worldColour_f((&param_73), (&param_74));
phi_4451_ = _e423;
}
let _e425 = phi_4451_;
param_75 = _e425;
let _e427 = given.uHue;
param_76 = _e427;
let _e428 = hueShift_f((&param_75), (&param_76));
param_77 = _e428;
let _e429 = grade_f((&param_77));
let _e431 = given.uTime;
param_78 = (_e403 + vec2((fract(_e431) * 91.7f)));
let _e436 = hash21_f((&param_78));
let _e441 = clamp((_e429 + vec3(((_e436 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e441.x, _e441.y, _e441.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
