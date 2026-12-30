const table_0: array<f32, 5> = array<f32, 5>(0.13f, 0.1f, -0.1f, 0.12f, -0.1f);
const table_1: array<f32, 5> = array<f32, 5>(-9f, -0.75f, -9f, -0.42f, -0.2f);
const table_2: array<f32, 5> = array<f32, 5>(5.4f, 4.4f, 3.6f, 3f, 2.5f);
const table_3: array<f32, 5> = array<f32, 5>(0.14f, -0.22f, 0.26f, -0.2f, 0.1f);
const table_4: array<f32, 5> = array<f32, 5>(-0.42f, 0.6f, -0.78f, 0.3f, -0.06f);
const table_5: array<f32, 5> = array<f32, 5>(1.2f, 0.95f, 0.75f, 0.62f, 0.5f);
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
var<private> gLv: array<f32, 5>;
var<private> gAny: f32;
var<private> gRich: f32;
var<private> gTurn: f32;
var<private> gFine: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e290 = (*p);
(*p) = fract((_e290 * vec2<f32>(105.354f, 406.228f)));
let _e293 = (*p);
let _e294 = (*p);
let _e297 = (*p);
(*p) = (_e297 + vec2(dot(_e293, (_e294 + vec2<f32>(47.04f, 47.04f)))));
let _e301 = (*p)[0u];
let _e303 = (*p)[1u];
return fract((_e301 * _e303));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e290 = (*c);
let _e298 = (*c)[2u];
let _e302 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e290.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e302)) * _e298);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e292 = (*c_1);
let _e297 = (*c_1);
let _e303 = (*c_1)[2u];
let _e305 = (*c_1)[1u];
let _e308 = mix(vec4<f32>(_e292.z, _e292.y, -1f, 0.6666667f), vec4<f32>(_e297.y, _e297.z, 0f, -0.33333334f), vec4(step(_e303, _e305)));
q = _e308;
let _e311 = (*c_1)[0u];
let _e316 = (*c_1)[0u];
let _e321 = q[0u];
let _e322 = (*c_1)[0u];
r = mix(vec4<f32>(_e308.x, _e308.y, _e308.w, _e311), vec4<f32>(_e316, _e308.y, _e308.z, _e308.x), vec4(step(_e321, _e322)));
let _e327 = r[0u];
let _e329 = r[3u];
let _e331 = r[1u];
let _e333 = (_e327 - min(_e329, _e331));
let _e335 = r[2u];
let _e336 = r[3u];
let _e337 = r[1u];
let _e344 = r[0u];
let _e347 = r[0u];
return vec3<f32>(abs((_e335 + ((_e336 - _e337) / ((6f * _e333) + 0.000001f)))), (_e333 / (_e344 + 0.000001f)), _e347);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4593_: bool;
let _e294 = given.uCalm;
let _e295 = (_e294 <= 0f);
phi_4593_ = _e295;
if _e295 {
let _e297 = given.uPull;
phi_4593_ = (_e297 <= 0f);
}
let _e300 = phi_4593_;
if _e300 {
let _e301 = (*c_2);
return _e301;
}
let _e302 = (*c_2);
param = _e302;
let _e303 = gradeToHsv_f((&param));
h = _e303;
let _e305 = given.uArcMid;
let _e307 = given.uArcWide;
let _e309 = h[0u];
let _e317 = h[1u];
let _e320 = h[2u];
param_1 = vec3<f32>(fract((_e305 + (_e307 * sin((6.2831855f * (_e309 - 0.32f)))))), (_e317 * 0.9f), _e320);
let _e322 = gradeToRgb_f((&param_1));
let _e323 = (*c_2);
let _e325 = given.uPull;
(*c_2) = mix(_e323, _e322, vec3(_e325));
let _e328 = (*c_2);
let _e330 = (*c_2);
(*c_2) = mix(_e330, vec3(dot(_e328, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e294));
let _e334 = min(_e294, 0.5f);
let _e335 = (*c_2);
return ((_e335 * (1f - (0.2f * _e334))) + vec3((0.024f * _e334)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e291 = (*turn);
let _e292 = (_e291 * 6.2831855f);
let _e293 = cos(_e292);
let _e294 = (*c_3);
let _e296 = (*c_3);
let _e301 = (*c_3);
return (((_e294 * _e293) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e296) * sin(_e292))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e301)) * (1f - _e293)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e290 = (*c_4);
return dot(_e290, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5182_: f32;
var phi_5183_: vec3<f32>;
var phi_5184_: f32;
let _e294 = (*c_5);
let _e298 = given.uTouch[0u];
(*c_5) = (min(_e294, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e298)));
let _e302 = (*c_5);
let _e305 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e302, vec3((1f + (select(1.1f, 0.7f, (_e305 < 0f)) * _e305)))), vec3<f32>(0f, 0f, 0f));
let _e313 = (*c_5);
param_2 = _e313;
let _e314 = worldLight_f((&param_2));
let _e317 = given.uTouch[3u];
phi_5182_ = _e314;
if (_e317 > 0f) {
let _e319 = (*c_5);
(*c_5) = max((_e319 + vec3((_e317 * (1f - (2f * min(_e314, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e327 = (*c_5);
param_3 = _e327;
let _e328 = worldLight_f((&param_3));
phi_5182_ = _e328;
}
let _e330 = phi_5182_;
let _e332 = given.uToned;
if (_e332 > 0f) {
let _e334 = clamp(_e330, 0f, 1f);
if (_e334 < 0.5f) {
let _e338 = given.uTones[0i];
let _e341 = given.uTones[1i];
phi_5183_ = mix(_e338, _e341, vec3(smoothstep(0f, 0.5f, _e334)));
} else {
let _e347 = given.uTones[1i];
let _e350 = given.uTones[2i];
phi_5183_ = mix(_e347, _e350, vec3(smoothstep(0.5f, 1f, _e334)));
}
let _e355 = phi_5183_;
let _e356 = (*c_5);
(*c_5) = mix(_e356, _e355, vec3(_e332));
}
let _e359 = (*c_5);
param_4 = _e359;
let _e360 = worldLight_f((&param_4));
let _e362 = (*c_5);
let _e365 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e360), _e362, vec3((1f + (select(1.2f, 1f, (_e365 < 0f)) * _e365)))), vec3<f32>(0f, 0f, 0f));
let _e375 = given.uMist[3u];
if (_e375 > 0f) {
let _e378 = (*p_1)[1u];
let _e380 = clamp((0.5f + _e378), 0f, 1f);
let _e382 = given.uMistFrom;
if (_e382 < 0f) {
phi_5184_ = mix(1f, (1f - _e380), -(_e382));
} else {
phi_5184_ = mix(1f, _e380, _e382);
}
let _e389 = phi_5184_;
let _e390 = (*c_5);
let _e392 = given.uMist;
(*c_5) = mix(_e390, _e392.xyz, vec3(clamp((_e375 * mix(1f, (1.4f * _e389), abs(_e382))), 0f, 1f)));
}
let _e401 = (*c_5);
let _e403 = given.uEdge;
let _e404 = (*p_1);
return (_e401 * (1f - (_e403 * smoothstep(0.3f, 1.05f, length((_e404 * vec2<f32>(0.8f, 1.1f)))))));
}
fn grain_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec3<f32>;
let _e291 = (*p_2);
let _e294 = fract((_e291.xyx * 0.1031f));
q_1 = (_e294 + vec3(dot(_e294, (_e294.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e301 = q_1[0u];
let _e303 = q_1[1u];
let _e306 = q_1[2u];
return fract(((_e301 + _e303) * _e306));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e290 = (*light);
(*light) = max(_e290, vec3<f32>(0f, 0f, 0f));
let _e292 = (*light);
let _e293 = (*light);
let _e297 = (*light);
(*light) = ((_e292 * (vec3<f32>(1f, 1f, 1f) + (_e293 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e297));
let _e300 = (*light);
return pow(_e300, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e291 = (*c_6);
let _e294 = (*c_6);
let _e295 = (*k);
return max(mix(vec3(dot(_e291, vec3<f32>(0.3f, 0.59f, 0.11f))), _e294, vec3(_e295)), vec3<f32>(0f, 0f, 0f));
}
fn along_f(k_1: ptr<function, i32>, y: ptr<function, f32>, deep: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: f32;
var param_7: vec3<f32>;
var param_8: f32;
var param_9: vec3<f32>;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: vec3<f32>;
var param_14: f32;
let _e304 = (*k_1);
let _e305 = f32(_e304);
let _e306 = (*k_1);
let _e309 = given.uKind[_e306];
param_5 = _e309;
let _e310 = gRich;
param_6 = _e310;
let _e311 = rich_f((&param_5), (&param_6));
let _e312 = (*y);
let _e317 = given.uLoop;
let _e322 = (0.5f + (0.5f * cos((6.2831855f * (((_e312 * 0.2f) + (_e305 * 0.37f)) - _e317)))));
let _e323 = (*y);
let _e333 = gTurn;
let _e335 = (*k_1);
let _e337 = table_0[_e335];
param_7 = _e311;
param_8 = ((1.5f * _e333) * _e337);
let _e339 = hueShift_f((&param_7), (&param_8));
param_9 = _e339;
param_10 = 1.3f;
let _e340 = rich_f((&param_9), (&param_10));
(*deep) = _e340;
let _e341 = (*deep);
let _e345 = gTurn;
let _e347 = (*k_1);
let _e349 = table_0[_e347];
param_11 = _e311;
param_12 = (-(_e345) * _e349);
let _e351 = hueShift_f((&param_11), (&param_12));
param_13 = _e351;
param_14 = 1.25f;
let _e352 = rich_f((&param_13), (&param_14));
return (mix(mix((_e341 * 0.5f), _e311, vec3(_e322)), (_e352 * 1.1f), vec3(((0.7f * (0.5f + (0.5f * cos((6.2831855f * (((_e323 * 0.33f) + (_e305 * 0.21f)) + (2f * _e317))))))) * _e322))) * (0.4f + (0.6f * _e322)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e290 = (*n);
return fract((sin((_e290 * 127.1f)) * 43758.547f));
}
fn end_f(k_2: ptr<function, i32>, id: ptr<function, f32>) -> f32 {
var param_15: f32;
var phi_4782_: f32;
var phi_4783_: f32;
var phi_4784_: f32;
let _e295 = (*k_2);
let _e297 = table_1[_e295];
let _e300 = given.uOwn[0i];
phi_4782_ = _e297;
if (_e300 > 0f) {
let _e302 = (*k_2);
let _e304 = table_2[_e302];
let _e305 = (*id);
let _e307 = (*k_2);
param_15 = ((_e305 * 1.7f) + (f32(_e307) * 2.9f));
let _e311 = hash11_f((&param_15));
phi_4782_ = mix(_e297, (_e304 * ((0.75f * _e311) - 0.42f)), (_e300 * smoothstep(0f, 0.2f, _e300)));
}
let _e319 = phi_4782_;
let _e322 = given.uOwn[2i];
phi_4783_ = _e319;
if (_e322 < 0f) {
let _e324 = (*k_2);
let _e326 = table_2[_e324];
let _e327 = (*k_2);
phi_4783_ = mix(_e319, (_e326 * (-0.3f - (0.02f * f32(_e327)))), (-(_e322) * (1f - max(_e300, 0f))));
}
let _e338 = phi_4783_;
let _e339 = gAny;
phi_4784_ = _e338;
if (_e339 > 0f) {
let _e343 = given.uOwn[1i];
let _e347 = given.uOwn[6i];
phi_4784_ = (_e338 - (9f * max(max(_e343, 0f), max(abs(_e347), max(-(_e300), 0f)))));
}
let _e356 = phi_4784_;
return _e356;
}
fn upAt_f(k_3: ptr<function, i32>, y_1: ptr<function, f32>) -> f32 {
let _e292 = (*y_1);
let _e293 = (*k_3);
let _e295 = table_2[_e293];
return ((_e292 / (_e295 * 0.5f)) - 0.3f);
}
fn shape_f(k_4: ptr<function, i32>, y_2: ptr<function, f32>, id_1: ptr<function, f32>) -> f32 {
var param_16: i32;
var param_17: f32;
var param_18: f32;
let _e295 = (*k_4);
param_16 = _e295;
let _e296 = (*y_2);
param_17 = _e296;
let _e297 = upAt_f((&param_16), (&param_17));
let _e300 = given.uOwn[1i];
let _e301 = (*id_1);
let _e303 = (*k_4);
param_18 = ((_e301 * 3.1f) + f32(_e303));
let _e306 = hash11_f((&param_18));
if (_e300 > 0f) {
let _e314 = (((_e297 - 0.1f) - (0.5f * (_e306 - 0.5f))) / (0.85f + (0.3f * _e306)));
return mix(1f, (1.15f * max((1f - (_e314 * _e314)), 0f)), _e300);
}
if (_e300 < 0f) {
let _e322 = max((1f - _e297), 0f);
return mix(1f, (0.14f + ((0.32f * _e322) * _e322)), -(_e300));
}
return 1f;
}
fn middle_f(k_5: ptr<function, i32>, y_3: ptr<function, f32>) -> f32 {
var param_19: i32;
var param_20: f32;
var phi_4779_: f32;
var phi_4776_: f32;
var phi_4771_: f32;
var phi_4772_: f32;
var phi_4773_: f32;
let _e298 = (*k_5);
let _e299 = f32(_e298);
let _e300 = (*k_5);
let _e302 = table_2[_e300];
let _e304 = given.uTime;
let _e307 = given.uTravel;
let _e309 = ((_e304 * 0.1f) + (_e307 * 0.03f));
let _e310 = (*y_3);
let _e314 = (0.6f + (0.25f * clamp((1.5f - _e310), 0f, 1f)));
let _e315 = gAny;
if (_e315 > 0f) {
let _e317 = (*k_5);
param_19 = _e317;
let _e318 = (*y_3);
param_20 = _e318;
let _e319 = upAt_f((&param_19), (&param_20));
let _e320 = (*k_5);
let _e322 = table_3[_e320];
let _e325 = (*y_3);
let _e326 = (((_e322 * _e302) * 0.4f) * _e325);
let _e328 = (*y_3);
let _e339 = (*y_3);
let _e348 = (_e314 * (((0.1f * _e302) * sin((((_e328 * 0.45f) + (_e309 * (0.8f + (0.17f * _e299)))) + (_e299 * 2.1f)))) + ((0.035f * _e302) * sin((((_e339 * 1.2f) - (_e309 * 1.3f)) + (_e299 * 4f))))));
let _e349 = (*k_5);
let _e351 = table_4[_e349];
let _e352 = (_e351 * _e302);
let _e355 = given.uOwn[2i];
phi_4779_ = _e348;
phi_4776_ = _e326;
phi_4771_ = _e352;
if (_e355 < 0f) {
let _e357 = (_e299 * 3f);
phi_4779_ = (_e348 * (1f + (0.85f * _e355)));
phi_4776_ = (_e326 * (1f + _e355));
phi_4771_ = mix(_e352, ((((_e357 - (floor((_e357 / 5f)) * 5f)) - 2f) * 0.34f) * _e302), -(_e355));
}
let _e373 = phi_4779_;
let _e375 = phi_4776_;
let _e377 = phi_4771_;
phi_4772_ = _e377;
if (_e355 > 0f) {
phi_4772_ = (_e377 + ((_e355 * _e302) * ((0.3f * sin((((_e319 * (2.4f + (0.5f * _e299))) - (_e309 * (0.7f + (0.1f * _e299)))) + (_e299 * 2.4f)))) + (0.1f * sin((((_e319 * 5.3f) + _e309) + _e299))))));
}
let _e400 = phi_4772_;
let _e403 = given.uOwn[7i];
phi_4773_ = _e400;
if (_e403 > 0f) {
let _e406 = max((1.3f - _e319), 0f);
phi_4773_ = (_e400 + ((_e403 * _e302) * (((((0.26f * _e406) * _e406) - 0.35f) + ((0.07f * _e406) * sin((((_e319 * 4.5f) + (_e304 * 0.8f)) + (_e299 * 1.9f))))) + ((0.02f * _e406) * sin((((_e319 * 11f) + (_e304 * 1.5f)) + _e299))))));
}
let _e431 = phi_4773_;
return ((_e431 + _e375) + _e373);
}
let _e434 = (*k_5);
let _e436 = table_4[_e434];
let _e438 = (*k_5);
let _e440 = table_3[_e438];
let _e443 = (*y_3);
let _e447 = (*y_3);
let _e458 = (*y_3);
return (((_e436 * _e302) + (((_e440 * _e302) * 0.4f) * _e443)) + (_e314 * (((0.1f * _e302) * sin((((_e447 * 0.45f) + (_e309 * (0.8f + (0.17f * _e299)))) + (_e299 * 2.1f)))) + ((0.035f * _e302) * sin((((_e458 * 1.2f) - (_e309 * 1.3f)) + (_e299 * 4f)))))));
}
fn across_f(k_6: ptr<function, i32>, P: ptr<function, vec2<f32>>, id_2: ptr<function, f32>) -> f32 {
var param_21: i32;
var param_22: f32;
var phi_4781_: f32;
var phi_4780_: f32;
let _e296 = (*P)[0u];
let _e297 = (*k_6);
param_21 = _e297;
let _e299 = (*P)[1u];
param_22 = _e299;
let _e300 = middle_f((&param_21), (&param_22));
let _e301 = (_e296 - _e300);
(*id_2) = 0f;
let _e304 = given.uOwn[0i];
phi_4780_ = _e301;
if (_e304 > 0f) {
let _e306 = (*k_6);
let _e308 = table_2[_e306];
let _e313 = ((_e308 * 0.4f) * exp2((3.2f * (1f - _e304))));
(*id_2) = floor(((_e301 / _e313) + 0.5f));
let _e317 = (*id_2);
let _e319 = (_e301 - (_e317 * _e313));
let _e320 = (*id_2);
phi_4781_ = _e319;
if (_e320 != 0f) {
let _e324 = (*P)[1u];
let _e325 = (*id_2);
let _e331 = (*id_2);
let _e335 = given.uTime;
let _e342 = given.uOwn[2i];
phi_4781_ = (_e319 + ((((0.1f * _e313) * _e304) * sin((((_e324 * (0.7f + (0.2f * sin((_e325 * 5f))))) + (_e331 * 2.3f)) + (_e335 * 0.1f)))) * (1f + min(_e342, 0f))));
}
let _e348 = phi_4781_;
phi_4780_ = _e348;
}
let _e350 = phi_4780_;
return _e350;
}
fn wide_f(k_7: ptr<function, i32>) -> f32 {
var phi_4769_: f32;
var phi_4770_: f32;
let _e293 = (*k_7);
let _e295 = gLv[_e293];
let _e299 = (*k_7);
let _e301 = table_2[_e299];
let _e304 = (*k_7);
let _e306 = table_5[_e304];
let _e307 = ((((0.07f + (0.8f * sqrt(_e295))) * _e301) * 0.3f) * _e306);
let _e310 = given.uOwn[0i];
phi_4769_ = _e307;
if (_e310 > 0f) {
let _e313 = (*k_7);
let _e315 = table_2[_e313];
phi_4769_ = mix(_e307, ((_e307 * 0.2f) + (0.018f * _e315)), _e310);
}
let _e320 = phi_4769_;
phi_4770_ = _e320;
if (_e310 < 0f) {
phi_4770_ = (_e320 * (1f - (1.9f * _e310)));
}
let _e326 = phi_4770_;
return _e326;
}
fn twist_f(k_8: ptr<function, i32>, y_4: ptr<function, f32>) -> f32 {
var param_23: i32;
var param_24: f32;
var param_25: i32;
var param_26: f32;
var phi_4786_: f32;
var phi_4787_: f32;
let _e295 = (*k_8);
let _e296 = f32(_e295);
let _e298 = given.uTime;
let _e301 = given.uTravel;
let _e303 = ((_e298 * 0.08f) + (_e301 * 0.025f));
let _e304 = gAny;
if (_e304 > 0f) {
let _e306 = (*y_4);
let _e314 = (_e296 * 1.9f);
let _e318 = (*y_4);
let _e328 = given.uOwn[2i];
let _e332 = (((0.85f * sin((((_e306 * (0.45f + (0.07f * _e296))) + (_e303 * (1f + (0.3f * _e296)))) + _e314))) + (0.25f * sin((((_e318 * 1.3f) - (_e303 * 1.7f)) + _e296)))) * (1f + (0.9f * min(_e328, 0f))));
phi_4786_ = _e332;
if (_e328 > 0f) {
let _e335 = (*k_8);
param_23 = _e335;
let _e336 = (*y_4);
param_24 = _e336;
let _e337 = upAt_f((&param_23), (&param_24));
phi_4786_ = (_e332 + ((_e328 * 1.5f) * sin(((((_e337 * (2.4f + (0.5f * _e296))) - (_e303 * (0.7f + (0.1f * _e296)))) + (_e296 * 2.4f)) + 0.9f))));
}
let _e352 = phi_4786_;
let _e355 = given.uOwn[7i];
phi_4787_ = _e352;
if (_e355 > 0f) {
let _e358 = (*k_8);
param_25 = _e358;
let _e359 = (*y_4);
param_26 = _e359;
let _e360 = upAt_f((&param_25), (&param_26));
phi_4787_ = (_e352 + ((0.4f * _e355) * sin((((_e360 * 5f) + (_e298 * 0.8f)) + _e314))));
}
let _e369 = phi_4787_;
return _e369;
}
let _e370 = (*y_4);
let _e382 = (*y_4);
return ((0.85f * sin((((_e370 * (0.45f + (0.07f * _e296))) + (_e303 * (1f + (0.3f * _e296)))) + (_e296 * 1.9f)))) + (0.25f * sin((((_e382 * 1.3f) - (_e303 * 1.7f)) + _e296))));
}
fn fold_f(k_9: ptr<function, i32>, y_5: ptr<function, f32>) -> f32 {
var phi_4785_: f32;
let _e291 = (*k_9);
if (_e291 == 4i) {
let _e294 = given.uHits;
phi_4785_ = _e294;
} else {
let _e296 = given.uCue;
phi_4785_ = _e296;
}
let _e298 = phi_4785_;
let _e300 = (*k_9);
let _e306 = (*y_5);
let _e307 = (_e306 - (2.2f - ((1f - _e298) * (4.2f + (0.3f * f32(_e300))))));
return (sqrt(_e298) * exp(((_e307 * -2.5f) * (_e307 * 2.5f))));
}
fn cover_f(k_10: ptr<function, i32>, P_1: ptr<function, vec2<f32>>, e: ptr<function, f32>) -> f32 {
var param_27: i32;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: i32;
var param_31: i32;
var param_32: f32;
var param_33: i32;
var param_34: f32;
var param_35: f32;
var param_36: i32;
var param_37: f32;
var param_38: i32;
var param_39: i32;
var param_40: f32;
var param_41: i32;
var param_42: f32;
var param_43: i32;
var param_44: f32;
let _e311 = gAny;
if (_e311 > 0f) {
let _e313 = (*k_10);
param_27 = _e313;
let _e314 = (*P_1);
param_28 = _e314;
let _e315 = across_f((&param_27), (&param_28), (&param_29));
let _e316 = param_29;
let _e317 = (*k_10);
param_30 = _e317;
let _e318 = wide_f((&param_30));
let _e319 = (*k_10);
param_31 = _e319;
let _e321 = (*P_1)[1u];
param_32 = _e321;
let _e322 = twist_f((&param_31), (&param_32));
let _e327 = (*k_10);
param_33 = _e327;
let _e328 = (*P_1)[1u];
param_34 = _e328;
param_35 = _e316;
let _e329 = shape_f((&param_33), (&param_34), (&param_35));
let _e330 = ((_e318 * max(abs(cos(_e322)), 0.05f)) * _e329);
let _e331 = (*e);
let _e333 = (*e);
let _e337 = (*e);
let _e339 = (*e);
let _e340 = (*P_1)[1u];
let _e341 = (*k_10);
param_36 = _e341;
param_37 = _e316;
let _e342 = end_f((&param_36), (&param_37));
return ((smoothstep((_e330 + _e331), (_e330 - _e333), abs(_e315)) * smoothstep(-(_e337), _e339, (_e340 - _e342))) * smoothstep(0f, 0.03f, _e330));
}
let _e348 = (*k_10);
param_38 = _e348;
let _e349 = wide_f((&param_38));
let _e350 = (*k_10);
param_39 = _e350;
let _e352 = (*P_1)[1u];
param_40 = _e352;
let _e353 = twist_f((&param_39), (&param_40));
let _e356 = (*k_10);
param_41 = _e356;
let _e357 = (*P_1)[1u];
param_42 = _e357;
let _e358 = fold_f((&param_41), (&param_42));
let _e361 = ((_e349 * cos(_e353)) * (1f + (0.1f * _e358)));
let _e362 = (*e);
let _e364 = (*e);
let _e367 = (*P_1)[0u];
let _e368 = (*k_10);
param_43 = _e368;
let _e369 = (*P_1)[1u];
param_44 = _e369;
let _e370 = middle_f((&param_43), (&param_44));
let _e374 = (*e);
let _e376 = (*e);
let _e377 = (*P_1)[1u];
let _e378 = (*k_10);
let _e380 = table_1[_e378];
return (smoothstep((_e361 + _e362), (_e361 - _e364), abs((_e367 - _e370))) * smoothstep(-(_e374), _e376, (_e377 - _e380)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
let _e295 = (*p_3);
let _e296 = floor(_e295);
let _e297 = (*p_3);
let _e298 = fract(_e297);
f = ((_e298 * _e298) * (vec2<f32>(3f, 3f) - (_e298 * 2f)));
param_45 = _e296;
let _e303 = hash21_f((&param_45));
param_46 = (_e296 + vec2<f32>(1f, 0f));
let _e305 = hash21_f((&param_46));
let _e307 = f[0u];
param_47 = (_e296 + vec2<f32>(0f, 1f));
let _e310 = hash21_f((&param_47));
param_48 = (_e296 + vec2<f32>(1f, 1f));
let _e312 = hash21_f((&param_48));
let _e313 = f[0u];
let _e316 = f[1u];
return mix(mix(_e303, _e305, _e307), mix(_e310, _e312, _e313), _e316);
}
fn wall_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_49: vec2<f32>;
var param_50: vec2<f32>;
let _e292 = (*p_4);
let _e294 = (*p_4);
let _e296 = dot((_e292 - vec2<f32>(-0.3f, 0.25f)), (_e294 - vec2<f32>(-0.3f, 0.25f)));
let _e302 = (*p_4);
param_49 = (_e302 * 60f);
let _e304 = noise_f((&param_49));
let _e307 = (*p_4);
param_50 = (_e307 * vec2<f32>(9f, 5f));
let _e309 = noise_f((&param_50));
let _e314 = given.uKind[0i];
let _e315 = (_e314 * _e314);
let _e318 = given.uOwn[3i];
let _e330 = gLv[0i];
return ((((mix(vec3<f32>(1.75f, 1.68f, 1.56f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e315 * 2.4f)), vec3<f32>(0.28f, 0.28f, 0.28f)) * max(_e318, 0f)) + (((vec3<f32>(0.05f, 0.05f, 0.05f) + (_e315 * 0.95f)) * max(-(_e318), 0f)) * (0.8f + (0.3f * _e330)))) * (0.6f + (0.55f * exp((_e296 * -1.3f))))) * ((0.96f + (0.05f * _e304)) + (0.05f * _e309)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e290 = (*a);
let _e291 = cos(_e290);
let _e292 = (*a);
let _e293 = sin(_e292);
return mat2x2<f32>(vec2<f32>(_e291, -(_e293)), vec2<f32>(_e293, _e291));
}
fn cloth_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_51: f32;
var param_52: f32;
var L: vec3<f32>;
var param_53: vec2<f32>;
var param_54: i32;
var param_55: vec2<f32>;
var param_56: f32;
var P_2: vec2<f32>;
var C: vec3<f32>;
var q_2: vec3<f32>;
var param_57: i32;
var param_58: f32;
var param_59: i32;
var param_60: f32;
var param_61: i32;
var param_62: i32;
var param_63: f32;
var param_64: i32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: i32;
var param_68: f32;
var param_69: f32;
var n_1: vec3<f32>;
var param_70: f32;
var param_71: i32;
var param_72: f32;
var param_73: i32;
var param_74: f32;
var param_75: f32;
var param_76: i32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: i32;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: i32;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: f32;
var m: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var phi_4789_: f32;
var phi_4788_: i32;
var local: f32;
var phi_4794_: vec3<f32>;
var phi_4913_: vec3<f32>;
var phi_4793_: vec3<f32>;
var phi_4792_: vec3<f32>;
var phi_4791_: i32;
var phi_4843_: f32;
var phi_4795_: f32;
var phi_4797_: f32;
var phi_4823_: f32;
var phi_4814_: f32;
var phi_4802_: f32;
var phi_4800_: f32;
var phi_4828_: f32;
var phi_4803_: f32;
var phi_4810_: f32;
var phi_4808_: f32;
var phi_4834_: f32;
var phi_4893_: f32;
var phi_4868_: f32;
var phi_4848_: i32;
var phi_4860_: f32;
var phi_4861_: f32;
var phi_4865_: vec3<f32>;
var phi_4880_: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var phi_4876_: vec3<f32>;
var phi_4881_: vec3<f32>;
var phi_4939_: f32;
var phi_4896_: vec3<f32>;
var phi_4936_: f32;
var phi_4941_: vec3<f32>;
var phi_4964_: vec3<f32>;
var phi_4963_: f32;
var phi_4970_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: i32;
var local_8: f32;
let _e340 = given.uTime;
let _e342 = sin((_e340 * 0.07f));
let _e348 = vec3<f32>((0.3f * _e342), (0.1f * sin(((_e340 * 0.05f) + 1f))), 0f);
ro = _e348;
let _e350 = (*p_5)[0u];
let _e354 = (*p_5)[1u];
rd = normalize(vec3<f32>((_e350 - (_e342 * 0.030000001f)), _e354, 1.05f));
let _e359 = given.uOwn[6i];
if (_e359 != 0f) {
param_51 = ((-0.2f - (0.3f * max(_e359, 0f))) + (0.5f * max(-(_e359), 0f)));
let _e368 = rot_f((&param_51));
let _e369 = rd;
let _e371 = (_e369.yz * _e368);
rd[1u] = _e371.x;
rd[2u] = _e371.y;
} else {
param_52 = -0.2f;
let _e376 = rot_f((&param_52));
let _e377 = rd;
let _e379 = (_e377.yz * _e376);
rd[1u] = _e379.x;
rd[2u] = _e379.y;
}
L = vec3<f32>(-0.6005708f, 0.4504281f, -0.6606279f);
let _e386 = given.uTravel;
let _e388 = ((_e340 * 0.12f) + (_e386 * 0.03f));
let _e391 = given.uOwn[3i];
let _e392 = max(_e391, 0f);
let _e393 = abs(_e359);
let _e398 = ((-1.22f * min(_e359, 0f)) - (1.05f * max(_e359, 0f)));
let _e399 = (_e391 != 0f);
phi_4913_ = vec3<f32>(0f, 0f, 0f);
phi_4793_ = vec3<f32>(0f, 0f, 0f);
if _e399 {
let _e400 = (*p_5);
param_53 = _e400;
let _e401 = wall_f((&param_53));
phi_4794_ = _e401;
if (_e393 < 1f) {
let _e404 = rd;
let _e408 = rd[2u];
phi_4789_ = 1f;
phi_4788_ = 0i;
loop {
let _e413 = phi_4789_;
let _e415 = phi_4788_;
local = _e413;
if (_e415 < 5i) {
let _e418 = table_2[_e415];
let _e419 = (6.4f - _e418);
let _e421 = gLv[_e415];
let _e425 = L[2u];
param_54 = _e415;
param_55 = ((_e348.xy + ((_e404.xy * 6.4f) / vec2(_e408))) + (((vec2<f32>(-0.6005708f, 0.4504281f) / vec2(-(_e425))) * _e419) * 0.3f));
param_56 = (0.1f + (0.16f * _e419));
let _e434 = cover_f((&param_54), (&param_55), (&param_56));
local_5 = (_e413 * (1f - ((0.2f + (0.25f * _e421)) * _e434)));
continue;
} else {
break;
}
continuing {
let _e1055 = local_5;
phi_4789_ = _e1055;
phi_4788_ = (_e415 + 1i);
}
}
let _e440 = local;
phi_4794_ = (_e401 * mix(_e440, 1f, _e393));
}
let _e444 = phi_4794_;
phi_4913_ = _e401;
phi_4793_ = _e444;
}
let _e446 = phi_4913_;
let _e448 = phi_4793_;
phi_4792_ = _e448;
phi_4791_ = 0i;
loop {
let _e450 = phi_4792_;
let _e452 = phi_4791_;
local_4 = _e450;
if (_e452 < 5i) {
let _e455 = table_2[_e452];
let _e456 = f32(_e452);
let _e458 = rd;
let _e461 = ro[2u];
let _e465 = rd[2u];
P_2 = (_e348.xy + ((_e458.xy * (_e455 - _e461)) / vec2(_e465)));
let _e469 = (_e393 > 0f);
phi_4843_ = 1f;
phi_4795_ = _e455;
if _e469 {
let _e470 = sin(_e398);
let _e471 = cos(_e398);
let _e473 = vec3<f32>(0f, _e470, -(_e471));
let _e476 = vec3<f32>(0f, ((0.26f * _e359) * _e455), _e455);
C = _e476;
let _e477 = rd;
let _e478 = dot(_e477, _e473);
let _e482 = (dot((_e476 - _e348), _e473) / min(_e478, -0.001f));
let _e488 = (_e348 + (_e477 * max(_e482, 0.1f)));
q_2 = _e488;
let _e490 = q_2[0u];
let _e497 = C[1u];
P_2 = vec2<f32>(_e490, ((dot((_e488 - _e476), vec3<f32>(0f, _e471, _e470)) * mix(1f, 0.42f, _e393)) + _e497));
phi_4843_ = (smoothstep(-0.02f, -0.12f, _e478) * step(0.1f, _e482));
phi_4795_ = _e482;
}
let _e501 = phi_4843_;
let _e503 = phi_4795_;
let _e507 = gAny;
let _e513 = ((0.004f + ((0.006f * abs((_e455 - 3.6f))) * (1f - (0.85f * _e507)))) * max(_e503, _e455));
param_57 = _e452;
let _e515 = P_2[1u];
param_58 = _e515;
let _e516 = fold_f((&param_57), (&param_58));
param_59 = _e452;
let _e517 = P_2[1u];
param_60 = _e517;
let _e518 = twist_f((&param_59), (&param_60));
let _e519 = cos(_e518);
param_61 = _e452;
let _e520 = wide_f((&param_61));
let _e523 = (_e520 * (1f + (0.1f * _e516)));
let _e526 = P_2[0u];
param_62 = _e452;
let _e527 = P_2[1u];
param_63 = _e527;
let _e528 = middle_f((&param_62), (&param_63));
let _e530 = gAny;
phi_4823_ = 0f;
phi_4814_ = _e518;
phi_4802_ = (_e523 * _e519);
phi_4800_ = (_e526 - _e528);
if (_e530 > 0f) {
param_64 = _e452;
let _e532 = P_2;
param_65 = _e532;
let _e533 = across_f((&param_64), (&param_65), (&param_66));
let _e534 = param_66;
param_67 = _e452;
let _e535 = P_2[1u];
param_68 = _e535;
param_69 = _e534;
let _e536 = shape_f((&param_67), (&param_68), (&param_69));
let _e543 = (((_e523 * _e536) * select(1f, -1f, (_e519 < 0f))) * max(abs(_e519), 0.06f));
if (_e543 < 0f) {
phi_4797_ = min(_e543, -0.002f);
} else {
phi_4797_ = max(_e543, 0.002f);
}
let _e548 = phi_4797_;
let _e554 = given.uOwn[0i];
phi_4823_ = _e534;
phi_4814_ = (_e518 + ((0.35f * sin((_e534 * 2f))) * max(_e554, 0f)));
phi_4802_ = _e548;
phi_4800_ = _e533;
}
let _e559 = phi_4823_;
let _e561 = phi_4814_;
let _e563 = phi_4802_;
let _e565 = phi_4800_;
let _e566 = (_e565 / _e563);
let _e567 = (_e456 * 0.6f);
let _e570 = gFine;
let _e572 = P_2[1u];
let _e580 = (((((_e566 * (4.2f + _e567)) * _e570) + (_e572 * 0.5f)) + (_e388 * (0.7f + (0.1f * _e456)))) + (_e456 * 1.7f));
let _e583 = gFine;
let _e585 = P_2[1u];
let _e590 = (((((_e566 * (9.5f - _e456)) * _e583) - (_e585 * 0.8f)) - (_e388 * 0.9f)) + _e567);
let _e595 = ((0.5f * sin(_e580)) + (0.22f * sin(_e590)));
let _e602 = (((0.62f * cos(_e580)) + (0.42f * cos(_e590))) + (0.5f * _e566));
let _e605 = given.uOwn[5i];
phi_4828_ = _e595;
phi_4803_ = _e602;
if (_e605 < 0f) {
phi_4828_ = (_e595 * (1f + (0.9f * _e605)));
phi_4803_ = mix(_e602, (0.35f * _e566), -(_e605));
}
let _e614 = phi_4828_;
let _e616 = phi_4803_;
phi_4810_ = _e616;
if (_e605 > 0f) {
phi_4810_ = (_e616 + ((_e605 * 0.35f) * cos(((_e590 * 1.6f) + _e566))));
}
let _e625 = phi_4810_;
let _e626 = P_2[1u];
if (_e452 == 4i) {
let _e629 = given.uHits;
phi_4808_ = _e629;
} else {
let _e631 = given.uCue;
phi_4808_ = _e631;
}
let _e633 = phi_4808_;
let _e642 = P_2[1u];
n_1 = normalize(vec3<f32>(-(_e625), ((0.25f * sin((((_e642 * 1.3f) + (_e456 * 2f)) + _e388))) - ((1.6f * _e516) * ((_e626 - (2.2f - ((1f - _e633) * (4.2f + (0.3f * _e456))))) * 2.5f))), -1f));
param_70 = _e561;
let _e654 = rot_f((&param_70));
let _e655 = n_1;
let _e657 = (_e655.xz * _e654);
n_1[0u] = _e657.x;
n_1[2u] = _e657.y;
if (_e519 < 0f) {
let _e663 = n_1;
n_1 = -(_e663);
}
let _e665 = gAny;
if (_e665 > 0f) {
let _e667 = n_1;
n_1 = (_e667 / vec3(max(length(_e667), 0.2f)));
}
param_71 = _e452;
param_72 = _e559;
let _e672 = end_f((&param_71), (&param_72));
let _e677 = gAny;
if (_e677 > 0f) {
phi_4834_ = min(_e513, (0.5f * abs(_e563)));
} else {
phi_4834_ = _e513;
}
let _e683 = phi_4834_;
let _e684 = abs(_e563);
let _e685 = (_e683 / _e684);
let _e691 = P_2[1u];
let _e694 = (smoothstep((1f + _e685), (1f - _e685), abs(_e566)) * smoothstep(-(_e513), _e513, (_e691 - (_e672 + ((_e455 * 0.021000002f) * _e614)))));
let _e695 = gAny;
phi_4893_ = _e694;
if (_e695 > 0f) {
param_73 = _e452;
let _e698 = P_2[1u];
param_74 = _e698;
param_75 = _e559;
let _e699 = shape_f((&param_73), (&param_74), (&param_75));
phi_4893_ = (_e694 * (_e501 * smoothstep(0f, (0.012f * _e455), (_e684 * max((_e699 * 3f), 0f)))));
}
let _e707 = phi_4893_;
let _e708 = n_1;
let _e709 = rd;
let _e712 = (_e452 + 1i);
local_7 = _e712;
phi_4868_ = 1f;
phi_4848_ = _e712;
loop {
let _e714 = phi_4868_;
let _e716 = phi_4848_;
local_1 = _e714;
local_2 = _e714;
local_3 = _e714;
if (_e716 < min((_e452 + 3i), 5i)) {
let _e721 = table_2[_e716];
let _e722 = (_e455 - _e721);
let _e723 = P_2;
let _e725 = L[2u];
param_76 = _e716;
param_77 = (_e723 + (((vec2<f32>(-0.6005708f, 0.4504281f) / vec2(-(_e725))) * _e722) * 0.55f));
param_78 = (0.05f + (0.12f * _e722));
let _e734 = cover_f((&param_76), (&param_77), (&param_78));
local_8 = (_e714 * (1f - (0.6f * _e734)));
continue;
} else {
break;
}
continuing {
let _e1082 = local_8;
phi_4868_ = _e1082;
phi_4848_ = (_e716 + 1i);
}
}
param_79 = _e452;
let _e739 = P_2[1u];
param_80 = _e739;
let _e740 = along_f((&param_79), (&param_80), (&param_81));
let _e741 = param_81;
let _e744 = given.uOwn[7i];
phi_4865_ = _e740;
if (_e744 < 0f) {
param_82 = (_e712 - (i32(floor((f32(_e712) / f32(5i)))) * 5i));
let _e753 = P_2[1u];
param_83 = _e753;
let _e754 = along_f((&param_82), (&param_83), (&param_84));
let _e761 = P_2[1u];
let _e766 = (((_e761 * 4.2f) / sqrt(_e455)) + (0.25f * _e614));
let _e775 = abs((fract(_e766) - 0.5f));
let _e780 = smoothstep(0.19f, 0.31f, _e775);
let _e781 = smoothstep(0.19f, 0.31f, abs((fract((((_e566 * (3f + (2f * (_e456 - (floor((_e456 / 2f)) * 2f))))) * 0.5f) + 0.5f)) - 0.5f)));
if ((_e452 == 1i) || (_e452 == 3i)) {
phi_4861_ = _e781;
} else {
if (_e452 == 0i) {
phi_4860_ = _e780;
} else {
phi_4860_ = abs((_e780 - _e781));
}
let _e789 = phi_4860_;
phi_4861_ = _e789;
}
let _e791 = phi_4861_;
let _e804 = P_2[1u];
let _e813 = given.uRes[1u];
phi_4865_ = (mix(_e740, (mix(_e754, vec3<f32>(0.75f, 0.75f, 0.75f), vec3<f32>(0.5f, 0.5f, 0.5f)) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((-(_e744) * max(_e791, ((smoothstep(0.1f, 0.02f, abs((fract((_e766 * 4f)) - 0.5f))) * step(0.4f, _e775)) * 0.8f))))) * (1f + (((0.3f * _e744) * (0.5f + (0.5f * sin(((_e804 * 160f) / _e455))))) * smoothstep(0.004f, 0.001f, (1f / _e813)))));
}
let _e820 = phi_4865_;
let _e821 = n_1;
let _e825 = clamp((0.5f + (0.5f * dot(_e821, vec3<f32>(-0.6005708f, 0.4504281f, -0.6606279f)))), 0f, 1f);
let _e829 = clamp(dot(-(_e821), vec3<f32>(0.74720323f, 0.14944065f, 0.64757615f)), 0f, 1f);
let _e830 = rd;
let _e835 = pow(clamp(dot(_e821, normalize((vec3<f32>(-0.6005708f, 0.4504281f, -0.6606279f) - _e830))), 0f, 1f), 18f);
let _e836 = P_2[1u];
let _e841 = exp(-(pow(((_e836 - 0.5f) * 0.4761905f), 2f)));
let _e842 = gAny;
phi_4880_ = _e841;
if (_e842 > 0f) {
phi_4880_ = mix(_e841, 1f, max(_e393, (0.8f * abs(_e391))));
}
let _e849 = phi_4880_;
let _e854 = local_1;
param_85 = mix(_e820, (_e741 * dot(_e820, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3<f32>(0.6f, 0.6f, 0.6f));
param_86 = 1.35f;
let _e859 = rich_f((&param_85), (&param_86));
let _e864 = local_2;
let _e866 = (0.5f + (0.5f * _e864));
let _e873 = local_3;
let _e879 = (((((_e820 * (0.1f + (1.15f * (_e825 * _e825)))) * _e854) + ((((_e859 * _e829) * _e829) * 1.5f) * _e866)) + (((mix(_e820, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e835) * 0.55f) * _e873)) + ((mix(_e820, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e516) * 0.7f));
let _e882 = given.uOwn[4i];
phi_4876_ = _e879;
if (_e882 > 0f) {
let _e884 = rd;
let _e885 = n_1;
m = reflect(_e884, _e885);
let _e888 = m[1u];
let _e891 = m[0u];
let _e894 = m[0u];
let _e899 = (((_e888 * 0.8f) + (_e891 * 0.7f)) + (0.25f * sin(((_e894 * 5f) + _e456))));
let _e903 = (smoothstep(0.05f, 0.5f, _e899) * (1f - smoothstep(0.65f, 0.95f, _e899)));
let _e906 = given.uKind[_e452];
param_87 = _e906;
param_88 = 1.5f;
let _e907 = rich_f((&param_87), (&param_88));
let _e909 = (mix(_e820, _e907, vec3<f32>(0.65f, 0.65f, 0.65f)) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e917 = pow(_e903, 5f);
phi_4876_ = mix(_e879, (((((_e909 * ((0.06f + (2.1f * _e903)) + (0.5f * smoothstep(-0.2f, -0.7f, _e899)))) + (mix(_e909, vec3<f32>(1f, 0.96f, 0.9f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.4f * (_e917 + _e835)))) * _e866) + (_e909 * _e516)) * 1.25f), vec3(_e882));
}
let _e931 = phi_4876_;
phi_4881_ = _e931;
if _e399 {
let _e938 = gLv[_e452];
phi_4881_ = (_e931 * (1f + (((_e392 * 0.9f) + (0.35f * max(-(_e391), 0f))) * (1f - (0.4f * _e938)))));
}
let _e945 = phi_4881_;
let _e947 = gLv[_e452];
let _e956 = (_e945 * (((0.2f + (1.55f * _e947)) * _e849) * exp(((2.5f - _e455) * 0.14f))));
phi_4939_ = _e707;
phi_4896_ = _e956;
if (_e882 < 0f) {
let _e963 = given.uOwn[0i];
let _e968 = (((_e566 * (9f + (2f * _e456))) * mix(1f, 0.5f, max(_e963, 0f))) + (0.7f * _e614));
let _e972 = fwidth(_e968);
phi_4939_ = (_e707 * mix(1f, (smoothstep((0.2f + _e972), (0.2f - _e972), abs((fract(_e968) - 0.5f))) * min(1f, (0.75f / max((_e972 * 2f), 0.75f)))), -(_e882)));
phi_4896_ = (_e956 * (1f - (0.6f * _e882)));
}
let _e988 = phi_4939_;
let _e990 = phi_4896_;
phi_4941_ = _e990;
if _e469 {
if (_e391 == 0f) {
phi_4936_ = 0f;
} else {
let _e994 = max((_e503 - (_e455 * 1.2f)), 0f);
phi_4936_ = (1f - exp((_e994 * -0.1f)));
}
let _e1000 = phi_4936_;
let _e1005 = max((_e503 - (_e455 * 1.2f)), 0f);
phi_4941_ = (mix(_e990, _e446, vec3(_e1000)) * mix(1f, exp((_e1005 * -0.12f)), (1f - abs(_e391))));
}
let _e1014 = phi_4941_;
let _e1019 = (_e988 * (0.62f + (0.38f * pow((1f - abs(dot(_e708, _e709))), 2f))));
phi_4964_ = _e1014;
phi_4963_ = _e1019;
if _e399 {
phi_4964_ = (_e1014 * (1f - (0.22f * _e392)));
phi_4963_ = mix(_e1019, (_e988 * 0.93f), (0.85f * abs(_e391)));
}
let _e1028 = phi_4964_;
let _e1030 = phi_4963_;
let _e1031 = gAny;
if (_e1031 > 0f) {
let _e1034 = abs(_e882);
phi_4970_ = ((_e450 * (1f - (mix(0.6f, 1f, max(abs(_e391), _e1034)) * _e1030))) + ((_e1028 * _e1030) * mix(1f, 1.15f, _e1034)));
} else {
phi_4970_ = ((_e450 * (1f - (0.6f * _e1030))) + (_e1028 * _e1030));
}
let _e1050 = phi_4970_;
local_6 = _e1050;
continue;
} else {
break;
}
continuing {
let _e1063 = local_6;
phi_4792_ = _e1063;
let _e1066 = local_7;
phi_4791_ = _e1066;
}
}
let _e1052 = local_4;
return _e1052;
}
fn lamps_f(P_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var d: vec2<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: f32;
var phi_4976_: vec3<f32>;
var phi_4975_: i32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
let _e299 = given.uTime;
let _e302 = given.uTravel;
let _e304 = ((_e299 * 0.09f) + (_e302 * 0.02f));
phi_4976_ = vec3<f32>(0f, 0f, 0f);
phi_4975_ = 0i;
loop {
let _e306 = phi_4976_;
let _e308 = phi_4975_;
local_9 = _e306;
if (_e308 < 5i) {
let _e310 = f32(_e308);
let _e312 = gLv[_e308];
let _e324 = given.uLoop;
let _e339 = (*P_3);
let _e342 = ((_e339 - vec2<f32>((((_e310 - 2f) * 2.1f) + (0.7f * sin(((_e304 * (0.8f + (0.2f * _e310))) + (_e310 * 2.3f))))), ((0.15f + (0.75f * sin((6.2831855f * (_e324 + (_e310 * 0.2f)))))) + (0.3f * sin(((_e304 * 1.1f) + _e310)))))) / vec2((0.85f + (0.75f * _e312))));
d = _e342;
let _e345 = given.uKind[_e308];
param_89 = _e345;
let _e346 = gRich;
param_90 = _e346;
let _e347 = rich_f((&param_89), (&param_90));
let _e348 = gTurn;
let _e350 = table_0[_e308];
param_91 = _e347;
param_92 = (_e348 * _e350);
let _e352 = hueShift_f((&param_91), (&param_92));
param_93 = _e352;
param_94 = 1.3f;
let _e353 = rich_f((&param_93), (&param_94));
let _e355 = d[1u];
let _e359 = d[0u];
let _e368 = dot(_e342, _e342);
local_10 = (_e306 + ((mix(_e353, _e347, vec3(clamp(((0.5f + (0.55f * _e355)) - (0.3f * _e359)), 0f, 1f))) * (0.1f + (1.7f * _e312))) * exp((_e368 * -1.5f))));
continue;
} else {
break;
}
continuing {
let _e379 = local_10;
phi_4976_ = _e379;
phi_4975_ = (_e308 + 1i);
}
}
let _e376 = local_9;
return _e376;
}
fn kindColour_f(k_11: ptr<function, f32>) -> vec3<f32> {
let _e290 = (*k_11);
(*k_11) = clamp(_e290, 0f, 4f);
let _e292 = (*k_11);
let _e294 = i32(floor(_e292));
let _e297 = given.uKind[_e294];
let _e302 = given.uKind[min((_e294 + 1i), 4i)];
let _e303 = (*k_11);
return mix(_e297, _e302, vec3(fract(_e303)));
}
fn glass_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var param_95: f32;
var param_96: f32;
var jit: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var C_1: vec3<f32>;
var Q: vec3<f32>;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var gf: vec2<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: f32;
var d2_: vec3<f32>;
var W: vec3<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var phi_5002_: f32;
var phi_4990_: vec3<f32>;
var phi_4981_: vec3<f32>;
var phi_4980_: f32;
var phi_4979_: f32;
var phi_4978_: vec3<f32>;
var phi_4977_: i32;
var phi_5004_: f32;
var phi_5005_: f32;
var phi_3047_: bool;
var phi_5006_: f32;
var phi_5013_: f32;
var phi_5011_: f32;
var phi_5009_: f32;
var phi_5010_: f32;
var phi_5014_: f32;
var phi_5016_: f32;
var phi_5094_: f32;
var phi_5017_: f32;
var phi_5036_: f32;
var phi_5037_: f32;
var phi_5038_: f32;
var phi_5085_: vec3<f32>;
var phi_5070_: vec3<f32>;
var phi_5147_: vec3<f32>;
var phi_5116_: vec3<f32>;
var phi_3534_: bool;
var phi_5113_: vec3<f32>;
var phi_5175_: vec3<f32>;
var phi_5156_: vec3<f32>;
var phi_5177_: f32;
var phi_5153_: vec3<f32>;
var phi_5151_: f32;
var local_11: vec3<f32>;
var local_12: f32;
var phi_4994_: f32;
var local_13: f32;
var phi_4985_: vec3<f32>;
var phi_4986_: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: f32;
let _e321 = given.uTime;
let _e323 = sin((_e321 * 0.06f));
ro_1 = vec3<f32>((0.5f * _e323), 0.25f, 0f);
let _e327 = (*p_6)[0u];
let _e331 = (*p_6)[1u];
rd_1 = normalize(vec3<f32>((_e327 - (_e323 * 0.04f)), _e331, 1f));
let _e336 = given.uOwn[6i];
if (_e336 != 0f) {
param_95 = ((0.12f + (0.42f * max(-(_e336), 0f))) - (0.34f * max(_e336, 0f)));
let _e345 = rot_f((&param_95));
let _e346 = rd_1;
let _e348 = (_e346.yz * _e345);
rd_1[1u] = _e348.x;
rd_1[2u] = _e348.y;
} else {
param_96 = 0.12f;
let _e353 = rot_f((&param_96));
let _e354 = rd_1;
let _e356 = (_e354.yz * _e353);
rd_1[1u] = _e356.x;
rd_1[2u] = _e356.y;
}
let _e362 = max(-(_e336), 0f);
let _e368 = ro_1[1u];
ro_1[1u] = (_e368 + ((2.2f * _e362) - (1.05f * max(_e336, 0f))));
let _e372 = ro_1[2u];
ro_1[2u] = (_e372 - (0.9f * _e362));
let _e376 = given.uOwn[3i];
let _e377 = max(_e376, 0f);
let _e379 = rd_1[1u];
let _e381 = ro_1[1u];
let _e385 = gl_FragCoord_1[0u];
let _e388 = given.uRes[1u];
let _e390 = gl_FragCoord_1[1u];
let _e392 = gl_FragCoord_1;
let _e396 = vec4<f32>(_e385, (_e388 - _e390), _e392.z, _e392.w);
param_97 = (_e396.xy + vec2<f32>(11f, 11f));
let _e399 = grain_f((&param_97));
param_98 = (_e396.yx + vec2<f32>(37f, 37f));
let _e402 = grain_f((&param_98));
jit = (vec2<f32>(_e399, _e402) - vec2<f32>(0.5f, 0.5f));
let _e405 = gAny;
if (_e405 > 0f) {
let _e407 = gAny;
let _e410 = jit;
jit = (_e410 * mix(1f, 0.1f, smoothstep(0f, 0.4f, _e407)));
}
let _e412 = rd_1;
let _e414 = jit[0u];
let _e417 = jit[1u];
rd_1 = normalize((_e412 + (vec3<f32>((_e414 * 0.005f), (_e417 * 0.018f), 0f) * step(((_e379 * 3f) + _e381), -1f))));
let _e425 = given.uTravel;
let _e427 = ((_e321 * 0.07f) + (_e425 * 0.02f));
phi_5002_ = 0f;
phi_4990_ = vec3<f32>(1f, 1f, 1f);
phi_4981_ = vec3<f32>(0f, 0f, 0f);
phi_4980_ = 0f;
phi_4979_ = 1f;
phi_4978_ = vec3<f32>(0f, 0f, 0f);
phi_4977_ = 0i;
loop {
let _e429 = phi_5002_;
let _e431 = phi_4990_;
let _e433 = phi_4981_;
let _e435 = phi_4980_;
let _e437 = phi_4979_;
let _e439 = phi_4978_;
let _e441 = phi_4977_;
local_11 = _e439;
local_12 = _e437;
local_26 = _e437;
local_13 = _e435;
local_14 = _e431;
local_15 = _e433;
local_16 = _e429;
local_17 = _e437;
local_18 = _e435;
local_19 = _e433;
if (_e441 < 5i) {
let _e443 = f32(_e441);
let _e450 = (0.42f * sin(((_e427 * (1f + (0.23f * _e443))) + (_e443 * 1.7f))));
let _e456 = (_e443 - (floor((_e443 / 2f)) * 2f));
C_1 = vec3<f32>(((_e443 - 2f) * 1.22f), 0f, (3.1f + (0.55f * _e456)));
let _e462 = given.uOwn[2i];
phi_5004_ = _e450;
if (_e462 < 0f) {
let _e468 = C_1[2u];
C_1[2u] = mix(_e468, 3.2f, -(_e462));
let _e474 = C_1[0u];
C_1[0u] = (_e474 * (1f - (0.06f * _e462)));
phi_5004_ = (_e450 * (1f + (0.94f * _e462)));
}
let _e477 = phi_5004_;
phi_5005_ = _e477;
if (_e462 > 0f) {
let _e488 = C_1[2u];
C_1[2u] = mix(_e488, 3.3f, _e462);
let _e493 = C_1[0u];
C_1[0u] = (_e493 * (1f - (0.2f * _e462)));
phi_5005_ = mix(_e477, (((_e456 * 2f) - 1f) * (0.82f + (0.08f * sin((_e427 + _e443))))), _e462);
}
let _e496 = phi_5005_;
let _e497 = sin(_e496);
let _e498 = cos(_e496);
let _e500 = vec3<f32>(_e497, 0f, -(_e498));
let _e501 = vec3<f32>(_e498, 0f, _e497);
let _e502 = rd_1;
let _e503 = dot(_e502, _e500);
let _e504 = gAny;
let _e505 = (_e504 > 0f);
phi_3047_ = _e505;
if _e505 {
phi_3047_ = (abs(_e503) < 0.001f);
}
let _e509 = phi_3047_;
phi_5006_ = _e503;
if _e509 {
phi_5006_ = -0.001f;
}
let _e511 = phi_5006_;
let _e512 = C_1;
let _e513 = ro_1;
let _e516 = (dot((_e512 - _e513), _e500) / _e511);
let _e517 = rd_1;
Q = (_e513 + (_e517 * _e516));
let _e521 = Q[1u];
let _e522 = step(_e521, -1f);
let _e523 = Q[1u];
Q[1u] = (abs((_e523 + 1f)) - 1f);
let _e527 = Q;
let _e529 = dot((_e527 - _e512), _e501);
let _e530 = abs(_e529);
let _e532 = Q[1u];
let _e535 = step(0f, _e516);
let _e537 = gAny;
phi_5094_ = -1f;
phi_5017_ = ((step(_e530, 0.72f) * step(_e532, 1.05f)) * _e535);
if (_e537 > 0f) {
let _e541 = given.uOwn[0i];
phi_5013_ = 1.05f;
phi_5011_ = 0.72f;
phi_5009_ = _e529;
if (_e541 > 0f) {
let _e543 = mix(2.1f, 0.42f, _e541);
let _e547 = clamp(floor(((_e529 / _e543) + 0.5f)), -1f, 1f);
param_99 = ((_e547 + (_e443 * 3f)) + 1f);
let _e554 = hash11_f((&param_99));
phi_5013_ = (1.05f + (_e541 * ((0.75f * _e554) - 0.45f)));
phi_5011_ = mix(0.72f, 0.15f, _e541);
phi_5009_ = (_e529 - (_e547 * _e543));
}
let _e560 = phi_5013_;
let _e562 = phi_5011_;
let _e564 = phi_5009_;
phi_5010_ = _e562;
if (_e541 < 0f) {
phi_5010_ = mix(0.72f, 1.7f, -(_e541));
}
let _e569 = phi_5010_;
let _e570 = abs(_e564);
let _e572 = Q[1u];
let _e574 = max((_e570 - _e569), (_e572 - _e560));
let _e577 = given.uOwn[1i];
phi_5014_ = _e574;
if (_e577 > 0f) {
let _e579 = (_e560 + 0.5f);
let _e580 = Q[1u];
let _e584 = (1f - clamp(((_e579 - _e580) * 0.43478262f), 0f, 1f));
let _e589 = Q[1u];
phi_5014_ = mix(_e574, (max((_e570 - (_e569 * (1f - (_e584 * _e584)))), (_e589 - _e579)) * 0.8f), _e577);
}
let _e595 = phi_5014_;
phi_5016_ = _e595;
if (_e577 < 0f) {
let _e603 = (mix(0.92f, 0.3f, max(_e541, 0f)) * (1f + (0.5f * max(-(_e541), 0f))));
let _e604 = Q[1u];
phi_5016_ = mix(_e595, (length(vec2<f32>(_e564, ((_e604 + 0.98f) - _e603))) - _e603), -(_e577));
}
let _e613 = phi_5016_;
let _e616 = ((1.2f * max(_e516, 0.1f)) / _e388);
phi_5094_ = _e613;
phi_5017_ = (smoothstep(_e616, -(_e616), _e613) * _e535);
}
let _e621 = phi_5094_;
let _e623 = phi_5017_;
let _e624 = rd_1[1u];
local_23 = max(_e435, _e623);
if (_e441 == 4i) {
let _e635 = given.uHits;
phi_5036_ = _e635;
} else {
let _e637 = given.uCue;
phi_5036_ = _e637;
}
let _e639 = phi_5036_;
let _e640 = Q[1u];
let _e644 = (_e640 - (1.2f - ((1f - _e639) * 2.5f)));
let _e650 = (sqrt(_e639) * exp(((_e644 * -4.166667f) * (_e644 * 4.166667f))));
let _e652 = (3.4f + (1.5f * _e443));
let _e655 = given.uOwn[5i];
phi_5037_ = _e652;
if (_e655 > 0f) {
phi_5037_ = (_e652 * (1f + (1.4f * _e655)));
}
let _e661 = phi_5037_;
phi_5038_ = _e661;
if (_e655 < 0f) {
phi_5038_ = mix(_e661, 0.62f, -(_e655));
}
let _e666 = phi_5038_;
let _e670 = fract(((_e529 * _e666) + (0.45f * _e650)));
let _e671 = (_e670 - 0.5f);
let _e674 = given.uOwn[7i];
phi_5085_ = _e433;
phi_5070_ = _e439;
if (_e674 > 0f) {
let _e676 = (_e529 * 5f);
let _e677 = Q[1u];
let _e684 = Q[1u];
let _e690 = ((_e676 + (0.5f * sin(((_e677 * 2.3f) + (_e443 * 2f))))) + (0.2f * sin(((_e684 * 7f) + floor(_e676)))));
let _e692 = fract(_e690);
let _e693 = (_e692 - 0.5f);
param_100 = (floor(_e690) + (_e443 * 7f));
let _e696 = hash11_f((&param_100));
let _e697 = Q[1u];
let _e705 = fract((((_e697 * 0.45f) + (_e321 * (0.06f + (0.07f * _e696)))) + (_e696 * 9f)));
let _e717 = (exp((((0.5f - _e692) * _e693) * 40f)) * (0.35f + ((1.6f * exp((_e705 * -4f))) * smoothstep(0f, 0.04f, _e705))));
let _e718 = (_e623 * _e674);
let _e732 = given.uKind[_e441];
phi_5085_ = (_e433 + (((_e732 + vec3<f32>(0.4f, 0.4f, 0.4f)) * (((_e718 * 0.12f) * _e717) * _e717)) * step(0f, _e693)));
phi_5070_ = (_e439 + (((((_e501 * _e693) * _e717) * 3f) + vec3<f32>(0f, (0.1f * _e717), 0f)) * _e718));
}
let _e739 = phi_5085_;
let _e741 = phi_5070_;
let _e743 = (0.02f * _e443);
let _e752 = (_e741 + ((_e501 * _e623) * ((((-0.12f - _e743) * 2f) * _e671) * (1f + (1.5f * _e650)))));
let _e753 = abs(_e671);
let _e767 = given.uOwn[4i];
let _e768 = (_e767 > 0f);
local_24 = (_e437 * (1f - (_e623 * (0.06f + ((0.4f * smoothstep(0.3f, 0.5f, _e753)) * (1f - (0.8f * max(-(_e655), 0f))))))));
phi_5147_ = _e739;
phi_5116_ = _e752;
if _e768 {
let _e775 = gLv[_e441];
let _e781 = given.uKind[_e441];
param_101 = _e781;
param_102 = 1.3f;
let _e782 = rich_f((&param_101), (&param_102));
let _e784 = Q[1u];
let _e792 = Q;
param_103 = (_e792.xy * 90f);
let _e795 = noise_f((&param_103));
phi_5147_ = (_e739 + ((((_e782 * ((_e623 * _e767) * (0.03f + (0.3f * _e775)))) * (0.25f + (0.75f * exp(((-1f - _e784) * 0.8f))))) * (0.9f + (0.2f * _e795))) * mix(1f, 0.3f, _e522)));
phi_5116_ = (_e752 * (1f - ((0.45f * _e767) * _e623)));
}
let _e803 = phi_5147_;
let _e805 = phi_5116_;
let _e806 = (_e376 != 0f);
phi_3534_ = _e806;
if !(_e806) {
phi_3534_ = _e768;
}
let _e809 = phi_3534_;
phi_5113_ = _e431;
if _e809 {
let _e812 = given.uKind[_e441];
param_104 = _e812;
param_105 = 1.5f;
let _e813 = rich_f((&param_104), (&param_105));
let _e817 = gLv[_e441];
let _e832 = gLv[_e441];
phi_5113_ = (_e431 * mix(vec3<f32>(1f, 1f, 1f), (((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e813 * 0.85f)) + vec3((0.15f * _e817))) * (1f - (0.4f * exp((min(_e621, 0f) * 9f))))), vec3(((_e623 * max((0.9f * abs(_e376)), (0.5f * _e767))) * mix(1f, (0.12f + (0.88f * _e832)), max(-(_e767), 0f))))));
}
let _e843 = phi_5113_;
phi_5175_ = _e843;
phi_5156_ = _e805;
if (_e674 < 0f) {
let _e845 = (_e529 * 3.6f);
let _e846 = Q[1u];
let _e848 = floor(_e845);
let _e855 = vec2<f32>(_e845, ((_e846 * 3f) + (0.5f * (_e848 - (floor((_e848 / 2f)) * 2f)))));
let _e856 = floor(_e855);
gf = abs(((_e855 - _e856) - vec2<f32>(0.5f, 0.5f)));
param_106 = (_e856 + vec2((_e443 * 13f)));
let _e863 = hash21_f((&param_106));
let _e865 = gf[0u];
let _e867 = gf[1u];
param_107 = (_e863 * 4f);
let _e871 = kindColour_f((&param_107));
param_108 = _e871;
param_109 = 1.5f;
let _e872 = rich_f((&param_108), (&param_109));
let _e883 = -(_e674);
phi_5175_ = (_e843 * mix(vec3<f32>(1f, 1f, 1f), (((vec3<f32>(0.12f, 0.12f, 0.12f) + (_e872 * 1.15f)) * (0.75f + (0.5f * fract((_e863 * 37f))))) * (1f - (0.94f * smoothstep(0.43f, 0.47f, max(_e865, _e867))))), vec3((_e883 * _e623))));
phi_5156_ = (_e805 + (((_e501 * (_e623 * _e883)) * (_e863 - 0.5f)) * 0.25f));
}
let _e895 = phi_5175_;
let _e897 = phi_5156_;
let _e902 = rd_1;
local_21 = _e895;
local_25 = _e897;
phi_5177_ = _e429;
phi_5153_ = _e803;
if (_e767 < 0f) {
let _e910 = ((1.1f * max(_e516, 0.1f)) / _e388);
let _e922 = max((smoothstep((0.01f + _e910), 0.01f, abs(_e621)) * _e535), ((0.5f * _e623) * smoothstep((0.004f + _e910), 0.004f, (abs((_e753 - 0.5f)) / _e666))));
let _e923 = mix(1f, 0.25f, _e522);
let _e932 = gLv[_e441];
let _e938 = given.uKind[_e441];
param_110 = _e938;
param_111 = 1.4f;
let _e939 = rich_f((&param_110), (&param_111));
phi_5177_ = max(_e429, (_e922 * _e923));
phi_5153_ = (_e803 + (_e939 * ((((-(_e767) * _e922) * _e923) * (1f - _e377)) * (0.12f + (0.6f * _e932)))));
}
let _e943 = phi_5177_;
let _e945 = phi_5153_;
let _e947 = Q[1u];
let _e950 = gAny;
local_20 = _e943;
phi_5151_ = (smoothstep(0.69f, 0.72f, _e530) + smoothstep(1.02f, 1.05f, _e947));
if (_e950 > 0f) {
phi_5151_ = smoothstep(-0.03f, 0f, _e621);
}
let _e954 = phi_5151_;
let _e959 = given.uKind[_e441];
param_112 = _e959;
param_113 = 1.6f;
let _e960 = rich_f((&param_112), (&param_113));
let _e962 = gLv[_e441];
local_22 = (_e945 + ((((vec3<f32>(0.75f, 0.85f, 1f) * pow(clamp(dot(reflect(_e902, normalize((_e500 + ((_e501 * _e671) * 1.5f)))), vec3<f32>(-0.4499775f, 0.499975f, -0.739963f)), 0f, 1f), 26f)) * 0.2f) + (_e960 * ((_e954 * (0.1f + (0.7f * _e962))) + ((_e650 * 0.5f) * _e670)))) * (_e623 * mix(1f, (0.1f + (0.5f * pow((1f - abs(_e624)), 6f))), _e522))));
continue;
} else {
break;
}
continuing {
let _e1109 = local_20;
phi_5002_ = _e1109;
let _e1112 = local_21;
phi_4990_ = _e1112;
let _e1115 = local_22;
phi_4981_ = _e1115;
let _e1118 = local_23;
phi_4980_ = _e1118;
let _e1121 = local_24;
phi_4979_ = _e1121;
let _e1124 = local_25;
phi_4978_ = _e1124;
phi_4977_ = (_e441 + 1i);
}
}
let _e974 = rd_1;
let _e976 = local_11;
let _e978 = normalize((_e974 + _e976));
d2_ = _e978;
let _e979 = ro_1;
let _e980 = ro_1[2u];
let _e983 = d2_[2u];
W = (_e979 + (_e978 * ((7.5f - _e980) / _e983)));
let _e988 = W[1u];
let _e989 = step(_e988, -1f);
let _e990 = W[1u];
W[1u] = (abs((_e990 + 1f)) - 1f);
let _e994 = gAny;
if (_e994 > 0f) {
let _e996 = rd_1[1u];
let _e1002 = mix(1f, (0.1f + (0.5f * pow((1f - abs(_e996)), 6f))), _e989);
let _e1005 = given.uOwn[4i];
let _e1006 = (_e1005 < 0f);
let _e1156 = local_26;
phi_4994_ = _e1156;
if _e1006 {
let _e1009 = local_12;
phi_4994_ = mix(_e1009, 1f, -(_e1005));
}
let _e1012 = phi_4994_;
let _e1013 = W;
param_114 = _e1013.xy;
let _e1015 = lamps_f((&param_114));
let _e1020 = local_13;
let _e1022 = ((_e1015 * (1f - (0.75f * _e377))) * mix(0.3f, 1f, _e1020));
let _e1024 = W[0u];
let _e1026 = W[1u];
param_115 = vec2<f32>((_e1024 * 0.13f), (_e1026 * 0.13f));
let _e1029 = wall_f((&param_115));
let _e1030 = W[1u];
let _e1032 = abs((_e1030 + 1f));
phi_4985_ = _e1022;
if (_e376 != 0f) {
let _e1039 = W[1u];
phi_4985_ = (((_e1022 * mix(1f, 0.6f, _e377)) + (_e1029 * mix(1f, (0.7f + (0.45f * smoothstep(-1f, 2f, _e1039))), 0.8f))) * (1f - (0.25f * exp((_e1032 * -1.5f)))));
}
let _e1050 = phi_4985_;
let _e1052 = abs(_e376);
let _e1053 = mix(_e1002, max(_e1002, 0.6f), _e1052);
phi_4986_ = _e1050;
if _e1006 {
phi_4986_ = (_e1050 * (1f + ((0.8f * _e1005) * (1f - _e1052))));
}
let _e1062 = phi_4986_;
let _e1064 = local_14;
let _e1074 = local_15;
let _e1076 = ((((_e1062 * _e1064) * mix(_e1012, sqrt(_e1012), (0.5f * _e1052))) * mix(_e1053, max(_e1053, 0.55f), _e362)) + (_e1074 * (1f - (0.4f * _e377))));
let _e1079 = local_16;
return mix(_e1076, (_e1076 * 0.12f), vec3(((_e1079 * _e377) * max(-(_e1005), 0f))));
}
let _e1086 = W;
param_116 = _e1086.xy;
let _e1088 = lamps_f((&param_116));
let _e1090 = local_17;
let _e1093 = local_18;
let _e1096 = rd_1[1u];
let _e1105 = local_19;
return ((((_e1088 * _e1090) * mix(0.3f, 1f, _e1093)) * mix(1f, (0.1f + (0.5f * pow((1f - abs(_e1096)), 6f))), _e989)) + _e1105);
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec3<f32>;
var param_120: vec2<f32>;
var phi_5178_: i32;
var phi_5179_: f32;
var phi_5180_: vec3<f32>;
let _e295 = given.uDrone;
let _e297 = given.uPad;
let _e299 = given.uTexture;
let _e301 = given.uPhrase;
let _e303 = given.uHits;
gLv = array<f32, 5>(_e295, _e297, _e299, _e301, _e303);
let _e307 = given.uOwn[0i];
let _e311 = given.uOwn[1i];
let _e316 = given.uOwn[2i];
let _e320 = given.uOwn[3i];
let _e326 = given.uOwn[4i];
let _e330 = given.uOwn[5i];
let _e335 = given.uOwn[6i];
let _e339 = given.uOwn[7i];
gAny = max(max(max(abs(_e307), abs(_e311)), max(abs(_e316), abs(_e320))), max(max(abs(_e326), abs(_e330)), max(abs(_e335), abs(_e339))));
let _e344 = gAny;
if (_e344 > 0f) {
phi_5178_ = 0i;
loop {
let _e347 = phi_5178_;
if (_e347 < 5i) {
let _e350 = gLv[_e347];
let _e353 = gLv[_e347];
let _e356 = gAny;
gLv[_e347] = mix(_e350, (select(0.24f, 0.14f, (_e347 == 4i)) + (0.76f * _e353)), (0.85f * smoothstep(0f, 0.5f, _e356)));
continue;
} else {
break;
}
continuing {
phi_5178_ = (_e347 + 1i);
}
}
}
let _e361 = gAny;
let _e362 = smoothstep(0f, 0.5f, _e361);
gRich = (2f - (0.65f * _e362));
gTurn = (1f - (0.72f * _e362));
if (_e330 > 0f) {
phi_5179_ = (1f + (2.4f * _e330));
} else {
phi_5179_ = (1f + (0.5f * _e330));
}
let _e373 = phi_5179_;
gFine = _e373;
let _e375 = given.uVar;
if (_e375 > 0.5f) {
let _e377 = (*p_7);
param_117 = _e377;
let _e378 = glass_f((&param_117));
phi_5180_ = _e378;
} else {
let _e379 = (*p_7);
param_118 = _e379;
let _e380 = cloth_f((&param_118));
phi_5180_ = _e380;
}
let _e382 = phi_5180_;
param_119 = _e382;
let _e383 = screenOf_f((&param_119));
let _e386 = gl_FragCoord_1[0u];
let _e389 = given.uRes[1u];
let _e391 = gl_FragCoord_1[1u];
let _e393 = gl_FragCoord_1;
let _e407 = given.uTime;
param_120 = (floor((vec4<f32>(_e386, (_e389 - _e391), _e393.z, _e393.w).xy / vec2(max(1f, floor(((_e389 * 0.0018518518f) + 0.5f)))))) + vec2((floor((_e407 * 12f)) * 17f)));
let _e413 = grain_f((&param_120));
let _e416 = gAny;
return (_e383 + (((_e383 * (_e413 - 0.5f)) * (0.2f - (0.1f * smoothstep(0f, 0.5f, _e416)))) * (1f - dot(_e383, vec3<f32>(0.3f, 0.59f, 0.11f)))));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_121: f32;
var phi_5181_: f32;
let _e293 = given.uStand[0u];
param_121 = _e293;
let _e294 = rot_f((&param_121));
let _e295 = (*p_8);
(*p_8) = (_e294 * _e295);
let _e299 = given.uBend[0u];
if (_e299 > 1.5f) {
let _e301 = (6.2831855f / _e299);
let _e302 = (*p_8);
let _e303 = length(_e302);
if (_e303 > 0.00001f) {
let _e306 = (*p_8)[1u];
let _e308 = (*p_8)[0u];
phi_5181_ = atan2(_e306, _e308);
} else {
phi_5181_ = 0f;
}
let _e311 = phi_5181_;
let _e318 = abs(((_e311 - (floor((_e311 / _e301)) * _e301)) - (3.1415927f / _e299)));
(*p_8) = (vec2<f32>(cos(_e318), sin(_e318)) * _e303);
}
let _e325 = given.uBend[1u];
let _e327 = (*p_8);
let _e328 = (*p_8);
let _e333 = (*p_8);
(*p_8) = (_e333 * max(0.2f, (1f + ((0.55f * _e325) * dot(_e327, _e328)))));
let _e337 = given.uBend[2u];
let _e340 = (*p_8)[1u];
let _e343 = given.uTime;
let _e347 = (*p_8)[1u];
let _e355 = (*p_8)[0u];
let _e360 = (*p_8)[0u];
let _e369 = (*p_8);
(*p_8) = (_e369 + (vec2<f32>((sin(((_e340 * 9f) + (_e343 * 0.53f))) + (0.6f * sin(((_e347 * 21f) - (_e343 * 0.71f))))), (sin(((_e355 * 8f) - (_e343 * 0.47f))) + (0.6f * sin(((_e360 * 19f) + (_e343 * 0.67f)))))) * (0.02f * _e337)));
let _e371 = (*p_8);
let _e374 = given.uStand[3u];
let _e378 = given.uStand;
return ((_e371 / vec2(_e374)) + _e378.yz);
}
fn main_1() {
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec2<f32>;
var phi_4767_: vec2<f32>;
var phi_4768_: vec3<f32>;
let _e298 = gl_FragCoord_1[0u];
let _e301 = given.uRes[1u];
let _e303 = gl_FragCoord_1[1u];
let _e305 = gl_FragCoord_1;
let _e310 = vec4<f32>(_e298, (_e301 - _e303), _e305.z, _e305.w).xy;
let _e312 = given.uRes;
let _e316 = ((_e310 - (_e312 * 0.5f)) / vec2(_e301));
let _e318 = given.uSize;
let _e321 = (_e316 / vec2((0.5f + _e318)));
let _e323 = given.uWorld;
let _e324 = (_e323 > 0.5f);
phi_4767_ = _e321;
if _e324 {
param_122 = _e321;
let _e325 = worldStand_f((&param_122));
phi_4767_ = _e325;
}
let _e327 = phi_4767_;
param_123 = _e327;
let _e328 = render_f((&param_123));
let _e329 = max(_e328, vec3<f32>(0f, 0f, 0f));
phi_4768_ = _e329;
if _e324 {
param_124 = _e329;
param_125 = _e316;
let _e330 = worldColour_f((&param_124), (&param_125));
phi_4768_ = _e330;
}
let _e332 = phi_4768_;
param_126 = _e332;
let _e334 = given.uHue;
param_127 = _e334;
let _e335 = hueShift_f((&param_126), (&param_127));
param_128 = _e335;
let _e336 = grade_f((&param_128));
let _e338 = given.uTime;
param_129 = (_e310 + vec2((fract(_e338) * 91.7f)));
let _e343 = hash21_f((&param_129));
let _e348 = clamp((_e336 + vec3(((_e343 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e348.x, _e348.y, _e348.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
