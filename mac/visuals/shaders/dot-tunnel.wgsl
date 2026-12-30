struct Lamp {
r: f32,
lift: f32,
hue: vec3<f32>,
loud: f32,
ring: f32,
off: vec2<f32>,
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
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> gNowCol: vec3<f32>;
var<private> gCamZ: f32;
var<private> gS: f32;
var<private> gOther: bool;
var<private> gSun: vec3<f32>;
var<private> gRows: f32;
var<private> gLift: f32;
var<private> gFold: f32;
var<private> gR: f32;
var<private> gRod: f32;
var<private> gAxis: vec3<f32>;
var<private> gAir: vec3<f32>;
var<private> gHalf: f32;
var<private> gSide: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e273 = (*p);
(*p) = fract((_e273 * vec2<f32>(105.354f, 406.228f)));
let _e276 = (*p);
let _e277 = (*p);
let _e280 = (*p);
(*p) = (_e280 + vec2(dot(_e276, (_e277 + vec2<f32>(47.04f, 47.04f)))));
let _e284 = (*p)[0u];
let _e286 = (*p)[1u];
return fract((_e284 * _e286));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e273 = (*c);
let _e281 = (*c)[2u];
let _e285 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e273.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e285)) * _e281);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e275 = (*c_1);
let _e280 = (*c_1);
let _e286 = (*c_1)[2u];
let _e288 = (*c_1)[1u];
let _e291 = mix(vec4<f32>(_e275.z, _e275.y, -1f, 0.6666667f), vec4<f32>(_e280.y, _e280.z, 0f, -0.33333334f), vec4(step(_e286, _e288)));
q = _e291;
let _e294 = (*c_1)[0u];
let _e299 = (*c_1)[0u];
let _e304 = q[0u];
let _e305 = (*c_1)[0u];
r = mix(vec4<f32>(_e291.x, _e291.y, _e291.w, _e294), vec4<f32>(_e299, _e291.y, _e291.z, _e291.x), vec4(step(_e304, _e305)));
let _e310 = r[0u];
let _e312 = r[3u];
let _e314 = r[1u];
let _e316 = (_e310 - min(_e312, _e314));
let _e318 = r[2u];
let _e319 = r[3u];
let _e320 = r[1u];
let _e327 = r[0u];
let _e330 = r[0u];
return vec3<f32>(abs((_e318 + ((_e319 - _e320) / ((6f * _e316) + 0.000001f)))), (_e316 / (_e327 + 0.000001f)), _e330);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4105_: bool;
let _e277 = given.uCalm;
let _e278 = (_e277 <= 0f);
phi_4105_ = _e278;
if _e278 {
let _e280 = given.uPull;
phi_4105_ = (_e280 <= 0f);
}
let _e283 = phi_4105_;
if _e283 {
let _e284 = (*c_2);
return _e284;
}
let _e285 = (*c_2);
param = _e285;
let _e286 = gradeToHsv_f((&param));
h = _e286;
let _e288 = given.uArcMid;
let _e290 = given.uArcWide;
let _e292 = h[0u];
let _e300 = h[1u];
let _e303 = h[2u];
param_1 = vec3<f32>(fract((_e288 + (_e290 * sin((6.2831855f * (_e292 - 0.32f)))))), (_e300 * 0.9f), _e303);
let _e305 = gradeToRgb_f((&param_1));
let _e306 = (*c_2);
let _e308 = given.uPull;
(*c_2) = mix(_e306, _e305, vec3(_e308));
let _e311 = (*c_2);
let _e313 = (*c_2);
(*c_2) = mix(_e313, vec3(dot(_e311, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e277));
let _e317 = min(_e277, 0.5f);
let _e318 = (*c_2);
return ((_e318 * (1f - (0.2f * _e317))) + vec3((0.024f * _e317)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e274 = (*turn);
let _e275 = (_e274 * 6.2831855f);
let _e276 = cos(_e275);
let _e277 = (*c_3);
let _e279 = (*c_3);
let _e284 = (*c_3);
return (((_e277 * _e276) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e279) * sin(_e275))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e284)) * (1f - _e276)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e273 = (*c_4);
return dot(_e273, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4393_: f32;
var phi_4394_: vec3<f32>;
var phi_4395_: f32;
let _e277 = (*c_5);
let _e281 = given.uTouch[0u];
(*c_5) = (min(_e277, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e281)));
let _e285 = (*c_5);
let _e288 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e285, vec3((1f + (select(1.1f, 0.7f, (_e288 < 0f)) * _e288)))), vec3<f32>(0f, 0f, 0f));
let _e296 = (*c_5);
param_2 = _e296;
let _e297 = worldLight_f((&param_2));
let _e300 = given.uTouch[3u];
phi_4393_ = _e297;
if (_e300 > 0f) {
let _e302 = (*c_5);
(*c_5) = max((_e302 + vec3((_e300 * (1f - (2f * min(_e297, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e310 = (*c_5);
param_3 = _e310;
let _e311 = worldLight_f((&param_3));
phi_4393_ = _e311;
}
let _e313 = phi_4393_;
let _e315 = given.uToned;
if (_e315 > 0f) {
let _e317 = clamp(_e313, 0f, 1f);
if (_e317 < 0.5f) {
let _e321 = given.uTones[0i];
let _e324 = given.uTones[1i];
phi_4394_ = mix(_e321, _e324, vec3(smoothstep(0f, 0.5f, _e317)));
} else {
let _e330 = given.uTones[1i];
let _e333 = given.uTones[2i];
phi_4394_ = mix(_e330, _e333, vec3(smoothstep(0.5f, 1f, _e317)));
}
let _e338 = phi_4394_;
let _e339 = (*c_5);
(*c_5) = mix(_e339, _e338, vec3(_e315));
}
let _e342 = (*c_5);
param_4 = _e342;
let _e343 = worldLight_f((&param_4));
let _e345 = (*c_5);
let _e348 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e343), _e345, vec3((1f + (select(1.2f, 1f, (_e348 < 0f)) * _e348)))), vec3<f32>(0f, 0f, 0f));
let _e358 = given.uMist[3u];
if (_e358 > 0f) {
let _e361 = (*p_1)[1u];
let _e363 = clamp((0.5f + _e361), 0f, 1f);
let _e365 = given.uMistFrom;
if (_e365 < 0f) {
phi_4395_ = mix(1f, (1f - _e363), -(_e365));
} else {
phi_4395_ = mix(1f, _e363, _e365);
}
let _e372 = phi_4395_;
let _e373 = (*c_5);
let _e375 = given.uMist;
(*c_5) = mix(_e373, _e375.xyz, vec3(clamp((_e358 * mix(1f, (1.4f * _e372), abs(_e365))), 0f, 1f)));
}
let _e384 = (*c_5);
let _e386 = given.uEdge;
let _e387 = (*p_1);
return (_e384 * (1f - (_e386 * smoothstep(0.3f, 1.05f, length((_e387 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e273 = (*c_6);
(*c_6) = max(_e273, vec3<f32>(0f, 0f, 0f));
let _e276 = (*c_6)[0u];
let _e278 = (*c_6)[1u];
let _e280 = (*c_6)[2u];
let _e282 = max(_e276, max(_e278, _e280));
let _e285 = (1f + _e282);
let _e287 = (*c_6);
(*c_6) = (_e287 * ((1f + (_e282 * 0.1f)) / _e285));
let _e289 = (*c_6);
(*c_6) = mix(_e289, vec3((_e282 / _e285)), vec3(clamp(((_e282 * 0.12f) - 0.1f), 0f, 1f)));
let _e297 = (*c_6);
return pow(_e297, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e273 = (*x);
let _e275 = (clamp(_e273, 0f, 1f) * 15f);
let _e277 = i32(floor(_e275));
let _e280 = given.uBands[_e277];
let _e285 = given.uBands[min((_e277 + 1i), 15i)];
return mix(_e280, _e285, fract(_e275));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e278 = (*p_2);
let _e279 = floor(_e278);
let _e280 = (*p_2);
let _e281 = fract(_e280);
f = ((_e281 * _e281) * (vec2<f32>(3f, 3f) - (_e281 * 2f)));
param_5 = _e279;
let _e286 = hash21_f((&param_5));
param_6 = (_e279 + vec2<f32>(1f, 0f));
let _e288 = hash21_f((&param_6));
let _e290 = f[0u];
param_7 = (_e279 + vec2<f32>(0f, 1f));
let _e293 = hash21_f((&param_7));
param_8 = (_e279 + vec2<f32>(1f, 1f));
let _e295 = hash21_f((&param_8));
let _e296 = f[0u];
let _e299 = f[1u];
return mix(mix(_e286, _e288, _e290), mix(_e293, _e295, _e296), _e299);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_296_: bool;
var phi_303_: bool;
var phi_310_: bool;
let _e274 = (*uv)[0u];
let _e275 = (_e274 < 0f);
phi_296_ = _e275;
if !(_e275) {
let _e277 = (*uv)[0u];
phi_296_ = (_e277 > 1f);
}
let _e280 = phi_296_;
phi_303_ = _e280;
if !(_e280) {
let _e283 = (*uv)[1u];
phi_303_ = (_e283 < 0f);
}
let _e286 = phi_303_;
phi_310_ = _e286;
if !(_e286) {
let _e289 = (*uv)[1u];
phi_310_ = (_e289 > 1f);
}
let _e292 = phi_310_;
if _e292 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e293 = (*uv);
let _e294 = textureSample(uMapT, uMapS, _e293);
return _e294;
}
fn paleWall_f(q_1: ptr<function, vec3<f32>>, v: ptr<function, f32>, n: ptr<function, vec3<f32>>, near: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e280 = (*q_1)[2u];
let _e283 = (*v);
param_9 = vec2<f32>(fract((_e280 * 0.0078125f)), _e283);
let _e285 = piece_f((&param_9));
m = _e285;
let _e288 = m[3u];
let _e292 = m[3u];
let _e299 = given.uKind[0i];
let _e302 = given.uKind[1i];
let _e304 = (*n)[1u];
let _e313 = (*q_1)[2u];
let _e314 = gCamZ;
let _e316 = gS;
let _e318 = (((_e313 - _e314) / _e316) - 3f);
let _e320 = given.uHits;
let _e323 = (_e318 - ((1f - _e320) * 50f));
let _e326 = given.uCue;
let _e329 = (_e318 - ((1f - _e326) * 75f));
let _e333 = given.uKind[4i];
let _e349 = (*n);
let _e350 = gSun;
let _e358 = (*near);
let _e362 = (*v);
let _e363 = gRows;
let _e366 = (*q_1)[2u];
param_10 = vec2<f32>(((_e362 * _e363) * 3f), ((_e366 - (floor((_e366 / 128f)) * 128f)) * 3f));
let _e373 = noise_f((&param_10));
return (((mix((mix(vec3<f32>(0.7f, 0.69f, 0.66f), (_e285.xyz / vec3(max(_e288, 0.001f))), vec3((0.45f * clamp(_e292, 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + (mix(_e299, _e302, vec3((0.5f + (0.5f * _e304)))) * 0.6f)), vec3<f32>(0.3f, 0.3f, 0.3f))), (_e333 * 0.75f), vec3((0.7f * clamp(((_e320 * exp(((_e323 * -0.3f) * (_e323 * 0.3f)))) + ((0.7f * _e326) * exp(((_e329 * -0.2f) * (_e329 * 0.2f))))), 0f, 1f)))) * (0.3f + (0.75f * clamp((0.5f + (0.5f * dot(_e349, _e350))), 0f, 1f)))) * (1f - (0.8f * _e358))) * (0.94f + (0.12f * _e373)));
}
fn openAt_f(v_1: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
var phi_4279_: f32;
var phi_4280_: f32;
var phi_4281_: f32;
var phi_4282_: f32;
var phi_4283_: f32;
let _e276 = given.uOwn[3i];
if (_e276 <= 0f) {
return 0f;
}
let _e279 = given.uVar;
let _e280 = (_e279 < 0.5f);
if _e280 {
let _e281 = (*v_1);
let _e282 = (*z);
phi_4282_ = -(cos((6.2831855f * (_e281 + (_e282 * 0.0078125f)))));
} else {
let _e288 = (*v_1);
let _e291 = floor((min(_e288, 0.9999f) * 4f));
let _e292 = (*v_1);
let _e295 = (fract((_e292 * 4f)) * 2f);
if (_e291 < 0.5f) {
phi_4281_ = -1f;
} else {
if (_e291 < 1.5f) {
phi_4280_ = (_e295 - 1f);
} else {
if (_e291 < 2.5f) {
phi_4279_ = 1f;
} else {
phi_4279_ = (1f - _e295);
}
let _e302 = phi_4279_;
phi_4280_ = _e302;
}
let _e304 = phi_4280_;
phi_4281_ = _e304;
}
let _e306 = phi_4281_;
phi_4282_ = _e306;
}
let _e308 = phi_4282_;
if _e280 {
phi_4283_ = smoothstep(-0.25f, 0.15f, _e308);
} else {
phi_4283_ = smoothstep(0.1f, 0.35f, _e308);
}
let _e312 = phi_4283_;
return (_e276 * _e312);
}
fn wallLight_f(v_2: ptr<function, f32>, z_1: ptr<function, f32>, t: ptr<function, f32>) -> vec3<f32> {
var param_11: vec2<f32>;
var phi_4278_: vec3<f32>;
let _e276 = (*t);
let _e278 = (0.05f + (_e276 * 0.004f));
let _e279 = (*z_1);
let _e283 = (fract(((_e279 * 0.125f) + 0.5f)) - 0.5f);
let _e285 = (*z_1);
let _e288 = (*v_2);
param_11 = vec2<f32>(fract((_e285 * 0.0078125f)), _e288);
let _e290 = piece_f((&param_11));
let _e293 = gNowCol;
let _e306 = (*z_1);
let _e309 = given.uLoop;
let _e313 = (fract((((_e306 * 0.0078125f) - _e309) + 0.5f)) - 0.5f);
let _e314 = (_e313 * 128f);
let _e315 = (*t);
let _e317 = (0.1f + (_e315 * 0.004f));
let _e318 = gNowCol;
let _e325 = abs(_e314);
let _e333 = given.uLevel;
let _e337 = (*z_1);
let _e338 = gCamZ;
let _e340 = gS;
let _e342 = (((_e337 - _e338) / _e340) - 3f);
let _e344 = given.uHits;
let _e347 = (_e342 - ((1f - _e344) * 50f));
let _e350 = given.uCue;
let _e353 = (_e342 - ((1f - _e350) * 75f));
let _e357 = given.uKind[4i];
let _e371 = (((((((_e290.xyz * 0.5f) + (_e293 * 0.02f)) + vec3<f32>(0.004f, 0.006f, 0.01f)) * exp((((_e283 * -8f) * (_e283 * 8f)) / (_e278 * _e278)))) * min(1f, (0.07f / _e278))) + ((_e318 * ((exp((((_e313 * -128f) * _e314) / (_e317 * _e317))) * 1.1f) + (exp((_e325 * -1.3f)) * 0.12f))) * (0.3f + _e333))) + ((mix(_e357, vec3<f32>(1f, 0.9f, 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f)) * ((_e344 * exp(((_e347 * -1.7f) * (_e347 * 1.7f)))) + ((0.7f * _e350) * exp(((_e353 * -1.1f) * (_e353 * 1.1f)))))) * 1.3f));
let _e372 = gOther;
phi_4278_ = _e371;
if _e372 {
let _e375 = given.uOwn[4i];
phi_4278_ = (_e371 * (1f - (0.6f * max(_e375, 0f))));
}
let _e381 = phi_4278_;
return _e381;
}
fn bump_f(x_1: ptr<function, f32>) -> f32 {
let _e273 = (*x_1);
let _e274 = (*x_1);
(*x_1) = clamp((1f - (_e273 * _e274)), 0f, 1f);
let _e278 = (*x_1);
let _e279 = (*x_1);
return (_e278 * _e279);
}
fn pool_f(d: ptr<function, Lamp>, q_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_12: f32;
var phi_4301_: f32;
let _e277 = (*c_7);
let _e278 = (*q_2);
let _e279 = (_e277 - _e278);
let _e280 = dot(_e279, _e279);
let _e281 = (*n_1);
let _e282 = dot(_e279, _e281);
let _e284 = (*d).hue;
let _e286 = (*d).loud;
let _e289 = (*d).r;
let _e291 = (*d).r;
param_12 = (sqrt(max((_e280 - (_e282 * _e282)), 0f)) * 1.7f);
let _e305 = bump_f((&param_12));
let _e307 = gOther;
if _e307 {
let _e310 = given.uOwn[5i];
let _e317 = given.uOwn[6i];
phi_4301_ = ((1f - (0.85f * max(-(_e310), 0f))) * (1f - (0.75f * abs(_e317))));
} else {
phi_4301_ = 1f;
}
let _e323 = phi_4301_;
return ((((((((_e284 * _e286) * _e289) * _e291) * 2.2f) * _e282) / vec3(((_e280 * sqrt(_e280)) + 0.02f))) * _e305) * _e323);
}
fn shadeLamp_f(d_1: ptr<function, Lamp>, ndv: ptr<function, f32>) -> vec3<f32> {
let _e275 = (*d_1).hue;
let _e277 = (*d_1).loud;
let _e279 = (*ndv);
let _e281 = (*ndv);
let _e283 = (*ndv);
let _e288 = (*ndv);
let _e289 = (*ndv);
let _e290 = (_e288 * _e289);
let _e291 = (_e290 * _e290);
let _e292 = (*d_1).hue;
let _e297 = (*d_1).loud;
let _e299 = (*d_1).loud;
let _e302 = (*ndv);
let _e303 = (1f - _e302);
let _e304 = (*d_1).hue;
let _e307 = (*d_1).loud;
let _e312 = (*ndv);
let _e313 = (*ndv);
let _e318 = (*d_1).hue;
let _e321 = (*d_1).ring;
let _e323 = (*ndv);
let _e325 = (*ndv);
return ((((((_e275 * _e277) * (0.06f + (((1.2f * _e279) * _e281) * sqrt(_e283)))) + (((((mix(_e292, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e291) * _e291) * _e291) * _e297) * _e299)) + (((_e304 * _e303) * _e303) * (0.03f + (0.5f * _e307)))) + (vec3<f32>(0.05f, 0.07f, 0.11f) * (0.3f + (_e312 * _e313)))) + (((mix(_e318, vec3<f32>(1f, 0.92f, 0.82f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e321) * (0.2f + ((0.8f * _e323) * _e325))) * 1.3f));
}
fn lay_f(d_2: ptr<function, Lamp>, c_8: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, fogK: ptr<function, f32>, col: ptr<function, vec3<f32>>, alpha: ptr<function, f32>) {
var param_13: Lamp;
var param_14: f32;
var phi_1365_: bool;
var phi_4295_: f32;
var phi_4298_: vec3<f32>;
var phi_4297_: f32;
var phi_4299_: f32;
var phi_4300_: f32;
let _e281 = gOther;
phi_1365_ = _e281;
if _e281 {
let _e283 = (*d_2).r;
phi_1365_ = (_e283 < 0.004f);
}
let _e286 = phi_1365_;
if _e286 {
return;
}
let _e287 = gRod;
phi_4295_ = 1f;
if (_e287 > 0f) {
let _e289 = (*ro);
let _e290 = (*c_8);
let _e291 = (_e289 - _e290);
let _e292 = (*rd);
let _e293 = gAxis;
let _e294 = dot(_e292, _e293);
let _e297 = gAxis;
let _e299 = (*rd);
let _e304 = ((dot(_e297, _e291) - (_e294 * dot(_e299, _e291))) / max((1f - (_e294 * _e294)), 0.02f));
let _e307 = given.uOwn[6i];
let _e311 = gRod;
let _e316 = gAxis;
let _e317 = gRod;
let _e319 = gRod;
let _e322 = (*c_8);
(*c_8) = (_e322 + (_e316 * clamp(_e304, -(_e317), _e319)));
phi_4295_ = (1f - (smoothstep(0.75f, 1f, abs(_e307)) * smoothstep(0f, 0.03f, (abs(_e304) - _e311))));
}
let _e325 = phi_4295_;
let _e326 = (*c_8);
let _e327 = (*ro);
let _e328 = (_e326 - _e327);
let _e329 = (*rd);
let _e330 = dot(_e328, _e329);
let _e333 = (dot(_e328, _e328) - (_e330 * _e330));
let _e335 = sqrt(max(_e333, 0f));
let _e337 = (*fogK);
let _e340 = step(0f, _e330);
let _e341 = (exp((-(_e330) * _e337)) * _e340);
let _e345 = given.uRes[1u];
let _e351 = (*d_2).r;
let _e353 = clamp(((0.008f + ((_e330 * 1.2f) / _e345)) + (0.0008f * _e330)), 0.004f, (0.49f - _e351));
let _e354 = (*d_2).r;
let _e356 = (*d_2).r;
let _e358 = smoothstep((_e354 + _e353), (_e356 - _e353), _e335);
let _e359 = (*d_2).r;
let _e360 = (*d_2).r;
let _e365 = sqrt(clamp((1f - (_e333 / (_e359 * _e360))), 0f, 1f));
let _e366 = (*ro);
let _e367 = (*rd);
let _e368 = (*d_2).r;
let _e373 = (*c_8);
let _e375 = normalize(((_e366 + (_e367 * (_e330 - (_e368 * _e365)))) - _e373));
let _e376 = (*rd);
let _e381 = pow(clamp(dot(_e375, normalize((vec3<f32>(-0.35f, 0.5f, -0.8f) - _e376))), 0f, 1f), 70f);
let _e382 = (*d_2);
param_13 = _e382;
param_14 = _e365;
let _e383 = shadeLamp_f((&param_13), (&param_14));
let _e386 = (*d_2).loud;
let _e391 = ((_e383 + ((vec3<f32>(0.6f, 0.75f, 1f) * _e381) * (0.25f + (0.6f * _e386)))) * _e341);
let _e392 = gOther;
phi_4298_ = _e391;
phi_4297_ = _e358;
if _e392 {
let _e395 = given.uOwn[4i];
let _e396 = max(_e395, 0f);
let _e399 = given.uOwn[5i];
let _e402 = max(-(_e399), 0f);
let _e403 = (1f - _e365);
let _e405 = (*d_2).hue;
let _e406 = (*d_2).hue;
let _e409 = (_e405 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e406 * 0.55f)));
let _e410 = (*d_2).hue;
let _e412 = gSun;
let _e419 = (*d_2).loud;
let _e432 = gSun;
let _e436 = clamp(((dot(_e375, _e432) * 0.8f) + 0.2f), 0f, 1f);
let _e444 = (*d_2).loud;
let _e448 = (*d_2).loud;
let _e452 = (*d_2).hue;
let _e454 = (*d_2).ring;
let _e458 = (*d_2).hue;
let _e462 = (*d_2).loud;
let _e466 = (*d_2).loud;
let _e468 = (*d_2).loud;
let _e475 = gSun;
let _e483 = (*d_2).hue;
let _e484 = (*d_2).ring;
let _e492 = (*d_2).ring;
let _e503 = gAir;
let _e511 = (*d_2).loud;
let _e513 = (*d_2).loud;
phi_4298_ = ((mix(mix(mix((_e391 / vec3(max(_e341, 0.0001f))), mix(((((_e409 * _e410) * ((0.2f + (0.75f * clamp((0.5f + (0.5f * dot(_e375, _e412))), 0f, 1f))) + (((0.5f * _e419) * _e365) * _e365))) + ((vec3<f32>(1f, 1f, 1f) * _e381) * 0.4f)) + (((_e409 * 0.1f) * _e403) * _e403)), (_e409 * 1.7f), vec3(clamp(_e492, 0f, 1f))), vec3(_e396)), (((((vec3<f32>(0.05f, 0.05f, 0.05f) + _e409) * ((0.015f + (0.2f * _e396)) + ((1.7f * _e436) * _e436))) * (0.55f + (0.75f * _e444))) + ((_e409 * _e448) * 0.06f)) + ((_e452 * _e454) * 0.6f)), vec3(max(_e399, 0f))), (((_e458 * ((0.05f + ((((1.9f * _e403) * _e403) * _e403) * (0.35f + _e462))) + ((((0.25f * _e466) * _e468) * _e365) * _e365))) + (vec3<f32>(0.9f, 0.95f, 1f) * ((_e381 * 1.1f) + (0.4f * pow(clamp(dot(_e375, _e475), 0f, 1f), 24f))))) + ((_e483 * _e484) * 0.7f)), vec3(_e402)) * _e341) + ((_e503 * (1f - _e341)) * _e340));
phi_4297_ = (_e358 * (mix(1f, clamp((((0.1f + ((0.9f * _e403) * _e403)) + ((0.2f * _e511) * _e513)) + _e381), 0f, 1f), _e402) * _e325));
}
let _e522 = phi_4298_;
let _e524 = phi_4297_;
let _e525 = (*alpha);
let _e529 = (*col);
(*col) = (_e529 + (_e522 * ((1f - _e525) * _e524)));
let _e531 = (*alpha);
let _e534 = (*alpha);
(*alpha) = (_e534 + ((1f - _e531) * _e524));
let _e536 = gOther;
if _e536 {
let _e538 = (*d_2).off;
let _e541 = (*d_2).r;
phi_4299_ = max((0.5f - length(_e538)), (_e541 + 0.02f));
} else {
phi_4299_ = 0.5f;
}
let _e545 = phi_4299_;
let _e547 = (*d_2).r;
let _e550 = clamp(((_e545 - _e335) / (_e545 - _e547)), 0f, 1f);
let _e551 = (_e550 * _e550);
let _e552 = (*alpha);
let _e555 = (*d_2).hue;
let _e557 = (*d_2).loud;
let _e558 = (*d_2).loud;
let _e562 = (*d_2).ring;
let _e569 = gOther;
if _e569 {
let _e572 = given.uOwn[4i];
let _e575 = given.uOwn[5i];
let _e582 = given.uOwn[6i];
phi_4300_ = ((1f - (0.8f * max(max(_e572, _e575), 0f))) * (1f - (0.85f * abs(_e582))));
} else {
phi_4300_ = 1f;
}
let _e588 = phi_4300_;
let _e590 = (*col);
(*col) = (_e590 + ((((((_e555 * (1f - _e552)) * (((_e557 * _e558) * 0.3f) + (0.5f * _e562))) * _e551) * _e551) * _e341) * _e588));
return;
}
fn lampAt_f(v_3: ptr<function, f32>, iz: ptr<function, f32>) -> Lamp {
var uv_1: vec2<f32>;
var m_1: vec4<f32>;
var param_15: vec2<f32>;
var d_3: Lamp;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var cell: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var phi_4284_: vec2<f32>;
var phi_4285_: f32;
var phi_4291_: f32;
var phi_4290_: f32;
var phi_4287_: f32;
let _e287 = (*iz);
let _e291 = (*v_3);
let _e292 = vec2<f32>(fract(((_e287 + 0.5f) * 0.0078125f)), _e291);
uv_1 = _e292;
param_15 = _e292;
let _e293 = piece_f((&param_15));
m_1 = _e293;
let _e295 = m_1[3u];
let _e297 = given.uEnergy;
d_3.loud = clamp((_e295 * (0.6f + (0.6f * _e297))), 0f, 1f);
let _e304 = m_1[3u];
d_3.hue = (_e293.xyz / vec3(max(_e304, 0.001f)));
let _e309 = d_3.hue;
let _e312 = d_3.hue;
d_3.hue = max(mix(vec3(dot(_e309, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e312, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e316 = uv_1[0u];
let _e318 = given.uLoop;
let _e322 = (fract(((_e316 - _e318) + 0.5f)) - 0.5f);
param_16 = (_e322 * 14.08f);
let _e325 = bump_f((&param_16));
d_3.ring = 0f;
let _e328 = given.uHits;
if (_e328 > 0.01f) {
let _e330 = (*iz);
let _e332 = gCamZ;
let _e334 = gS;
let _e336 = ((((_e330 + 0.5f) - _e332) / _e334) - 3f);
param_17 = ((_e336 - ((1f - _e328) * 50f)) * 0.4f);
let _e341 = bump_f((&param_17));
let _e344 = given.uCue;
param_18 = ((_e336 - ((1f - _e344) * 75f)) * 0.25f);
let _e350 = bump_f((&param_18));
d_3.ring = ((_e328 * _e341) + ((0.7f * _e344) * _e350));
}
let _e353 = d_3.loud;
let _e357 = d_3.ring;
d_3.r = min(0.4f, ((0.065f + (0.3f * sqrt(_e353))) + (0.26f * _e357)));
let _e362 = gLift;
let _e363 = d_3.loud;
let _e365 = d_3.loud;
let _e371 = d_3.ring;
d_3.lift = ((((_e362 * _e363) * sqrt(_e365)) * (0.22f + (0.78f * _e325))) + (0.5f * _e371));
let _e375 = d_3.loud;
d_3.loud = (_e375 * (0.9f + (0.5f * _e325)));
d_3.off = vec2<f32>(0f, 0f);
let _e380 = gOther;
if _e380 {
let _e381 = gLift;
let _e383 = given.uVar;
let _e386 = d_3.lift;
d_3.lift = (_e386 * (_e381 / mix(1.7f, 1.25f, _e383)));
let _e388 = (*v_3);
let _e389 = gRows;
let _e393 = (*iz);
let _e398 = vec2<f32>(floor(((_e388 * _e389) * 2f)), (_e393 - (floor((_e393 / 128f)) * 128f)));
cell = _e398;
param_19 = (_e398 + vec2<f32>(0.7f, 0.7f));
let _e400 = hash21_f((&param_19));
param_20 = (_e398 + vec2<f32>(33.1f, 33.1f));
let _e402 = hash21_f((&param_20));
let _e403 = (*iz);
let _e405 = (*v_3);
param_21 = _e405;
param_22 = (_e403 + 0.5f);
let _e406 = openAt_f((&param_21), (&param_22));
let _e409 = given.uOwn[6i];
phi_4285_ = _e402;
if (_e409 != 0f) {
if (_e409 > 0f) {
let _e413 = cell[0u];
phi_4284_ = vec2<f32>(_e413, 5.5f);
} else {
let _e416 = cell[1u];
phi_4284_ = vec2<f32>(5.5f, _e416);
}
let _e419 = phi_4284_;
param_23 = _e419;
let _e420 = hash21_f((&param_23));
phi_4285_ = mix(_e402, _e420, abs(_e409));
}
let _e424 = phi_4285_;
let _e427 = given.uOwn[4i];
let _e431 = given.uOwn[5i];
let _e434 = abs(_e409);
let _e437 = given.uOwn[7i];
let _e440 = max(max(abs(_e427), abs(_e431)), max(_e434, abs(_e437)));
let _e441 = m_1[3u];
let _e443 = d_3.hue;
let _e446 = given.uKind[0i];
let _e449 = given.uKind[1i];
let _e450 = (*v_3);
let _e451 = uv_1[0u];
d_3.hue = mix(_e443, mix(_e446, _e449, vec3((0.5f - ((0.5f * cos((6.2831855f * (_e450 + _e451)))) * (0.6f + (0.4f * _e400)))))), vec3(smoothstep(0.12f, 0f, _e441)));
let _e464 = d_3.r;
d_3.r = max(_e464, (_e440 * (0.13f + (0.11f * _e424))));
let _e469 = d_3.loud;
d_3.loud = max(_e469, (0.22f * _e440));
let _e474 = given.uOwn[1i];
phi_4291_ = 1f;
if (_e474 < 0f) {
let _e476 = (*v_3);
let _e478 = (*iz);
let _e487 = -(_e474);
let _e488 = mix(1f, smoothstep(0.62f, 0.9f, (0.5f + (0.5f * cos((6.2831855f * ((5f * _e476) + (_e478 * 0.0234375f))))))), _e487);
let _e489 = (_e487 * _e488);
let _e491 = gLift;
let _e493 = d_3.lift;
d_3.lift = (_e493 + ((_e489 * 0.35f) * _e491));
let _e495 = d_3.r;
let _e496 = d_3.r;
d_3.r = mix(_e495, (0.16f + (0.75f * _e496)), _e489);
phi_4291_ = _e488;
}
let _e501 = phi_4291_;
phi_4290_ = _e501;
if (_e474 > 0f) {
d_3.off = (vec2<f32>((fract((_e400 * 57.31f)) - 0.5f), (fract((_e424 * 91.7f)) - 0.5f)) * (_e474 * 0.4f));
let _e514 = d_3.r;
let _e522 = d_3.off;
d_3.r = min((_e514 * mix(1f, ((0.5f + ((0.9f * _e424) * _e424)) + (0.3f * _e400)), _e474)), (0.47f - length(_e522)));
let _e527 = gLift;
let _e532 = d_3.lift;
d_3.lift = (_e532 + (((_e474 * 0.45f) * _e527) * fract((_e400 * 17.3f))));
phi_4290_ = mix(1f, smoothstep(0.3f, 0.42f, _e400), _e474);
}
let _e535 = phi_4290_;
let _e536 = gFold;
if (_e536 > 0f) {
if (_e437 > 0f) {
let _e539 = (*v_3);
let _e541 = (*iz);
phi_4287_ = (0.5f + (0.5f * cos((6.2831855f * ((6f * _e539) + (_e541 * 0.015625f))))));
} else {
let _e549 = (*iz);
phi_4287_ = (0.5f + (0.5f * cos((_e549 * 0.24543692f))));
}
let _e556 = phi_4287_;
let _e557 = gFold;
let _e563 = d_3.lift;
d_3.lift = (_e563 + (((_e557 * _e556) * _e556) * (3f - (2f * _e556))));
}
let _e565 = d_3.lift;
let _e566 = gLift;
let _e568 = gFold;
d_3.lift = min(_e565, ((_e566 * 1.35f) + _e568));
if (_e383 < 0.5f) {
let _e572 = d_3.lift;
let _e574 = gR;
let _e577 = d_3.r;
d_3.r = (_e577 * (1f - ((0.6f * _e572) / _e574)));
}
let _e579 = d_3.r;
let _e585 = (1f - _e406);
d_3.r = (max(((_e579 * mix(1f, 0.8f, _e434)) * mix(0.18f, 1f, _e535)), 0.012f) * _e585);
let _e587 = (_e535 * _e585);
let _e588 = d_3.loud;
d_3.loud = (_e588 * _e587);
let _e590 = d_3.ring;
d_3.ring = (_e590 * _e587);
}
let _e592 = d_3;
return _e592;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e273 = (*a);
let _e274 = cos(_e273);
let _e275 = (*a);
let _e276 = sin(_e275);
return mat2x2<f32>(vec2<f32>(_e274, -(_e276)), vec2<f32>(_e276, _e274));
}
fn squareDuct_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, fogK_1: ptr<function, f32>, now: ptr<function, vec3<f32>>) -> vec3<f32> {
var tw: vec2<f32>;
var param_24: f32;
var inv: vec3<f32>;
var id: vec2<f32>;
var stp: vec2<f32>;
var tMax: vec2<f32>;
var tDel: vec2<f32>;
var d_4: Lamp;
var param_25: f32;
var param_26: f32;
var param_27: Lamp;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: f32;
var q_3: vec3<f32>;
var c_9: vec2<f32>;
var d_5: Lamp;
var param_34: f32;
var param_35: f32;
var param_36: Lamp;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var phi_4335_: f32;
var phi_4339_: f32;
var phi_4338_: vec3<f32>;
var phi_4336_: i32;
var phi_4349_: vec3<f32>;
var phi_4343_: f32;
var phi_4348_: vec3<f32>;
var phi_4342_: f32;
var phi_4346_: f32;
var phi_4366_: f32;
var phi_4356_: vec3<f32>;
var phi_4368_: vec3<f32>;
var phi_4358_: f32;
var phi_4372_: vec3<f32>;
var phi_4379_: vec3<f32>;
var phi_4373_: f32;
var phi_4380_: vec3<f32>;
var local: f32;
var local_1: vec3<f32>;
let _e315 = (*rd_1);
let _e319 = (*rd_1);
(*rd_1) = (_e319 + (step(abs(_e315), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e321 = gHalf;
let _e322 = (*rd_1);
let _e326 = (*ro_1);
let _e329 = (*rd_1);
tw = (((sign(_e322.xy) * _e321) - _e326.xy) / _e329.xy);
let _e333 = tw[0u];
let _e335 = tw[1u];
if (_e333 < _e335) {
let _e338 = (*rd_1)[0u];
phi_4335_ = select(3f, 1f, (_e338 > 0f));
} else {
let _e342 = (*rd_1)[1u];
phi_4335_ = select(0f, 2f, (_e342 > 0f));
}
let _e346 = phi_4335_;
param_24 = (_e346 * 1.5707964f);
let _e349 = rot_f((&param_24));
let _e350 = gSun;
let _e352 = (_e349 * _e350.xy);
gSun[0u] = _e352.x;
gSun[1u] = _e352.y;
let _e357 = (*ro_1);
let _e359 = (_e349 * _e357.xy);
(*ro_1)[0u] = _e359.x;
(*ro_1)[1u] = _e359.y;
let _e364 = (*rd_1);
let _e366 = (_e349 * _e364.xy);
(*rd_1)[0u] = _e366.x;
(*rd_1)[1u] = _e366.y;
let _e371 = gHalf;
let _e372 = (*ro_1)[1u];
(*ro_1)[1u] = (_e372 + _e371);
let _e374 = gFold;
let _e375 = gOther;
let _e377 = gLift;
let _e381 = given.uHits;
let _e383 = given.uCue;
let _e387 = ((_e374 + (select(1f, 1.35f, _e375) * _e377)) + (0.5f * max(_e381, (0.7f * _e383))));
let _e390 = (*rd_1);
let _e391 = (vec3<f32>(1f, 1f, 1f) / _e390);
inv = _e391;
let _e392 = (*ro_1)[1u];
let _e395 = inv[1u];
let _e397 = max((((_e387 + 0.85f) - _e392) * _e395), 0f);
let _e398 = (*ro_1)[1u];
let _e400 = inv[1u];
let _e401 = (-(_e398) * _e400);
let _e402 = gS;
if (_e397 > (110f * _e402)) {
let _e405 = gAir;
return _e405;
}
let _e406 = (*ro_1);
let _e407 = (*rd_1);
let _e412 = floor((_e406 + (_e407 * (_e397 + 0.001f))).xz);
id = _e412;
let _e413 = (*rd_1);
let _e415 = sign(_e413.xz);
stp = _e415;
let _e418 = (*ro_1);
let _e421 = _e391.xz;
tMax = (((_e412 + max(_e415, vec2<f32>(0f, 0f))) - _e418.xz) * _e421);
tDel = abs(_e421);
let _e424 = gSide;
let _e425 = (_e424 * 0.5f);
phi_4339_ = 0f;
phi_4338_ = vec3<f32>(0f, 0f, 0f);
phi_4336_ = 0i;
loop {
let _e427 = phi_4339_;
let _e429 = phi_4338_;
let _e431 = phi_4336_;
phi_4348_ = _e429;
phi_4342_ = _e427;
if (_e431 < 60i) {
let _e434 = gOther;
if ((_e431 >= 44i) && !(_e434)) {
phi_4348_ = _e429;
phi_4342_ = _e427;
break;
}
let _e438 = id[0u];
phi_4349_ = _e429;
phi_4343_ = _e427;
if (abs((_e438 + 0.5f)) < _e425) {
let _e442 = gSide;
let _e444 = id[0u];
let _e448 = gSide;
param_25 = (((((_e346 * _e442) + _e444) + _e425) + 0.5f) / (4f * _e448));
let _e452 = id[1u];
param_26 = _e452;
let _e453 = lampAt_f((&param_25), (&param_26));
d_4 = _e453;
let _e454 = id[0u];
let _e458 = d_4.off[0u];
let _e461 = d_4.r;
let _e464 = d_4.lift;
let _e466 = id[1u];
let _e470 = d_4.off[1u];
param_27 = _e453;
param_28 = vec3<f32>(((_e454 + 0.5f) + _e458), ((0.03f + _e461) + _e464), ((_e466 + 0.5f) + _e470));
let _e473 = (*ro_1);
param_29 = _e473;
let _e474 = (*rd_1);
param_30 = _e474;
let _e475 = (*fogK_1);
param_31 = _e475;
param_32 = _e429;
param_33 = _e427;
lay_f((&param_27), (&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
let _e476 = param_32;
let _e477 = param_33;
if (_e477 > 0.985f) {
phi_4348_ = _e476;
phi_4342_ = _e477;
break;
}
phi_4349_ = _e476;
phi_4343_ = _e477;
}
let _e480 = phi_4349_;
let _e482 = phi_4343_;
let _e484 = tMax[0u];
let _e486 = tMax[1u];
local = _e482;
local_1 = _e480;
if (min(_e484, _e486) > _e401) {
phi_4348_ = _e480;
phi_4342_ = _e482;
break;
}
let _e489 = tMax[0u];
let _e490 = tMax[1u];
if (_e489 < _e490) {
let _e493 = tDel[0u];
let _e494 = tMax[0u];
tMax[0u] = (_e494 + _e493);
let _e497 = stp[0u];
let _e498 = id[0u];
id[0u] = (_e498 + _e497);
} else {
let _e501 = tDel[1u];
let _e502 = tMax[1u];
tMax[1u] = (_e502 + _e501);
let _e505 = stp[1u];
let _e507 = id[1u];
id[1u] = (_e507 + _e505);
}
continue;
} else {
break;
}
continuing {
let _e769 = local;
phi_4339_ = _e769;
let _e772 = local_1;
phi_4338_ = _e772;
phi_4336_ = (_e431 + 1i);
}
}
let _e511 = phi_4348_;
let _e513 = phi_4342_;
phi_4380_ = _e511;
if (_e513 < 0.985f) {
let _e515 = (*ro_1);
let _e516 = (*rd_1);
let _e518 = (_e515 + (_e516 * _e401));
q_3 = _e518;
let _e519 = _e518.xz;
let _e520 = floor(_e519);
c_9 = _e520;
let _e522 = (*fogK_1);
let _e524 = exp((-(_e401) * _e522));
let _e526 = c_9[0u];
phi_4366_ = 0f;
phi_4356_ = _e511;
if (abs((_e526 + 0.5f)) < _e425) {
let _e530 = gSide;
let _e532 = c_9[0u];
let _e536 = gSide;
param_34 = (((((_e346 * _e530) + _e532) + _e425) + 0.5f) / (4f * _e536));
let _e540 = c_9[1u];
param_35 = _e540;
let _e541 = lampAt_f((&param_34), (&param_35));
d_5 = _e541;
let _e543 = c_9[0u];
let _e547 = d_5.off[0u];
let _e550 = d_5.r;
let _e553 = d_5.lift;
let _e555 = c_9[1u];
let _e559 = d_5.off[1u];
param_36 = _e541;
param_37 = _e518;
param_38 = vec3<f32>(((_e543 + 0.5f) + _e547), ((0.03f + _e550) + _e553), ((_e555 + 0.5f) + _e559));
param_39 = vec3<f32>(0f, 1f, 0f);
let _e562 = pool_f((&param_36), (&param_37), (&param_38), (&param_39));
let _e565 = gOther;
if _e565 {
let _e568 = given.uOwn[4i];
let _e573 = q_3[0u];
let _e574 = c_9[0u];
let _e579 = q_3[2u];
let _e580 = c_9[1u];
phi_4346_ = ((1f - (0.75f * max(_e568, 0f))) * smoothstep(0.5f, 0.3f, max(abs(((_e573 - _e574) - 0.5f)), abs(((_e579 - _e580) - 0.5f)))));
} else {
phi_4346_ = 1f;
}
let _e588 = phi_4346_;
let _e591 = d_5.r;
let _e594 = d_5.r;
let _e599 = d_5.off;
let _e603 = d_5.lift;
phi_4366_ = (smoothstep(((_e591 * 1.9f) + 0.12f), (_e594 * 0.3f), length((((_e519 - _e520) - vec2<f32>(0.5f, 0.5f)) - _e599))) * exp((_e603 * -0.7f)));
phi_4356_ = (_e511 + (((_e562 * (1f - _e513)) * _e524) * _e588));
}
let _e609 = phi_4366_;
let _e611 = phi_4356_;
let _e612 = gOther;
phi_4368_ = _e611;
if !(_e612) {
let _e615 = gSide;
let _e618 = q_3[0u];
let _e621 = gSide;
param_40 = clamp(((((_e346 * _e615) + _e618) + _e425) / (4f * _e621)), 0f, 1f);
let _e626 = q_3[2u];
param_41 = _e626;
param_42 = _e401;
let _e627 = wallLight_f((&param_40), (&param_41), (&param_42));
phi_4368_ = (_e611 + ((_e627 * (1f - _e513)) * _e524));
}
let _e632 = phi_4368_;
let _e633 = gHalf;
let _e635 = q_3[0u];
let _e637 = (_e633 - abs(_e635));
let _e638 = gOther;
if _e638 {
let _e639 = gSide;
let _e641 = q_3[0u];
let _e644 = gSide;
param_43 = clamp(((((_e346 * _e639) + _e641) + _e425) / (4f * _e644)), 0f, 1f);
let _e649 = q_3[2u];
param_44 = _e649;
let _e650 = openAt_f((&param_43), (&param_44));
phi_4358_ = _e650;
} else {
phi_4358_ = 0f;
}
let _e652 = phi_4358_;
let _e654 = (_e524 * (1f - _e652));
let _e655 = gOther;
phi_4372_ = _e632;
if _e655 {
let _e657 = gAir;
let _e662 = given.uOwn[4i];
let _e665 = given.uOwn[5i];
let _e670 = gSide;
let _e672 = q_3[0u];
let _e675 = gSide;
param_45 = _e518;
param_46 = clamp(((((_e346 * _e670) + _e672) + _e425) / (4f * _e675)), 0f, 1f);
param_47 = vec3<f32>(0f, 1f, 0f);
param_48 = _e609;
let _e679 = paleWall_f((&param_45), (&param_46), (&param_47), (&param_48));
let _e683 = gS;
phi_4372_ = (_e632 + (((_e657 * (1f - _e654)) + ((_e679 * (_e654 * max(_e662, (0.2f * max(_e665, 0f))))) * (1f - (0.5f * exp(((_e637 * -2f) / _e683)))))) * (1f - _e513)));
}
let _e693 = phi_4372_;
let _e694 = gOther;
phi_4379_ = _e693;
if _e694 {
let _e696 = gSide;
let _e698 = q_3[0u];
let _e701 = gSide;
param_49 = clamp(((((_e346 * _e696) + _e698) + _e425) / (4f * _e701)), 0f, 1f);
let _e706 = q_3[2u];
param_50 = _e706;
param_51 = _e401;
let _e707 = wallLight_f((&param_49), (&param_50), (&param_51));
phi_4379_ = (_e693 + ((_e707 * (1f - _e513)) * _e654));
}
let _e712 = phi_4379_;
let _e713 = gOther;
if _e713 {
let _e716 = given.uOwn[4i];
phi_4373_ = (1f - (0.7f * max(_e716, 0f)));
} else {
phi_4373_ = 1f;
}
let _e721 = phi_4373_;
let _e722 = (_e654 * _e721);
let _e724 = q_3[2u];
let _e727 = given.uTravel;
param_52 = fract(((_e724 * 0.03125f) - (_e727 * 0.25f)));
let _e731 = band_f((&param_52));
let _e733 = (0.35f + (0.65f * _e731));
let _e734 = (1f - _e513);
let _e735 = (*now);
let _e739 = gS;
let _e745 = given.uLevel;
let _e751 = (*now);
let _e754 = gS;
phi_4380_ = ((_e712 + (((((_e735 * _e734) * exp(((_e637 * -16f) / _e739))) * _e733) * (0.5f + (1.2f * _e745))) * _e722)) + ((((((_e751 * _e734) * exp(((_e637 * -1.6f) / _e754))) * _e733) * 0.05f) * (0.5f + _e745)) * _e722));
}
let _e765 = phi_4380_;
return _e765;
}
fn roundTunnel_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, fogK_2: ptr<function, f32>) -> vec3<f32> {
var pm: vec2<f32>;
var d_6: Lamp;
var param_53: f32;
var param_54: f32;
var param_55: Lamp;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var q_4: vec3<f32>;
var d_7: Lamp;
var param_62: f32;
var param_63: f32;
var param_64: Lamp;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var in: vec2<f32>;
var param_71: Lamp;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var phi_4308_: f32;
var phi_4303_: f32;
var phi_4302_: i32;
var phi_4321_: vec3<f32>;
var phi_4304_: f32;
var phi_4324_: vec3<f32>;
var phi_4306_: f32;
var phi_4305_: i32;
var local_2: f32;
var phi_2187_: bool;
var phi_2197_: bool;
var phi_4320_: vec3<f32>;
var phi_4317_: f32;
var phi_4328_: vec3<f32>;
var phi_4327_: vec3<f32>;
var phi_4329_: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
let _e311 = (*rd_2);
let _e313 = (*rd_2);
let _e315 = dot(_e311.xy, _e313.xy);
let _e316 = (*ro_2);
let _e318 = (*rd_2);
let _e320 = dot(_e316.xy, _e318.xy);
let _e321 = (*ro_2);
let _e323 = (*ro_2);
let _e325 = dot(_e321.xy, _e323.xy);
if (_e315 < 0.00001f) {
let _e327 = gAir;
return _e327;
}
let _e328 = gR;
let _e329 = gFold;
let _e331 = gOther;
let _e333 = gLift;
let _e337 = given.uHits;
let _e339 = given.uCue;
let _e343 = (((_e328 - _e329) - (select(1f, 1.35f, _e331) * _e333)) - (0.5f * max(_e337, (0.7f * _e339))));
let _e345 = (_e343 - 0.85f);
let _e346 = -(_e320);
let _e347 = (_e320 * _e320);
let _e355 = ((_e346 + sqrt(max((_e347 - (_e315 * (_e325 - (_e345 * _e345)))), 0f))) / _e315);
let _e356 = gR;
let _e357 = gR;
let _e364 = ((_e346 + sqrt((_e347 - (_e315 * (_e325 - (_e356 * _e357)))))) / _e315);
let _e365 = gS;
if (_e355 > (110f * _e365)) {
let _e368 = gAir;
return _e368;
}
let _e370 = (*ro_2)[2u];
let _e372 = (*rd_2)[2u];
let _e376 = (*ro_2)[2u];
let _e377 = (*rd_2)[2u];
let _e381 = (*rd_2)[2u];
let _e383 = select(1f, -1f, (_e381 < 0f));
phi_4308_ = 0f;
phi_4303_ = floor((_e370 + (_e372 * _e355)));
phi_4302_ = 0i;
phi_4321_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e385 = phi_4308_;
let _e387 = phi_4303_;
let _e389 = phi_4302_;
let _e391 = phi_4321_;
phi_4320_ = _e391;
phi_4317_ = _e385;
if (_e389 < 54i) {
let _e393 = (_e387 + 0.5f);
let _e394 = (_e393 * 0.0078125f);
let _e395 = (*ro_2);
let _e397 = (*rd_2);
let _e399 = (*ro_2)[2u];
let _e401 = (*rd_2)[2u];
if (abs(_e401) < 0.0001f) {
phi_4304_ = 0.0001f;
} else {
let _e404 = (*rd_2)[2u];
phi_4304_ = _e404;
}
let _e406 = phi_4304_;
pm = (_e395.xy + (_e397.xy * clamp(((_e393 - _e399) / _e406), _e355, _e364)));
let _e412 = pm[1u];
let _e414 = pm[0u];
let _e420 = gRows;
phi_4324_ = _e391;
phi_4306_ = _e385;
phi_4305_ = 0i;
loop {
let _e425 = phi_4324_;
let _e427 = phi_4306_;
let _e429 = phi_4305_;
local_3 = _e427;
local_5 = _e425;
local_2 = _e427;
local_8 = _e425;
local_9 = _e427;
if (_e429 < 2i) {
let _e432 = (floor(((fract((((atan2(_e412, _e414) * 0.15915494f) + 0.25f) - _e394)) * _e420) - 0.5f)) + f32(_e429));
let _e433 = gRows;
let _e438 = ((_e432 - (floor((_e432 / _e433)) * _e433)) + 0.5f);
let _e439 = gRows;
param_53 = (_e438 / _e439);
param_54 = _e387;
let _e441 = lampAt_f((&param_53), (&param_54));
d_6 = _e441;
let _e444 = d_6.off[0u];
let _e446 = gRows;
let _e450 = (((((_e438 + _e444) / _e446) - 0.25f) + _e394) * 6.2831855f);
let _e451 = cos(_e450);
let _e452 = sin(_e450);
let _e454 = gR;
let _e457 = d_6.r;
let _e460 = d_6.lift;
let _e462 = (vec2<f32>(_e451, _e452) * (((_e454 - 0.03f) - _e457) - _e460));
let _e465 = d_6.off[1u];
let _e472 = given.uOwn[6i];
if (_e472 < 0f) {
gAxis = vec3<f32>(-(_e452), _e451, 0f);
let _e477 = d_6.r;
let _e478 = d_6.lift;
let _e480 = gR;
gRod = ((-0.5f * _e472) * (1f - ((_e477 + _e478) / _e480)));
}
param_55 = _e441;
param_56 = vec3<f32>(_e462.x, _e462.y, (_e393 + _e465));
let _e484 = (*ro_2);
param_57 = _e484;
let _e485 = (*rd_2);
param_58 = _e485;
let _e486 = (*fogK_2);
param_59 = _e486;
param_60 = _e425;
param_61 = _e427;
lay_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61));
let _e487 = param_60;
let _e488 = param_61;
local_6 = _e487;
local_7 = _e488;
continue;
} else {
break;
}
continuing {
let _e672 = local_6;
phi_4324_ = _e672;
let _e675 = local_7;
phi_4306_ = _e675;
phi_4305_ = (_e429 + 1i);
}
}
let _e490 = gOther;
let _e493 = local_2;
let _e494 = (_e493 > select(0.985f, 0.94f, _e490));
phi_2187_ = _e494;
if !(_e494) {
phi_2187_ = (((_e387 - floor((_e376 + (_e377 * _e364)))) * _e383) >= 0f);
}
let _e500 = phi_2187_;
phi_2197_ = _e500;
if !(_e500) {
let _e502 = gOther;
phi_2197_ = (_e389 >= select(35i, 45i, _e502));
}
let _e506 = phi_2197_;
if _e506 {
let _e682 = local_8;
phi_4320_ = _e682;
let _e685 = local_9;
phi_4317_ = _e685;
break;
}
local_4 = (_e387 + _e383);
continue;
} else {
break;
}
continuing {
let _e661 = local_3;
phi_4308_ = _e661;
let _e664 = local_4;
phi_4303_ = _e664;
phi_4302_ = (_e389 + 1i);
let _e668 = local_5;
phi_4321_ = _e668;
}
}
let _e510 = phi_4320_;
let _e512 = phi_4317_;
phi_4329_ = _e510;
if (_e512 < 0.985f) {
let _e514 = (*ro_2);
let _e515 = (*rd_2);
let _e517 = (_e514 + (_e515 * _e364));
q_4 = _e517;
let _e519 = q_4[2u];
let _e520 = floor(_e519);
let _e521 = (_e520 + 0.5f);
let _e522 = (_e521 * 0.0078125f);
let _e524 = q_4[1u];
let _e526 = q_4[0u];
let _e532 = gRows;
let _e533 = (fract((((atan2(_e524, _e526) * 0.15915494f) + 0.25f) - _e522)) * _e532);
let _e535 = (floor(_e533) + 0.5f);
let _e536 = gRows;
param_62 = (_e535 / _e536);
param_63 = _e520;
let _e538 = lampAt_f((&param_62), (&param_63));
d_7 = _e538;
let _e541 = d_7.off[0u];
let _e543 = gRows;
let _e547 = (((((_e535 + _e541) / _e543) - 0.25f) + _e522) * 6.2831855f);
let _e552 = vec3<f32>(-(cos(_e547)), -(sin(_e547)), 0f);
let _e555 = gR;
let _e558 = d_7.r;
let _e561 = d_7.lift;
let _e563 = (-(_e552.xy) * (((_e555 - 0.03f) - _e558) - _e561));
let _e566 = vec3<f32>(_e563.x, _e563.y, _e521);
param_64 = _e538;
param_65 = _e517;
param_66 = _e566;
param_67 = _e552;
let _e567 = pool_f((&param_64), (&param_65), (&param_66), (&param_67));
let _e568 = gRows;
param_68 = (_e533 / _e568);
let _e570 = q_4[2u];
param_69 = _e570;
param_70 = _e364;
let _e571 = wallLight_f((&param_68), (&param_69), (&param_70));
let _e573 = gOther;
phi_4328_ = _e510;
phi_4327_ = (_e567 + _e571);
if _e573 {
let _e574 = (_e566 - _e517);
let _e575 = dot(_e574, _e552);
let _e583 = given.uOwn[4i];
let _e584 = max(_e583, 0f);
let _e586 = q_4[2u];
in = abs((vec2<f32>(fract(_e533), fract(_e586)) - vec2<f32>(0.5f, 0.5f)));
param_71 = _e538;
param_72 = _e517;
param_73 = _e566;
param_74 = _e552;
let _e591 = pool_f((&param_71), (&param_72), (&param_73), (&param_74));
let _e593 = in[0u];
let _e595 = in[1u];
let _e599 = gRows;
param_75 = (_e533 / _e599);
let _e601 = q_4[2u];
param_76 = _e601;
param_77 = _e364;
let _e602 = wallLight_f((&param_75), (&param_76), (&param_77));
let _e609 = given.uOwn[5i];
let _e613 = gRows;
let _e615 = d_7.r;
let _e618 = d_7.r;
param_78 = _e517;
param_79 = (_e533 / _e613);
param_80 = _e552;
param_81 = (smoothstep(((_e615 * 1.9f) + 0.12f), (_e618 * 0.3f), sqrt(max((dot(_e574, _e574) - (_e575 * _e575)), 0f))) * exp((_e575 * -0.7f)));
let _e625 = paleWall_f((&param_78), (&param_79), (&param_80), (&param_81));
let _e628 = gRows;
param_82 = (_e533 / _e628);
let _e630 = q_4[2u];
param_83 = _e630;
let _e631 = openAt_f((&param_82), (&param_83));
let _e632 = (1f - _e631);
let _e635 = gAir;
let _e638 = (*fogK_2);
phi_4328_ = (_e510 + ((_e635 * (1f - _e512)) * (1f - (exp((-(_e364) * _e638)) * _e632))));
phi_4327_ = (((((_e591 * smoothstep(0.5f, 0.3f, max(_e593, _e595))) + _e602) * (1f - (0.75f * _e584))) + (_e625 * max(_e584, (0.2f * max(_e609, 0f))))) * _e632);
}
let _e646 = phi_4328_;
let _e648 = phi_4327_;
let _e652 = (*fogK_2);
phi_4329_ = (_e646 + ((_e648 * (1f - _e512)) * exp((-(_e364) * _e652))));
}
let _e658 = phi_4329_;
return _e658;
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var phi_3163_: bool;
var phi_3170_: bool;
var phi_3177_: bool;
var phi_3184_: bool;
var phi_3191_: bool;
var phi_3198_: bool;
var phi_3205_: bool;
var phi_3236_: bool;
var phi_3253_: bool;
var phi_3278_: bool;
var phi_4384_: f32;
var phi_4385_: f32;
var phi_3322_: bool;
var phi_4386_: f32;
var phi_4390_: f32;
var phi_4391_: vec3<f32>;
let _e291 = given.uKind[0i];
let _e293 = given.uDrone;
let _e297 = given.uKind[1i];
let _e299 = given.uPad;
let _e304 = given.uKind[2i];
let _e306 = given.uTexture;
let _e311 = given.uKind[3i];
let _e313 = given.uPhrase;
let _e318 = given.uKind[4i];
let _e320 = given.uHits;
let _e329 = ((((((_e291 * _e293) + (_e297 * _e299)) + (_e304 * _e306)) + (_e311 * _e313)) + (_e318 * _e320)) / vec3((((((0.4f + _e293) + _e299) + _e306) + _e313) + _e320)));
let _e333 = max(mix(vec3(dot(_e329, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e329, vec3<f32>(1.7f, 1.7f, 1.7f)), vec3<f32>(0f, 0f, 0f));
gNowCol = _e333;
let _e336 = given.uOwn[0i];
let _e337 = (_e336 != 0f);
phi_3163_ = _e337;
if !(_e337) {
let _e341 = given.uOwn[1i];
phi_3163_ = (_e341 != 0f);
}
let _e344 = phi_3163_;
phi_3170_ = _e344;
if !(_e344) {
let _e348 = given.uOwn[2i];
phi_3170_ = (_e348 != 0f);
}
let _e351 = phi_3170_;
phi_3177_ = _e351;
if !(_e351) {
let _e355 = given.uOwn[3i];
phi_3177_ = (_e355 != 0f);
}
let _e358 = phi_3177_;
phi_3184_ = _e358;
if !(_e358) {
let _e362 = given.uOwn[4i];
phi_3184_ = (_e362 != 0f);
}
let _e365 = phi_3184_;
phi_3191_ = _e365;
if !(_e365) {
let _e369 = given.uOwn[5i];
phi_3191_ = (_e369 != 0f);
}
let _e372 = phi_3191_;
phi_3198_ = _e372;
if !(_e372) {
let _e376 = given.uOwn[6i];
phi_3198_ = (_e376 != 0f);
}
let _e379 = phi_3198_;
phi_3205_ = _e379;
if !(_e379) {
let _e383 = given.uOwn[7i];
phi_3205_ = (_e383 != 0f);
}
let _e386 = phi_3205_;
gOther = _e386;
gS = 1f;
gRows = 48f;
gR = 7.64f;
let _e388 = given.uVar;
gLift = mix(1.7f, 1.25f, _e388);
gHalf = 6.5f;
gSide = 8f;
gFold = 0f;
gRod = 0f;
gAir = vec3<f32>(0f, 0f, 0f);
gAxis = vec3<f32>(0f, 0f, 1f);
gSun = vec3<f32>(-0.4f, 0.62f, -0.67f);
let _e390 = gOther;
if _e390 {
let _e394 = exp2((_e336 * select(1.5f, 1f, (_e336 > 0f))));
phi_3236_ = _e337;
if _e337 {
phi_3236_ = (_e388 < 0.5f);
}
let _e397 = phi_3236_;
if _e397 {
gRows = floor(((48f * _e394) + 0.5f));
let _e401 = gRows;
gS = (_e401 * 0.020833334f);
}
phi_3253_ = _e337;
if _e337 {
phi_3253_ = (_e388 > 0.5f);
}
let _e405 = phi_3253_;
if _e405 {
gSide = (2f * floor(((4f * _e394) + 0.5f)));
let _e410 = gSide;
gS = mix((_e410 * 0.125f), 1f, select(0f, 0.25f, (_e336 < 0f)));
}
let _e415 = gS;
gR = (7.64f * _e415);
let _e417 = (_e388 > 0.5f);
phi_3278_ = _e417;
if _e417 {
phi_3278_ = _e337;
}
let _e419 = phi_3278_;
if _e419 {
let _e420 = gSide;
let _e422 = gS;
phi_4384_ = ((0.5f * _e420) + (2.5f * _e422));
} else {
phi_4384_ = 6.5f;
}
let _e426 = phi_4384_;
gHalf = _e426;
let _e427 = gS;
let _e429 = gLift;
gLift = (_e429 * min(_e427, 1f));
let _e433 = given.uOwn[7i];
if (_e388 < 0.5f) {
let _e436 = gR;
phi_4385_ = (0.36f * _e436);
} else {
let _e438 = gHalf;
phi_4385_ = (0.3f * _e438);
}
let _e441 = phi_4385_;
gFold = (abs(_e433) * _e441);
let _e445 = given.uOwn[6i];
gRod = (0.5f * abs(_e445));
let _e448 = (_e445 < 0f);
phi_3322_ = _e448;
if _e448 {
phi_3322_ = _e417;
}
let _e450 = phi_3322_;
if _e450 {
gAxis = vec3<f32>(1f, 0f, 0f);
}
let _e451 = gSun;
let _e454 = given.uOwn[5i];
gSun = normalize(mix(_e451, vec3<f32>(-0.66f, 0.66f, -0.3f), vec3(max(_e454, 0f))));
let _e459 = gSun;
let _e462 = given.uOwn[4i];
gSun = normalize(mix(_e459, vec3<f32>(-0.1f, 0.45f, 0.85f), vec3(max(-(_e462), 0f))));
}
let _e469 = given.uTravel;
let _e471 = gS;
gCamZ = (fract((((_e469 * 16f) * _e471) * 0.0078125f)) * 128f);
let _e477 = given.uTime;
let _e484 = gCamZ;
ro_3 = vec3<f32>((1.2f * sin((_e477 * 0.17f))), sin(((_e477 * 0.13f) + 1f)), _e484);
let _e486 = (*p_3);
rd_3 = normalize(vec3<f32>(_e486.x, _e486.y, 0.74f));
let _e491 = gOther;
if _e491 {
let _e492 = gS;
let _e493 = ro_3;
let _e495 = (_e493.xy * _e492);
ro_3[0u] = _e495.x;
ro_3[1u] = _e495.y;
if (_e388 < 0.5f) {
let _e501 = gR;
let _e502 = gFold;
let _e504 = gLift;
phi_4386_ = (((_e501 - _e502) - (1.35f * _e504)) - 0.85f);
} else {
let _e508 = gHalf;
let _e509 = gFold;
let _e511 = gLift;
phi_4386_ = (((_e508 - _e509) - (1.35f * _e511)) - 0.85f);
}
let _e516 = phi_4386_;
let _e518 = gS;
let _e522 = ro_3;
let _e524 = (_e522.xy * min(1f, ((0.5f * _e516) / (1.57f * _e518))));
ro_3[0u] = _e524.x;
ro_3[1u] = _e524.y;
let _e529 = given.uOwn[3i];
if (_e529 > 0f) {
let _e531 = ro_3[1u];
ro_3[1u] = mix(_e531, (-0.55f * _e516), _e529);
param_84 = (-0.06f * _e529);
let _e535 = rot_f((&param_84));
let _e536 = rd_3;
let _e538 = (_e535 * _e536.yz);
rd_3[1u] = _e538.x;
rd_3[2u] = _e538.y;
}
if (_e529 < 0f) {
param_85 = (-1.05f * _e529);
let _e545 = rot_f((&param_85));
let _e546 = rd_3;
let _e548 = (_e545 * _e546.xz);
rd_3[0u] = _e548.x;
rd_3[2u] = _e548.y;
param_86 = (0.16f * _e529);
let _e554 = rot_f((&param_86));
let _e555 = rd_3;
let _e557 = (_e554 * _e555.xy);
rd_3[0u] = _e557.x;
rd_3[1u] = _e557.y;
}
}
param_87 = (0.12f * sin((_e477 * 0.071f)));
let _e564 = rot_f((&param_87));
let _e565 = rd_3;
let _e567 = (_e564 * _e565.xy);
rd_3[0u] = _e567.x;
rd_3[1u] = _e567.y;
param_88 = (0.09f * sin((_e477 * 0.11f)));
let _e575 = rot_f((&param_88));
let _e576 = rd_3;
let _e578 = (_e575 * _e576.yz);
rd_3[1u] = _e578.x;
rd_3[2u] = _e578.y;
param_89 = (0.12f * sin(((_e477 * 0.083f) + 2f)));
let _e586 = rot_f((&param_89));
let _e587 = rd_3;
let _e589 = (_e586 * _e587.xz);
rd_3[0u] = _e589.x;
rd_3[2u] = _e589.y;
let _e592 = gOther;
phi_4390_ = 0.04f;
if _e592 {
let _e593 = gS;
let _e597 = given.uOwn[2i];
if (_e597 != 0f) {
let _e601 = exp2((vec2<f32>(-1f, 1f) * (0.8f * _e597)));
let _e603 = ro_3;
let _e605 = (_e603.xy * min(_e601, vec2<f32>(1f, 1f)));
ro_3[0u] = _e605.x;
ro_3[1u] = _e605.y;
let _e610 = rd_3;
let _e612 = (_e610.xy * _e601);
rd_3[0u] = _e612.x;
rd_3[1u] = _e612.y;
let _e615 = rd_3;
rd_3 = normalize(_e615);
}
let _e619 = given.uOwn[4i];
let _e620 = max(_e619, 0f);
let _e622 = max(-(_e619), 0f);
let _e623 = rd_3[2u];
let _e624 = clamp(_e623, 0f, 1f);
if (_e620 > 0f) {
let _e634 = given.uLevel;
let _e638 = gAir;
gAir = (_e638 + ((mix(vec3<f32>(0.93f, 0.92f, 0.9f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e297 * 0.5f)), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e620) * ((0.9f + ((0.6f * _e624) * _e624)) + (0.1f * _e634))));
}
if (_e622 > 0f) {
let _e647 = given.uLevel;
let _e661 = gAir;
gAir = (_e661 + ((((((_e297 * _e297) * 0.3f) * pow(_e624, 4f)) + ((mix(_e311, _e297, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.9f + (0.4f * _e647))) * pow(_e624, 24f))) + ((((_e311 * 0.6f) + vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.7f) * pow(_e624, 260f))) * _e622));
}
phi_4390_ = ((0.04f / _e593) * ((1f - (0.5f * _e620)) + (0.2f * _e622)));
}
let _e669 = phi_4390_;
if (_e388 < 0.5f) {
let _e671 = ro_3;
param_90 = _e671;
let _e672 = rd_3;
param_91 = _e672;
param_92 = _e669;
let _e673 = roundTunnel_f((&param_90), (&param_91), (&param_92));
phi_4391_ = _e673;
} else {
let _e674 = ro_3;
param_93 = _e674;
let _e675 = rd_3;
param_94 = _e675;
param_95 = _e669;
param_96 = _e333;
let _e676 = squareDuct_f((&param_93), (&param_94), (&param_95), (&param_96));
phi_4391_ = _e676;
}
let _e678 = phi_4391_;
param_97 = (_e678 * 1.5f);
let _e680 = tone_f((&param_97));
return _e680;
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_98: f32;
var phi_4392_: f32;
let _e276 = given.uStand[0u];
param_98 = _e276;
let _e277 = rot_f((&param_98));
let _e278 = (*p_4);
(*p_4) = (_e277 * _e278);
let _e282 = given.uBend[0u];
if (_e282 > 1.5f) {
let _e284 = (6.2831855f / _e282);
let _e285 = (*p_4);
let _e286 = length(_e285);
if (_e286 > 0.00001f) {
let _e289 = (*p_4)[1u];
let _e291 = (*p_4)[0u];
phi_4392_ = atan2(_e289, _e291);
} else {
phi_4392_ = 0f;
}
let _e294 = phi_4392_;
let _e301 = abs(((_e294 - (floor((_e294 / _e284)) * _e284)) - (3.1415927f / _e282)));
(*p_4) = (vec2<f32>(cos(_e301), sin(_e301)) * _e286);
}
let _e308 = given.uBend[1u];
let _e310 = (*p_4);
let _e311 = (*p_4);
let _e316 = (*p_4);
(*p_4) = (_e316 * max(0.2f, (1f + ((0.55f * _e308) * dot(_e310, _e311)))));
let _e320 = given.uBend[2u];
let _e323 = (*p_4)[1u];
let _e326 = given.uTime;
let _e330 = (*p_4)[1u];
let _e338 = (*p_4)[0u];
let _e343 = (*p_4)[0u];
let _e352 = (*p_4);
(*p_4) = (_e352 + (vec2<f32>((sin(((_e323 * 9f) + (_e326 * 0.53f))) + (0.6f * sin(((_e330 * 21f) - (_e326 * 0.71f))))), (sin(((_e338 * 8f) - (_e326 * 0.47f))) + (0.6f * sin(((_e343 * 19f) + (_e326 * 0.67f)))))) * (0.02f * _e320)));
let _e354 = (*p_4);
let _e357 = given.uStand[3u];
let _e361 = given.uStand;
return ((_e354 / vec2(_e357)) + _e361.yz);
}
fn main_1() {
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec3<f32>;
var param_102: vec2<f32>;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: vec2<f32>;
var phi_4276_: vec2<f32>;
var phi_4277_: vec3<f32>;
let _e281 = gl_FragCoord_1[0u];
let _e284 = given.uRes[1u];
let _e286 = gl_FragCoord_1[1u];
let _e288 = gl_FragCoord_1;
let _e293 = vec4<f32>(_e281, (_e284 - _e286), _e288.z, _e288.w).xy;
let _e295 = given.uRes;
let _e299 = ((_e293 - (_e295 * 0.5f)) / vec2(_e284));
let _e301 = given.uSize;
let _e304 = (_e299 / vec2((0.5f + _e301)));
let _e306 = given.uWorld;
let _e307 = (_e306 > 0.5f);
phi_4276_ = _e304;
if _e307 {
param_99 = _e304;
let _e308 = worldStand_f((&param_99));
phi_4276_ = _e308;
}
let _e310 = phi_4276_;
param_100 = _e310;
let _e311 = render_f((&param_100));
let _e312 = max(_e311, vec3<f32>(0f, 0f, 0f));
phi_4277_ = _e312;
if _e307 {
param_101 = _e312;
param_102 = _e299;
let _e313 = worldColour_f((&param_101), (&param_102));
phi_4277_ = _e313;
}
let _e315 = phi_4277_;
param_103 = _e315;
let _e317 = given.uHue;
param_104 = _e317;
let _e318 = hueShift_f((&param_103), (&param_104));
param_105 = _e318;
let _e319 = grade_f((&param_105));
let _e321 = given.uTime;
param_106 = (_e293 + vec2((fract(_e321) * 91.7f)));
let _e326 = hash21_f((&param_106));
let _e331 = clamp((_e319 + vec3(((_e326 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e331.x, _e331.y, _e331.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
