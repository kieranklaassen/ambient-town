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
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e292 = (*p);
(*p) = fract((_e292 * vec2<f32>(105.354f, 406.228f)));
let _e295 = (*p);
let _e296 = (*p);
let _e299 = (*p);
(*p) = (_e299 + vec2(dot(_e295, (_e296 + vec2<f32>(47.04f, 47.04f)))));
let _e303 = (*p)[0u];
let _e305 = (*p)[1u];
return fract((_e303 * _e305));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e292 = (*c);
let _e300 = (*c)[2u];
let _e304 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e292.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e304)) * _e300);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e294 = (*c_1);
let _e299 = (*c_1);
let _e305 = (*c_1)[2u];
let _e307 = (*c_1)[1u];
let _e310 = mix(vec4<f32>(_e294.z, _e294.y, -1f, 0.6666667f), vec4<f32>(_e299.y, _e299.z, 0f, -0.33333334f), vec4(step(_e305, _e307)));
q = _e310;
let _e313 = (*c_1)[0u];
let _e318 = (*c_1)[0u];
let _e323 = q[0u];
let _e324 = (*c_1)[0u];
r = mix(vec4<f32>(_e310.x, _e310.y, _e310.w, _e313), vec4<f32>(_e318, _e310.y, _e310.z, _e310.x), vec4(step(_e323, _e324)));
let _e329 = r[0u];
let _e331 = r[3u];
let _e333 = r[1u];
let _e335 = (_e329 - min(_e331, _e333));
let _e337 = r[2u];
let _e338 = r[3u];
let _e339 = r[1u];
let _e346 = r[0u];
let _e349 = r[0u];
return vec3<f32>(abs((_e337 + ((_e338 - _e339) / ((6f * _e335) + 0.000001f)))), (_e335 / (_e346 + 0.000001f)), _e349);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4842_: bool;
let _e296 = given.uCalm;
let _e297 = (_e296 <= 0f);
phi_4842_ = _e297;
if _e297 {
let _e299 = given.uPull;
phi_4842_ = (_e299 <= 0f);
}
let _e302 = phi_4842_;
if _e302 {
let _e303 = (*c_2);
return _e303;
}
let _e304 = (*c_2);
param = _e304;
let _e305 = gradeToHsv_f((&param));
h = _e305;
let _e307 = given.uArcMid;
let _e309 = given.uArcWide;
let _e311 = h[0u];
let _e319 = h[1u];
let _e322 = h[2u];
param_1 = vec3<f32>(fract((_e307 + (_e309 * sin((6.2831855f * (_e311 - 0.32f)))))), (_e319 * 0.9f), _e322);
let _e324 = gradeToRgb_f((&param_1));
let _e325 = (*c_2);
let _e327 = given.uPull;
(*c_2) = mix(_e325, _e324, vec3(_e327));
let _e330 = (*c_2);
let _e332 = (*c_2);
(*c_2) = mix(_e332, vec3(dot(_e330, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e296));
let _e336 = min(_e296, 0.5f);
let _e337 = (*c_2);
return ((_e337 * (1f - (0.2f * _e336))) + vec3((0.024f * _e336)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e293 = (*turn);
let _e294 = (_e293 * 6.2831855f);
let _e295 = cos(_e294);
let _e296 = (*c_3);
let _e298 = (*c_3);
let _e303 = (*c_3);
return (((_e296 * _e295) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e298) * sin(_e294))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e303)) * (1f - _e295)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e292 = (*c_4);
return dot(_e292, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5192_: f32;
var phi_5193_: vec3<f32>;
var phi_5194_: f32;
let _e296 = (*c_5);
let _e300 = given.uTouch[0u];
(*c_5) = (min(_e296, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e300)));
let _e304 = (*c_5);
let _e307 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e304, vec3((1f + (select(1.1f, 0.7f, (_e307 < 0f)) * _e307)))), vec3<f32>(0f, 0f, 0f));
let _e315 = (*c_5);
param_2 = _e315;
let _e316 = worldLight_f((&param_2));
let _e319 = given.uTouch[3u];
phi_5192_ = _e316;
if (_e319 > 0f) {
let _e321 = (*c_5);
(*c_5) = max((_e321 + vec3((_e319 * (1f - (2f * min(_e316, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e329 = (*c_5);
param_3 = _e329;
let _e330 = worldLight_f((&param_3));
phi_5192_ = _e330;
}
let _e332 = phi_5192_;
let _e334 = given.uToned;
if (_e334 > 0f) {
let _e336 = clamp(_e332, 0f, 1f);
if (_e336 < 0.5f) {
let _e340 = given.uTones[0i];
let _e343 = given.uTones[1i];
phi_5193_ = mix(_e340, _e343, vec3(smoothstep(0f, 0.5f, _e336)));
} else {
let _e349 = given.uTones[1i];
let _e352 = given.uTones[2i];
phi_5193_ = mix(_e349, _e352, vec3(smoothstep(0.5f, 1f, _e336)));
}
let _e357 = phi_5193_;
let _e358 = (*c_5);
(*c_5) = mix(_e358, _e357, vec3(_e334));
}
let _e361 = (*c_5);
param_4 = _e361;
let _e362 = worldLight_f((&param_4));
let _e364 = (*c_5);
let _e367 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e362), _e364, vec3((1f + (select(1.2f, 1f, (_e367 < 0f)) * _e367)))), vec3<f32>(0f, 0f, 0f));
let _e377 = given.uMist[3u];
if (_e377 > 0f) {
let _e380 = (*p_1)[1u];
let _e382 = clamp((0.5f + _e380), 0f, 1f);
let _e384 = given.uMistFrom;
if (_e384 < 0f) {
phi_5194_ = mix(1f, (1f - _e382), -(_e384));
} else {
phi_5194_ = mix(1f, _e382, _e384);
}
let _e391 = phi_5194_;
let _e392 = (*c_5);
let _e394 = given.uMist;
(*c_5) = mix(_e392, _e394.xyz, vec3(clamp((_e377 * mix(1f, (1.4f * _e391), abs(_e384))), 0f, 1f)));
}
let _e403 = (*c_5);
let _e405 = given.uEdge;
let _e406 = (*p_1);
return (_e403 * (1f - (_e405 * smoothstep(0.3f, 1.05f, length((_e406 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e292 = (*light);
(*light) = max(_e292, vec3<f32>(0f, 0f, 0f));
let _e294 = (*light);
let _e295 = (*light);
let _e299 = (*light);
(*light) = ((_e294 * (vec3<f32>(1f, 1f, 1f) + (_e295 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e299));
let _e302 = (*light);
return pow(_e302, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn glDeep_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e292 = (*c_6);
let _e293 = (*c_6);
let _e296 = (*c_6);
return (((_e292 * _e293) * 2f) + (_e296 * 0.12f));
}
fn glSky_f(rd: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: vec3<f32>;
var phi_5053_: vec3<f32>;
var phi_5054_: vec3<f32>;
let _e296 = (*rd)[1u];
let _e299 = clamp((max(_e296, 0f) * 1.9f), 0f, 1f);
let _e300 = (*night);
let _e303 = given.uOwn[3i];
let _e305 = max(-(_e303), 0f);
phi_5053_ = _e300;
if (_e305 > 0f) {
let _e309 = given.uKind[1i];
param_5 = _e309;
let _e310 = glDeep_f((&param_5));
let _e315 = given.uKind[0i];
param_6 = _e315;
let _e316 = glDeep_f((&param_6));
let _e322 = (*night);
phi_5053_ = mix(_e300, (mix(((_e310 * 0.55f) + vec3<f32>(0.03f, 0.03f, 0.03f)), ((_e316 * 0.18f) + vec3<f32>(0.006f, 0.006f, 0.006f)), vec3(sqrt(_e299))) + _e322), vec3(_e305));
}
let _e327 = phi_5053_;
let _e328 = max(_e303, 0f);
phi_5054_ = _e327;
if (_e328 > 0f) {
let _e332 = given.uKind[1i];
let _e337 = given.uKind[0i];
let _e344 = (*night);
let _e348 = (*night);
phi_5054_ = mix(_e327, mix(mix((mix(vec3<f32>(1f, 0.98f, 0.95f), _e332, vec3<f32>(0.16f, 0.16f, 0.16f)) * 1.75f), (mix(vec3<f32>(1f, 1f, 1f), _e337, vec3<f32>(0.4f, 0.4f, 0.4f)) * 1.35f), vec3((_e299 * (2f - _e299)))), ((_e348 + vec3<f32>(0.02f, 0.02f, 0.02f)) * 1.15f), vec3(clamp((dot(_e344, vec3<f32>(0.4f, 0.4f, 0.4f)) * 1.6f), 0f, 1f))), vec3(_e328));
}
let _e356 = phi_5054_;
return _e356;
}
fn glHorizon_f() -> vec3<f32> {
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
let _e296 = given.uKind[1i];
param_7 = _e296;
let _e297 = glDeep_f((&param_7));
param_8 = vec3<f32>(0f, 0.02f, 1f);
param_9 = (_e297 * 0.035f);
let _e299 = glSky_f((&param_8), (&param_9));
return _e299;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e297 = (*p_2);
let _e298 = floor(_e297);
let _e299 = (*p_2);
let _e300 = fract(_e299);
f = ((_e300 * _e300) * (vec2<f32>(3f, 3f) - (_e300 * 2f)));
param_10 = _e298;
let _e305 = hash21_f((&param_10));
param_11 = (_e298 + vec2<f32>(1f, 0f));
let _e307 = hash21_f((&param_11));
let _e309 = f[0u];
param_12 = (_e298 + vec2<f32>(0f, 1f));
let _e312 = hash21_f((&param_12));
param_13 = (_e298 + vec2<f32>(1f, 1f));
let _e314 = hash21_f((&param_13));
let _e315 = f[0u];
let _e318 = f[1u];
return mix(mix(_e305, _e307, _e309), mix(_e312, _e314, _e315), _e318);
}
fn glMisty_f(col: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, top: ptr<function, f32>, drift: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_14: vec2<f32>;
var param_15: vec3<f32>;
var phi_5057_: f32;
let _e299 = (*top);
let _e300 = (2.2f / _e299);
let _e302 = (*rd_1)[1u];
let _e303 = (*t);
let _e306 = (*ro)[1u];
let _e308 = max((_e302 * _e303), -(_e306));
if (abs(_e308) < 0.02f) {
let _e311 = (*t);
phi_5057_ = _e311;
} else {
let _e312 = (*t);
phi_5057_ = ((_e312 * (1f - exp((-(_e308) * _e300)))) / (_e308 * _e300));
}
let _e321 = phi_5057_;
let _e323 = given.uVar;
let _e326 = (*ro)[1u];
let _e332 = (*ro);
let _e334 = (*rd_1);
let _e336 = (*t);
let _e339 = (*drift);
param_14 = (((_e332.xz + (_e334.xz * _e336)) + _e339) * 0.35f);
let _e342 = noise_f((&param_14));
let _e345 = (*t);
let _e351 = given.uKind[1i];
param_15 = _e351;
let _e352 = glDeep_f((&param_15));
let _e355 = glHorizon_f();
let _e359 = given.uOwn[3i];
let _e366 = (*col);
let _e372 = given.uOwn[7i];
return mix(_e366, mix(((_e352 * 0.3f) + vec3<f32>(0.03f, 0.03f, 0.03f)), (_e355 * 1.1f), vec3(max(max(_e359, 0f), max(-(_e359), 0f)))), vec3(((1f - exp(-(((((0.55f + (0.5f * _e323)) * exp((-(_e326) * _e300))) * _e321) * mix(1f, (0.25f + (1.5f * _e342)), smoothstep(30f, 8f, _e345)))))) * -(_e372))));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e292 = (*k);
(*k) = clamp(_e292, 0f, 4f);
let _e294 = (*k);
let _e296 = i32(floor(_e294));
let _e299 = given.uKind[_e296];
let _e304 = given.uKind[min((_e296 + 1i), 4i)];
let _e305 = (*k);
return mix(_e299, _e304, vec3(fract(_e305)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_355_: bool;
var phi_362_: bool;
var phi_369_: bool;
let _e293 = (*uv)[0u];
let _e294 = (_e293 < 0f);
phi_355_ = _e294;
if !(_e294) {
let _e296 = (*uv)[0u];
phi_355_ = (_e296 > 1f);
}
let _e299 = phi_355_;
phi_362_ = _e299;
if !(_e299) {
let _e302 = (*uv)[1u];
phi_362_ = (_e302 < 0f);
}
let _e305 = phi_362_;
phi_369_ = _e305;
if !(_e305) {
let _e308 = (*uv)[1u];
phi_369_ = (_e308 > 1f);
}
let _e311 = phi_369_;
if _e311 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e312 = (*uv);
let _e313 = textureSample(uMapT, uMapS, _e312);
return _e313;
}
fn glSun_f(rd_2: ptr<function, vec3<f32>>, low: ptr<function, f32>) -> vec3<f32> {
var s: vec2<f32>;
var id: vec2<f32>;
var pc: vec4<f32>;
var param_16: vec2<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var phi_5026_: f32;
var phi_5027_: f32;
var phi_5028_: f32;
var phi_5035_: vec3<f32>;
var phi_5031_: vec3<f32>;
var phi_5030_: f32;
var phi_5052_: vec3<f32>;
var phi_5047_: vec3<f32>;
var phi_5039_: f32;
var phi_5037_: f32;
var phi_5051_: vec3<f32>;
var phi_5046_: vec3<f32>;
var phi_5038_: f32;
var phi_5036_: f32;
var phi_5033_: vec3<f32>;
let _e304 = (*rd_2)[0u];
let _e306 = (*rd_2)[1u];
let _e311 = given.uOwn[0i];
let _e315 = given.uOwn[1i];
let _e320 = given.uOwn[2i];
let _e324 = given.uOwn[3i];
let _e330 = given.uOwn[4i];
let _e334 = given.uOwn[5i];
let _e339 = given.uOwn[6i];
let _e343 = given.uOwn[7i];
let _e349 = clamp((4f * max(max(max(abs(_e311), abs(_e315)), max(abs(_e320), abs(_e324))), max(max(abs(_e330), abs(_e334)), max(abs(_e339), abs(_e343))))), 0f, 1f);
let _e350 = (_e349 > 0f);
if _e350 {
let _e352 = (*rd_2)[2u];
phi_5026_ = max(_e352, 0.05f);
} else {
let _e355 = (*rd_2)[2u];
phi_5026_ = _e355;
}
let _e357 = phi_5026_;
s = (vec2<f32>(_e304, (_e306 - 0.075f)) / vec2(_e357));
let _e360 = (*low);
let _e362 = (0.2f + (0.018f * _e360));
let _e364 = max(-(_e339), 0f);
phi_5027_ = _e362;
if (_e339 > 0f) {
phi_5027_ = (_e362 * (1f + (1.1f * _e339)));
}
let _e370 = phi_5027_;
let _e371 = (_e364 > 0f);
phi_5028_ = _e370;
if _e371 {
let _e373 = s;
s = (_e373 - (vec2<f32>(-0.13f, 0.26f) * _e364));
let _e375 = (*low);
phi_5028_ = mix(_e370, (0.062f + (0.006f * _e375)), _e364);
}
let _e380 = phi_5028_;
let _e381 = s;
let _e382 = length(_e381);
let _e385 = (*rd_2)[1u];
let _e387 = (smoothstep(_e380, (_e380 - 0.004f), _e382) * step(0f, _e385));
let _e389 = s[1u];
let _e392 = ((_e389 + _e380) / (2f * _e380));
let _e395 = ((_e381 / vec2(_e380)) * 9f);
let _e397 = (floor(_e395) + vec2<f32>(0.5f, 0.5f));
id = _e397;
let _e399 = id[0u];
let _e403 = id[1u];
param_16 = vec2<f32>(((_e399 * 0.055555556f) + 0.5f), (0.5f - (_e403 * 0.055555556f)));
let _e407 = piece_f((&param_16));
pc = _e407;
let _e409 = pc[3u];
let _e413 = (0.23f * sqrt(clamp((_e409 * 1.3f), 0f, 1f)));
let _e423 = (smoothstep((_e413 + 0.33f), (_e413 + 0.21000001f), length((_e395 - _e397))) * step(length((_e397 * vec2<f32>(0.11111111f, 0.11111111f))), 0.97f));
let _e428 = _e407.xyz;
let _e429 = pc[3u];
param_17 = (_e428 / vec3(max(_e429, 0.02f)));
let _e433 = glDeep_f((&param_17));
let _e435 = pc[3u];
let _e439 = mix(mix(vec3<f32>(1f, 0.03f, 0.3f), vec3<f32>(1f, 0.6f, 0.08f), vec3(clamp((_e392 * 1.1f), 0f, 1f))), (_e433 * 1.5f), vec3(clamp((_e435 * 1.5f), 0f, 1f)));
phi_5051_ = vec3<f32>(0.5f, 0.05f, 0.3f);
phi_5046_ = vec3<f32>(1f, 0.2f, 0.3f);
phi_5038_ = _e423;
phi_5036_ = _e387;
phi_5033_ = _e439;
if _e350 {
let _e442 = given.uKind[4i];
param_18 = _e442;
let _e443 = glDeep_f((&param_18));
let _e446 = given.uKind[3i];
param_19 = _e446;
let _e447 = glDeep_f((&param_19));
let _e452 = pc[3u];
param_20 = (_e428 / vec3(max(_e452, 0.02f)));
let _e456 = glDeep_f((&param_20));
let _e458 = pc[3u];
let _e464 = vec3(_e349);
let _e465 = mix(_e439, mix((mix(_e443, _e447, vec3(clamp(_e392, 0f, 1f))) * 1.1f), (_e456 * 1.2f), vec3((0.6f * clamp((_e458 * 1.5f), 0f, 1f)))), _e464);
param_21 = _e442;
let _e466 = glDeep_f((&param_21));
let _e467 = mix(vec3<f32>(1f, 0.2f, 0.3f), _e466, _e464);
let _e470 = given.uKind[1i];
param_22 = _e470;
let _e471 = glDeep_f((&param_22));
let _e473 = mix(vec3<f32>(0.5f, 0.05f, 0.3f), (_e471 * 0.8f), _e464);
phi_5035_ = _e465;
phi_5031_ = _e467;
phi_5030_ = _e423;
if _e371 {
let _e474 = s;
phi_5035_ = mix(_e465, (mix(vec3<f32>(1f, 1f, 1f), _e446, vec3<f32>(0.3f, 0.3f, 0.3f)) * 1.6f), vec3(_e364));
phi_5031_ = (_e467 * (1f - (0.65f * _e364)));
phi_5030_ = mix(_e423, (smoothstep(-0.08f, 0.08f, ((length((_e474 - (vec2<f32>(0.5f, 0.28f) * _e380))) / _e380) - 0.96f)) + 0.03f), _e364);
}
let _e491 = phi_5035_;
let _e493 = phi_5031_;
let _e495 = phi_5030_;
let _e496 = max(_e324, 0f);
phi_5052_ = _e473;
phi_5047_ = _e493;
phi_5039_ = _e495;
phi_5037_ = _e387;
if (_e496 > 0f) {
let _e498 = (*rd_2)[1u];
let _e505 = (1f - _e496);
phi_5052_ = (_e473 * _e505);
phi_5047_ = (_e493 * _e505);
phi_5039_ = mix(_e495, (0.25f + (0.75f * _e495)), _e496);
phi_5037_ = (_e387 * select(1f, 0f, (_e498 < 0f)));
}
let _e509 = phi_5052_;
let _e511 = phi_5047_;
let _e513 = phi_5039_;
let _e515 = phi_5037_;
phi_5051_ = _e509;
phi_5046_ = _e511;
phi_5038_ = _e513;
phi_5036_ = _e515;
phi_5033_ = _e491;
}
let _e517 = phi_5051_;
let _e519 = phi_5046_;
let _e521 = phi_5038_;
let _e523 = phi_5036_;
let _e525 = phi_5033_;
let _e528 = (*low);
let _e532 = (*low);
let _e537 = max((_e382 - _e380), 0f);
let _e546 = (*rd_2)[1u];
let _e547 = abs(_e546);
let _e553 = s[0u];
let _e554 = abs(_e553);
return (((((_e525 * _e523) * _e521) * (0.75f + (0.5f * _e528))) + (((_e519 * (0.1f + (0.2f * _e532))) * exp((_e537 * -16f))) * (1f - _e523))) + (((_e517 * 0.12f) * exp((_e547 * -30f))) * exp((_e554 * -1.8f))));
}
fn glStep_f(h_1: ptr<function, f32>, s_1: ptr<function, f32>) -> f32 {
let _e293 = (*h_1);
let _e294 = (*s_1);
let _e295 = (_e293 / _e294);
let _e296 = floor(_e295);
let _e300 = (*s_1);
return ((_e296 + smoothstep(0.6f, 1f, (_e295 - _e296))) * _e300);
}
fn glCrest_f(w: ptr<function, f32>) -> f32 {
let _e292 = (*w);
let _e293 = fract(_e292);
let _e297 = min((_e293 * 1.4285715f), ((1f - _e293) * 3.3333333f));
return (_e297 * _e297);
}
fn glPiece_f(x: ptr<function, vec2<f32>>) -> vec4<f32> {
var uv_1: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var phi_5129_: vec4<f32>;
let _e297 = given.uLoop;
let _e299 = (*x)[1u];
let _e305 = (*x)[0u];
let _e308 = vec2<f32>(fract((_e297 + ((_e299 - 5f) * 0.022727273f))), ((_e305 * 0.0625f) + 0.5f));
uv_1 = _e308;
param_23 = _e308;
let _e309 = piece_f((&param_23));
let _e311 = uv_1[0u];
let _e313 = uv_1[0u];
let _e315 = max(smoothstep(0.03f, 0f, _e311), smoothstep(0.97f, 1f, _e313));
phi_5129_ = _e309;
if (_e315 > 0f) {
let _e318 = uv_1[1u];
param_24 = vec2<f32>(0.01f, _e318);
let _e320 = piece_f((&param_24));
let _e321 = uv_1[1u];
param_25 = vec2<f32>(0.99f, _e321);
let _e323 = piece_f((&param_25));
phi_5129_ = mix(_e309, ((_e320 + _e323) * 0.5f), vec4(_e315));
}
let _e329 = phi_5129_;
return _e329;
}
fn glTile_f(p_3: ptr<function, vec2<f32>>, period: ptr<function, f32>) -> f32 {
var i: vec2<f32>;
var f_1: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e299 = (*p_3);
i = floor(_e299);
let _e301 = (*p_3);
let _e302 = fract(_e301);
f_1 = ((_e302 * _e302) * (vec2<f32>(3f, 3f) - (_e302 * 2f)));
let _e308 = i[1u];
let _e309 = (*period);
let _e313 = (_e308 - (floor((_e308 / _e309)) * _e309));
let _e314 = i[1u];
let _e315 = (_e314 + 1f);
let _e316 = (*period);
let _e320 = (_e315 - (floor((_e315 / _e316)) * _e316));
let _e322 = i[0u];
param_26 = vec2<f32>(_e322, _e313);
let _e324 = hash21_f((&param_26));
let _e325 = i[0u];
param_27 = vec2<f32>((_e325 + 1f), _e313);
let _e328 = hash21_f((&param_27));
let _e330 = f_1[0u];
let _e332 = i[0u];
param_28 = vec2<f32>(_e332, _e320);
let _e334 = hash21_f((&param_28));
let _e335 = i[0u];
param_29 = vec2<f32>((_e335 + 1f), _e320);
let _e338 = hash21_f((&param_29));
let _e339 = f_1[0u];
let _e342 = f_1[1u];
return mix(mix(_e324, _e328, _e330), mix(_e334, _e338, _e339), _e342);
}
fn glLand_f(x_1: ptr<function, vec2<f32>>) -> f32 {
var param_30: vec2<f32>;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var phi_5130_: f32;
var phi_5131_: f32;
var phi_5132_: f32;
var phi_5133_: f32;
var phi_5134_: f32;
var phi_5135_: f32;
let _e307 = given.uLoop;
let _e310 = (*x_1)[1u];
let _e312 = (((_e307 * 44f) + _e310) - 5f);
let _e314 = (*x_1)[0u];
param_30 = vec2<f32>((_e314 * 0.5f), (_e312 * 0.5f));
param_31 = 22f;
let _e318 = glTile_f((&param_30), (&param_31));
let _e320 = (*x_1)[0u];
param_32 = vec2<f32>(((_e320 * 1.25f) + 3f), (_e312 * 1.25f));
param_33 = 55f;
let _e325 = glTile_f((&param_32), (&param_33));
let _e327 = ((_e318 * 0.7f) + (0.3f * _e325));
let _e328 = (*x_1);
param_34 = _e328;
let _e329 = glPiece_f((&param_34));
let _e338 = (((_e329.w * (1.3f + (1.6f * _e329.w))) * (0.45f + (0.9f * _e327))) + (0.22f * _e327));
let _e341 = given.uOwn[1i];
phi_5130_ = _e338;
if (_e341 > 0f) {
phi_5130_ = (_e338 * (1f - (0.62f * _e341)));
}
let _e347 = phi_5130_;
phi_5131_ = _e347;
if (_e341 < 0f) {
let _e349 = (*x_1)[0u];
param_35 = vec2<f32>(((_e349 * 0.75f) + 5f), (_e312 * 0.75f));
param_36 = 33f;
let _e354 = glTile_f((&param_35), (&param_36));
phi_5131_ = mix(_e347, (((((((0.7f + (3f * _e329.w)) * _e354) * _e354) * _e354) * (0.7f + (0.6f * _e327))) * 1.5f) + (0.1f * _e327)), -(_e341));
}
let _e369 = phi_5131_;
let _e372 = given.uOwn[0i];
phi_5132_ = _e369;
if (_e372 < 0f) {
let _e375 = (*x_1)[0u];
let _e378 = (*x_1)[0u];
param_37 = vec2<f32>((_e378 * 0.25f), (_e312 * 0.25f));
param_38 = 11f;
let _e382 = glTile_f((&param_37), (&param_38));
param_39 = (((_e312 * 0.20454545f) + (_e375 * 0.17f)) + (1.2f * _e382));
let _e387 = glCrest_f((&param_39));
phi_5132_ = mix(_e369, (((0.35f + (2.2f * _e329.w)) * _e387) + (0.5f * _e329.w)), -(_e372));
}
let _e394 = phi_5132_;
let _e397 = given.uOwn[7i];
phi_5133_ = _e394;
if (_e397 > 0f) {
let _e399 = (*x_1)[0u];
param_40 = vec2<f32>(((_e399 * 0.25f) + 2f), (_e312 * 0.25f));
param_41 = 11f;
let _e404 = glTile_f((&param_40), (&param_41));
phi_5133_ = (_e394 + ((_e397 * 1.15f) * smoothstep(0.35f, 0.95f, ((_e404 * 0.75f) + (0.25f * _e327)))));
}
let _e413 = phi_5133_;
phi_5134_ = _e413;
if (_e372 > 0f) {
param_42 = _e413;
param_43 = 0.4f;
let _e415 = glStep_f((&param_42), (&param_43));
phi_5134_ = mix(_e413, _e415, _e372);
}
let _e418 = phi_5134_;
let _e421 = given.uOwn[5i];
phi_5135_ = _e418;
if (_e421 < 0f) {
let _e424 = (*x_1);
let _e425 = (*x_1);
let _e426 = dot(_e424, _e425);
phi_5135_ = (_e418 * (1f + ((_e421 * 0.85f) * exp((_e426 * -0.14f)))));
}
let _e434 = phi_5135_;
return _e434;
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e292 = (*x_2);
let _e294 = (clamp(_e292, 0f, 1f) * 15f);
let _e296 = i32(floor(_e294));
let _e299 = given.uBands[_e296];
let _e304 = given.uBands[min((_e296 + 1i), 15i)];
return mix(_e299, _e304, fract(_e294));
}
fn glValley_f(x_3: ptr<function, vec2<f32>>) -> f32 {
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var phi_5017_: f32;
var phi_5016_: f32;
var phi_5018_: f32;
var phi_5020_: f32;
var phi_5024_: f32;
var phi_5025_: f32;
let _e304 = (*x_3)[0u];
let _e306 = (abs(_e304) * 0.11111111f);
param_44 = _e306;
let _e308 = band_f((&param_44));
let _e311 = given.uOwn[1i];
let _e312 = (_e311 > 0f);
phi_5017_ = _e306;
phi_5016_ = smoothstep(0.06f, 0.3f, _e306);
if _e312 {
let _e315 = (_e306 * (1f - (0.62f * _e311)));
phi_5017_ = _e315;
phi_5016_ = smoothstep(0.06f, 0.3f, _e315);
}
let _e318 = phi_5017_;
let _e320 = phi_5016_;
let _e321 = (*x_3)[0u];
let _e324 = (*x_3)[1u];
param_45 = vec2<f32>((_e321 * 0.3f), (_e324 * 0.2f));
let _e327 = noise_f((&param_45));
let _e329 = (*x_3)[0u];
let _e332 = (*x_3)[1u];
param_46 = vec2<f32>(((_e329 * 0.8f) + 4f), (_e332 * 0.7f));
let _e335 = noise_f((&param_46));
let _e337 = ((_e327 * 0.85f) + (0.15f * _e335));
let _e345 = ((((_e320 * ((0.2f + (2.8f * _e308)) + (0.5f * _e318))) * _e337) * _e337) * 1.5f);
phi_5018_ = _e345;
if _e312 {
phi_5018_ = (_e345 * (1f - (0.3f * _e311)));
}
let _e350 = phi_5018_;
phi_5020_ = _e350;
if (_e311 < 0f) {
let _e352 = (*x_3);
param_47 = ((_e352 * 0.55f) + vec2<f32>(7.3f, 7.3f));
let _e355 = noise_f((&param_47));
let _e364 = (*x_3);
param_48 = (_e364 * 1.7f);
let _e366 = noise_f((&param_48));
phi_5020_ = mix(_e350, ((((((smoothstep(0.03f, 0.16f, _e318) * (1.2f + (2.6f * _e308))) * 1.9f) * _e355) * _e355) * _e355) * (0.75f + (0.4f * _e366))), -(_e311));
}
let _e373 = phi_5020_;
let _e376 = given.uOwn[0i];
phi_5024_ = _e373;
if (_e376 < 0f) {
let _e378 = (*x_3)[1u];
let _e380 = (*x_3)[0u];
let _e383 = (*x_3);
param_49 = (_e383 * vec2<f32>(0.2f, 0.13f));
let _e385 = noise_f((&param_49));
let _e389 = given.uTime;
let _e391 = ((((_e378 * 0.2f) + (_e380 * 0.17f)) + (1.3f * _e385)) + (0.01f * _e389));
let _e396 = given.uBands[1i];
param_50 = _e391;
let _e400 = glCrest_f((&param_50));
let _e403 = (*x_3);
param_51 = ((_e403 * 0.4f) + vec2<f32>(9f, 9f));
let _e406 = noise_f((&param_51));
param_52 = ((_e391 * 2f) + (1.5f * _e406));
let _e409 = glCrest_f((&param_52));
phi_5024_ = mix(_e373, ((0.5f + (0.5f * _e320)) * ((((0.5f + (1.5f * mix(_e396, _e308, _e320))) * _e400) + (((0.14f * _e409) * _e308) * _e320)) + ((0.3f * _e318) * _e320))), -(_e376));
}
let _e421 = phi_5024_;
phi_5025_ = _e421;
if (_e376 > 0f) {
param_53 = _e421;
param_54 = 0.36f;
let _e423 = glStep_f((&param_53), (&param_54));
phi_5025_ = mix(_e421, _e423, _e376);
}
let _e426 = phi_5025_;
return _e426;
}
fn glHeight_f(x_4: ptr<function, vec2<f32>>, map: ptr<function, f32>) -> f32 {
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var phi_5058_: f32;
let _e295 = (*map);
if (_e295 < 0.5f) {
let _e297 = (*x_4);
param_55 = _e297;
let _e298 = glValley_f((&param_55));
phi_5058_ = _e298;
} else {
let _e299 = (*x_4);
param_56 = _e299;
let _e300 = glLand_f((&param_56));
phi_5058_ = _e300;
}
let _e302 = phi_5058_;
return _e302;
}
fn glSeaAt_f() -> f32 {
let _e292 = given.uVar;
let _e297 = given.uOwn[7i];
return mix(-0.5f, (0.2f + (0.25f * _e292)), max(_e297, 0f));
}
fn glWater_f(col_1: ptr<function, vec3<f32>>, ro_1: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, map_1: ptr<function, f32>) -> vec3<f32> {
var q_1: vec3<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var rip: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var rf: vec3<f32>;
var param_61: vec3<f32>;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var r_1: vec3<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var phi_1793_: bool;
var phi_5063_: i32;
var phi_5062_: f32;
var phi_5068_: f32;
var phi_5066_: vec3<f32>;
var phi_5070_: f32;
let _e316 = given.uOwn[7i];
let _e317 = (_e316 <= 0f);
phi_1793_ = _e317;
if !(_e317) {
let _e320 = (*rd_3)[1u];
phi_1793_ = (_e320 > -0.002f);
}
let _e323 = phi_1793_;
if _e323 {
let _e324 = (*col_1);
return _e324;
}
let _e325 = glSeaAt_f();
let _e327 = (*ro_1)[1u];
let _e330 = (*rd_3)[1u];
let _e331 = ((_e325 - _e327) / _e330);
let _e332 = (*t_1);
let _e334 = (*t_1);
if ((_e331 >= _e332) && (_e334 < 59f)) {
let _e337 = (*col_1);
return _e337;
}
let _e338 = (*ro_1);
let _e339 = (*rd_3);
let _e341 = (_e338 + (_e339 * _e331));
q_1 = _e341;
let _e342 = _e341.xz;
param_57 = _e342;
let _e343 = (*map_1);
param_58 = _e343;
let _e344 = glHeight_f((&param_57), (&param_58));
let _e352 = given.uTime;
param_59 = ((_e342 * vec2<f32>(3f, 7f)) + vec2<f32>(0f, (_e352 * 0.35f)));
let _e356 = noise_f((&param_59));
param_60 = ((_e342 * vec2<f32>(2.3f, 6f)) - vec2<f32>((_e352 * 0.25f), 9f));
let _e362 = noise_f((&param_60));
let _e369 = given.uLow;
rip = ((vec2<f32>((_e356 - 0.5f), (_e362 - 0.5f)) * (0.012f + (0.05f * exp((_e331 * -0.07f))))) * (0.6f + (0.7f * _e369)));
let _e373 = (*rd_3);
let _e375 = rip[0u];
let _e377 = rip[1u];
rf = reflect(_e373, normalize(vec3<f32>(_e375, 1f, _e377)));
let _e382 = rf[1u];
rf[1u] = max(_e382, 0.01f);
let _e384 = rf;
param_61 = _e384;
param_62 = _e369;
let _e385 = glSun_f((&param_61), (&param_62));
let _e386 = rf;
param_63 = _e386;
param_64 = _e385;
let _e387 = glSky_f((&param_63), (&param_64));
let _e388 = glHorizon_f();
phi_5063_ = 0i;
phi_5062_ = 0.12f;
loop {
let _e390 = phi_5063_;
let _e392 = phi_5062_;
let _e393 = rf;
let _e395 = (_e341 + (_e393 * _e392));
r_1 = _e395;
let _e397 = r_1[1u];
param_65 = _e395.xz;
let _e399 = (*map_1);
param_66 = _e399;
let _e400 = glHeight_f((&param_65), (&param_66));
let _e401 = (_e397 - _e400);
if (_e401 < 0f) {
let _e406 = r_1[1u];
param_67 = (clamp((_e406 * 0.4f), 0f, 1f) * 3f);
let _e410 = kindColour_f((&param_67));
param_68 = _e410;
let _e411 = glDeep_f((&param_68));
let _e414 = given.uOwn[3i];
phi_5068_ = exp((_e392 * -0.05f));
phi_5066_ = mix((_e411 * mix(0.2f, 0.5f, max(-(_e414), 0f))), vec3<f32>(0.75f, 0.74f, 0.72f), vec3(max(_e414, 0f)));
break;
}
continue;
continuing {
let _e427 = (_e390 + 1i);
phi_5063_ = _e427;
phi_5062_ = (_e392 + max((_e401 * 0.7f), (0.06f + (0.2f * _e392))));
phi_5068_ = 0f;
phi_5066_ = _e388;
break if !((_e427 < 10i));
}
}
let _e431 = phi_5068_;
let _e433 = phi_5066_;
let _e436 = (*rd_3)[1u];
let _e445 = given.uKind[0i];
param_69 = _e445;
let _e446 = glDeep_f((&param_69));
let _e449 = given.uOwn[3i];
let _e453 = (*col_1);
let _e458 = (*map_1);
if (_e458 < 0.5f) {
let _e461 = q_1[2u];
let _e463 = (*ro_1)[2u];
let _e467 = given.uHits;
phi_5070_ = ((((_e461 - _e463) - 2f) - (8f * _e467)) * 0.25f);
} else {
let _e474 = given.uHits;
phi_5070_ = ((length((_e342 - vec2<f32>(0f, 5f))) - (22f * (1f - _e474))) * 0.5f);
}
let _e480 = phi_5070_;
let _e483 = given.uKind[4i];
param_70 = _e483;
let _e484 = glDeep_f((&param_70));
let _e487 = given.uHits;
let _e495 = (*col_1);
let _e496 = glHorizon_f();
return mix(_e495, mix(_e496, (mix(((_e446 * mix(0.1f, 0.5f, max(_e449, 0f))) + (_e453 * 0.15f)), mix(_e387, _e433, vec3(_e431)), vec3((0.25f + (0.75f * pow((1f - clamp(-(_e436), 0f, 1f)), 3f))))) + (((_e484 * 0.3f) * sqrt(_e487)) * exp((-(_e480) * _e480)))), vec3(exp(((-(_e331) * _e331) * 0.0007f)))), vec3((smoothstep(0f, 0.1f, (_e325 - _e344)) * clamp((_e316 * 3f), 0f, 1f))));
}
fn glBody_f(was: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, h_2: ptr<function, f32>, lines: ptr<function, f32>, lit: ptr<function, f32>, hue: ptr<function, vec3<f32>>, loud: ptr<function, f32>, wave: ptr<function, f32>, x_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: vec2<f32>;
var phi_5055_: vec3<f32>;
var phi_5056_: vec3<f32>;
let _e305 = (*n);
let _e308 = (*lit);
let _e309 = (clamp(dot(_e305, vec3<f32>(-0.6217433f, 0.5014059f, 0.6016871f)), 0f, 1f) * _e308);
let _e310 = (*was);
let _e313 = given.uOwn[3i];
let _e315 = max(-(_e313), 0f);
phi_5055_ = _e310;
if (_e315 > 0f) {
let _e317 = (*x_5);
param_71 = (_e317 * 9f);
let _e319 = noise_f((&param_71));
let _e321 = (*x_5);
param_72 = (_e321 * 31f);
let _e323 = noise_f((&param_72));
let _e325 = (_e319 + _e323);
let _e327 = (*h_2);
let _e333 = (*n)[1u];
param_73 = (clamp((((_e327 * 0.42f) + (0.12f * ((0.5f * _e325) - 0.5f))) + (0.3f * (_e333 - 0.75f))), 0f, 1f) * 3f);
let _e339 = kindColour_f((&param_73));
let _e341 = (*hue);
let _e342 = (*loud);
let _e348 = (mix((_e339 * _e339), _e341, vec3((0.45f * _e342))) * (0.82f + (_e325 * 0.18f)));
let _e349 = (*n)[1u];
let _e355 = given.uKind[1i];
let _e362 = given.uKind[4i];
let _e367 = (*lines);
let _e371 = (*was);
param_74 = _e362;
let _e373 = glDeep_f((&param_74));
let _e374 = (*wave);
let _e376 = (*lines);
phi_5055_ = mix(_e310, (((((_e348 * (0.05f + (0.09f * _e349))) * (_e355 + vec3<f32>(0.5f, 0.5f, 0.5f))) + (((_e348 * _e309) * 2.2f) * (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e362 * 0.6f)))) * (1f - (0.4f * _e367))) + ((_e371 * 0.05f) + ((_e373 * _e374) * (0.35f + (1.2f * _e376))))), vec3(_e315));
}
let _e385 = phi_5055_;
let _e386 = max(_e313, 0f);
phi_5056_ = _e385;
if (_e386 > 0f) {
let _e391 = (*x_5);
param_75 = (_e391 * 14f);
let _e393 = noise_f((&param_75));
let _e397 = (*hue);
let _e399 = (*hue)[0u];
let _e401 = (*hue)[1u];
let _e403 = (*hue)[2u];
let _e413 = (*loud);
let _e418 = (*hue);
let _e421 = (*lines);
let _e422 = (*loud);
let _e431 = given.uKind[4i];
let _e434 = (*wave);
let _e435 = (*lines);
phi_5056_ = mix(_e385, mix(mix((((vec3<f32>(1f, 0.975f, 0.94f) * (0.6f + (1.25f * _e309))) * (0.97f + (0.05f * _e393))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (sqrt(((_e397 / vec3((max(_e399, max(_e401, _e403)) + 0.02f))) + vec3<f32>(0.02f, 0.02f, 0.02f))) * 0.75f)), vec3((0.5f * _e413)))), ((_e418 * 0.16f) + vec3<f32>(0.015f, 0.015f, 0.015f)), vec3(clamp((_e421 * (1.35f + (0.4f * _e422))), 0f, 1f))), ((_e431 * _e431) * 0.8f), vec3((clamp((_e434 * (0.9f + _e435)), 0f, 1f) * 0.85f))), vec3(_e386));
}
let _e445 = phi_5056_;
return _e445;
}
fn glShade_f(q_2: ptr<function, vec3<f32>>, map_2: ptr<function, f32>) -> f32 {
var r_2: vec3<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var phi_5061_: i32;
var phi_5060_: f32;
var phi_5059_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5061_ = 0i;
phi_5060_ = 1f;
phi_5059_ = 0.12f;
loop {
let _e297 = phi_5061_;
let _e299 = phi_5060_;
let _e301 = phi_5059_;
let _e302 = (*q_2);
let _e304 = (_e302 + (vec3<f32>(-0.6217433f, 0.5014059f, 0.6016871f) * _e301));
r_2 = _e304;
let _e306 = r_2[1u];
param_76 = _e304.xz;
let _e308 = (*map_2);
param_77 = _e308;
let _e309 = glHeight_f((&param_76), (&param_77));
let _e316 = min(_e299, clamp((0.5f + ((_e306 - _e309) / ((0.16f * _e301) + 0.02f))), 0f, 1f));
local = _e316;
local_1 = _e316;
local_2 = _e316;
continue;
continuing {
let _e318 = (_e297 + 1i);
phi_5061_ = _e318;
phi_5060_ = _e316;
phi_5059_ = (_e301 * 1.7f);
break if !((_e318 < 7i));
}
}
let _e322 = local;
let _e324 = local_1;
let _e327 = local_2;
return ((_e322 * _e324) * (3f - (2f * _e327)));
}
fn glLine_f(g: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e293 = (*g);
let _e297 = abs((fract((_e293 - 0.5f)) - 0.5f));
let _e298 = (*w_1);
let _e302 = (*w_1);
return (((1f - smoothstep(0.02f, (0.02f + _e298), _e297)) * clamp((0.1f / _e302), 0f, 1f)) + (0.16f * exp(((-(_e297) * _e297) * 260f))));
}
fn glDots_f(g_1: ptr<function, vec2<f32>>, w_2: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
let _e294 = (*g_1);
let _e301 = (*w_2)[0u];
let _e303 = (*w_2)[1u];
let _e305 = (max(_e301, _e303) + 0.02f);
let _e307 = (*r_3);
let _e309 = (*r_3);
let _e312 = (*r_3);
let _e317 = (*r_3);
let _e319 = (*r_3);
return mix((smoothstep((_e307 + _e305), (_e309 - _e305), length(abs((fract((_e294 - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))))) * min(1f, ((2f * _e312) / _e305))), ((3.1f * _e317) * _e319), smoothstep(0.25f, 0.8f, _e305));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_78: vec2<f32>;
var param_79: vec2<f32>;
let _e294 = (*p_4);
param_78 = _e294;
let _e295 = hash21_f((&param_78));
let _e296 = (*p_4);
param_79 = ((_e296 + vec2(_e295)) + vec2<f32>(17.3f, 17.3f));
let _e300 = hash21_f((&param_79));
return vec2<f32>(_e295, _e300);
}
fn glStars_f(p_5: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> f32 {
var h_3: vec2<f32>;
var param_80: vec2<f32>;
let _e295 = (*p_5);
let _e296 = (*n_1);
let _e297 = (_e295 * _e296);
param_80 = floor(_e297);
let _e301 = hash22_f((&param_80));
h_3 = _e301;
let _e303 = h_3[0u];
let _e313 = given.uTime;
let _e315 = h_3[1u];
let _e319 = h_3[1u];
return (((pow(_e303, 14f) * smoothstep(0.08f, 0f, length(((fract(_e297) - vec2<f32>(0.5f, 0.5f)) - ((_e301 - vec2<f32>(0.5f, 0.5f)) * 0.7f))))) * 3f) * (0.7f + (0.3f * sin(((_e313 * (0.8f + (2f * _e315))) + (_e319 * 40f))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e292 = (*a);
let _e293 = cos(_e292);
let _e294 = (*a);
let _e295 = sin(_e294);
return mat2x2<f32>(vec2<f32>(_e293, -(_e295)), vec2<f32>(_e295, _e293));
}
fn glMap_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var rd_4: vec3<f32>;
var param_81: f32;
var q_3: vec3<f32>;
var param_82: vec2<f32>;
var m: vec3<f32>;
var param_83: vec2<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var q_4: vec3<f32>;
var param_92: vec2<f32>;
var grad: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var pc_1: vec4<f32>;
var param_95: vec2<f32>;
var param_96: vec3<f32>;
var gg: vec2<f32>;
var gw: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var phi_5137_: i32;
var phi_5136_: f32;
var phi_5142_: f32;
var phi_5144_: f32;
var phi_5141_: f32;
var phi_5138_: f32;
var phi_5146_: i32;
var phi_5143_: f32;
var phi_5140_: f32;
var phi_5189_: f32;
var phi_5155_: f32;
var phi_5154_: f32;
var phi_5181_: vec3<f32>;
var phi_5153_: f32;
var phi_5180_: vec3<f32>;
var phi_5152_: f32;
var phi_5158_: f32;
var phi_5157_: f32;
var phi_5165_: f32;
var phi_5162_: f32;
var phi_5164_: f32;
var phi_5161_: f32;
var phi_5159_: vec3<f32>;
var phi_5166_: vec3<f32>;
var phi_5186_: vec3<f32>;
var phi_5188_: vec3<f32>;
var local_3: f32;
ro_2 = vec3<f32>(0f, 5.2f, 0f);
let _e347 = (*p_6)[0u];
let _e349 = (*p_6)[1u];
rd_4 = normalize(vec3<f32>(_e347, _e349, 0.95f));
let _e354 = given.uOwn[5i];
if (_e354 > 0f) {
let _e357 = ro_2;
ro_2 = (_e357 + (vec3<f32>(0f, 2.8f, 3f) * _e354));
}
if (_e354 < 0f) {
let _e362 = ro_2[1u];
ro_2[1u] = (_e362 + (3.4f * _e354));
}
let _e372 = given.uOwn[6i];
let _e373 = abs(_e372);
let _e375 = abs(_e354);
param_81 = ((-0.52f - (0.8f * max(_e354, 0f))) + max((0.44f * max(-(_e354), 0f)), ((0.3f * _e373) * (1f - _e375))));
let _e380 = rot_f((&param_81));
let _e381 = rd_4;
let _e383 = (_e380 * _e381.yz);
rd_4[1u] = _e383.x;
rd_4[2u] = _e383.y;
phi_5137_ = 0i;
phi_5136_ = 1.5f;
phi_5142_ = 1.5f;
loop {
let _e389 = phi_5137_;
let _e391 = phi_5136_;
let _e393 = phi_5142_;
let _e394 = ro_2;
let _e395 = rd_4;
let _e397 = (_e394 + (_e395 * _e391));
q_3 = _e397;
let _e399 = q_3[1u];
param_82 = _e397.xz;
let _e401 = glLand_f((&param_82));
let _e402 = (_e399 - _e401);
if (_e402 < (0.004f * _e391)) {
phi_5144_ = _e391;
phi_5141_ = _e393;
phi_5138_ = 1f;
break;
}
if (_e391 > 60f) {
phi_5144_ = _e391;
phi_5141_ = _e393;
phi_5138_ = 0f;
break;
}
let _e408 = given.uOwn[3i];
let _e414 = given.uOwn[0i];
let _e421 = (_e391 + max((_e402 * (0.4f + ((0.12f * max(-(_e408), 0f)) * max(_e414, 0f)))), (0.008f * _e391)));
continue;
continuing {
let _e422 = (_e389 + 1i);
phi_5137_ = _e422;
phi_5136_ = _e421;
phi_5142_ = _e391;
phi_5144_ = _e421;
phi_5141_ = _e391;
phi_5138_ = 0f;
break if !((_e422 < 56i));
}
}
let _e426 = phi_5144_;
let _e428 = phi_5141_;
let _e430 = phi_5138_;
let _e433 = given.uOwn[0i];
let _e437 = given.uOwn[1i];
let _e442 = given.uOwn[2i];
let _e446 = given.uOwn[3i];
let _e452 = given.uOwn[4i];
let _e457 = given.uOwn[7i];
let _e463 = clamp((4f * max(max(max(abs(_e433), abs(_e437)), max(abs(_e442), abs(_e446))), max(max(abs(_e452), _e375), max(_e373, abs(_e457))))), 0f, 1f);
let _e464 = (_e463 > 0f);
phi_5180_ = vec3<f32>(0f, 0f, 0f);
phi_5152_ = _e426;
if _e464 {
phi_5154_ = _e426;
if (_e430 > 0.5f) {
phi_5146_ = 0i;
phi_5143_ = _e426;
phi_5140_ = _e428;
loop {
let _e467 = phi_5146_;
let _e469 = phi_5143_;
let _e471 = phi_5140_;
let _e473 = (0.5f * (_e471 + _e469));
let _e474 = ro_2;
let _e475 = rd_4;
let _e477 = (_e474 + (_e475 * _e473));
m = _e477;
let _e479 = m[1u];
param_83 = _e477.xz;
let _e481 = glLand_f((&param_83));
if ((_e479 - _e481) < 0f) {
phi_5189_ = _e471;
phi_5155_ = _e473;
} else {
phi_5189_ = _e473;
phi_5155_ = _e469;
}
let _e485 = phi_5189_;
let _e487 = phi_5155_;
local_3 = _e487;
continue;
continuing {
let _e488 = (_e467 + 1i);
phi_5146_ = _e488;
phi_5143_ = _e487;
phi_5140_ = _e485;
break if !((_e488 < 9i));
}
}
let _e853 = local_3;
phi_5154_ = _e853;
}
let _e492 = phi_5154_;
phi_5181_ = vec3<f32>(0f, 0f, 0f);
phi_5153_ = _e492;
if (_e430 < 0.5f) {
let _e494 = rd_4;
param_84 = _e494;
let _e496 = given.uLow;
param_85 = _e496;
let _e497 = glSun_f((&param_84), (&param_85));
let _e498 = rd_4;
let _e500 = rd_4[2u];
param_86 = (_e498.xy / vec2(max(_e500, 0.1f)));
param_87 = 30f;
let _e504 = glStars_f((&param_86), (&param_87));
let _e506 = rd_4[1u];
let _e513 = rd_4;
param_88 = _e513;
param_89 = (_e497 + (((vec3<f32>(0.8f, 0.85f, 1f) * _e504) * smoothstep(0.02f, 0.2f, _e506)) * (1f - max(_e446, 0f))));
let _e514 = glSky_f((&param_88), (&param_89));
let _e516 = mix(vec3<f32>(0f, 0f, 0f), _e514, vec3(_e463));
if (_e457 == 0f) {
return _e516;
}
phi_5181_ = _e516;
phi_5153_ = 60f;
}
let _e519 = phi_5181_;
let _e521 = phi_5153_;
phi_5180_ = _e519;
phi_5152_ = _e521;
}
let _e523 = phi_5180_;
let _e525 = phi_5152_;
let _e526 = (_e463 == 0f);
let _e527 = (_e430 < 0.5f);
if (_e526 && _e527) {
let _e529 = rd_4;
let _e531 = rd_4[2u];
param_90 = (_e529.xy / vec2(max(_e531, 0.1f)));
param_91 = 30f;
let _e535 = glStars_f((&param_90), (&param_91));
let _e537 = rd_4[1u];
return ((vec3<f32>(0.8f, 0.85f, 1f) * _e535) * step(0f, _e537));
}
let _e540 = ro_2;
let _e541 = rd_4;
let _e543 = (_e540 + (_e541 * _e525));
q_4 = _e543;
let _e544 = _e543.xz;
param_92 = _e544;
let _e545 = glLand_f((&param_92));
let _e547 = (0.03f + (0.003f * _e525));
param_93 = (_e544 + vec2<f32>(_e547, 0f));
let _e550 = glLand_f((&param_93));
param_94 = (_e544 + vec2<f32>(0f, _e547));
let _e554 = glLand_f((&param_94));
let _e558 = (vec2<f32>((_e550 - _e545), (_e554 - _e545)) / vec2(_e547));
grad = _e558;
let _e560 = grad[0u];
let _e563 = grad[1u];
let _e566 = normalize(vec3<f32>(-(_e560), 1f, -(_e563)));
let _e569 = given.uRes[1u];
let _e571 = (_e525 / (_e569 * 0.95f));
let _e572 = rd_4;
let _e578 = exp2((_e452 * 1.2f));
let _e579 = (0.2f / _e578);
let _e580 = length(_e558);
let _e583 = ((((_e571 / max(abs(dot(_e572, _e566)), 0.15f)) * _e580) / _e579) + 0.0001f);
let _e594 = ((1f - smoothstep((0.25f * _e583), _e583, abs((fract(((_e545 / _e579) - 0.5f)) - 0.5f)))) * clamp((0.3f / _e583), 0f, 1f));
let _e607 = ((1f - smoothstep((0.1f * _e583), (0.4f * _e583), abs((fract(((_e545 / (0.8f / _e578)) - 0.5f)) - 0.5f)))) * clamp((1.2f / _e583), 0f, 1f));
param_95 = _e544;
let _e608 = glPiece_f((&param_95));
pc_1 = _e608;
let _e611 = pc_1[3u];
param_96 = (_e608.xyz / vec3(max(_e611, 0.02f)));
let _e615 = glDeep_f((&param_96));
phi_5158_ = _e607;
phi_5157_ = _e594;
if (_e433 > 0f) {
let _e620 = mix(1f, clamp(((_e580 * 1.2f) - 0.2f), 0f, 1f), _e433);
phi_5158_ = (_e607 * _e620);
phi_5157_ = (_e594 * _e620);
}
let _e624 = phi_5158_;
let _e626 = phi_5157_;
phi_5164_ = _e624;
phi_5161_ = _e626;
if (_e442 != 0f) {
let _e631 = (floor(((70.4f * _e578) + 0.5f)) * 0.022727273f);
let _e633 = q_4[0u];
let _e635 = given.uLoop;
let _e638 = q_4[2u];
let _e642 = (vec2<f32>(_e633, (((_e635 * 44f) + _e638) - 5f)) * _e631);
gg = _e642;
let _e644 = rd_4;
let _e650 = (vec2<f32>(1f, (1f / max(abs(dot(_e644, _e566)), 0.1f))) * (_e571 * _e631));
gw = _e650;
if (_e442 > 0f) {
let _e652 = pc_1[3u];
param_97 = _e642;
param_98 = _e650;
param_99 = (0.12f + (0.22f * clamp(_e652, 0f, 1f)));
let _e656 = glDots_f((&param_97), (&param_98), (&param_99));
phi_5165_ = (_e624 * (1f - _e442));
phi_5162_ = mix(_e626, (0.75f * _e656), _e442);
} else {
let _e662 = gw[1u];
let _e665 = gg[1u];
param_100 = _e665;
param_101 = (_e662 * 1.5f);
let _e666 = glLine_f((&param_100), (&param_101));
phi_5165_ = (_e624 * (1f + _e442));
phi_5162_ = mix(_e626, _e666, -(_e442));
}
let _e672 = phi_5165_;
let _e674 = phi_5162_;
phi_5164_ = _e672;
phi_5161_ = _e674;
}
let _e676 = phi_5164_;
let _e678 = phi_5161_;
if _e464 {
let _e681 = given.uKind[0i];
param_102 = _e681;
let _e682 = glDeep_f((&param_102));
phi_5159_ = mix(vec3<f32>(0.05f, 0.14f, 0.24f), (_e682 * 0.4f), vec3(_e463));
} else {
phi_5159_ = vec3<f32>(0.05f, 0.14f, 0.24f);
}
let _e687 = phi_5159_;
let _e688 = pc_1[3u];
let _e697 = pc_1[3u];
let _e703 = (mix(_e687, _e615, vec3(clamp((_e688 * 5f), 0f, 1f))) * (((0.3f + (1.5f * clamp((_e545 * 0.5f), 0f, 1f))) + (1.2f * _e697)) + (0.5f * max(_e442, 0f))));
let _e705 = (_e678 + (0.9f * _e676));
let _e707 = pc_1[3u];
let _e709 = pc_1[3u];
let _e718 = q_4[2u];
let _e723 = exp(-(pow(((_e718 - 5f) * 2.2f), 2f)));
let _e725 = pc_1[3u];
let _e732 = q_4[2u];
let _e744 = given.uHits;
let _e746 = given.uCue;
let _e747 = max(_e744, _e746);
let _e756 = exp(-(pow(((length((_e544 - vec2<f32>(0f, 5f))) - (22f * (1f - _e747))) * 0.8f), 2f)));
let _e762 = ((((_e703 * _e705) + ((((_e615 * _e707) * _e709) * 0.03f) * clamp((dot(_e566, vec3<f32>(-0.45584232f, 0.5698029f, -0.68376344f)) * 2f), 0f, 1f))) + ((((vec3<f32>(0.09f, 0.095f, 0.1f) + ((_e615 * 1.5f) * _e725)) * _e723) * ((0.04f + _e678) + _e676)) + (vec3<f32>(0.225f, 0.2375f, 0.25f) * exp(-(pow(((_e732 - 5f) * 14f), 2f)))))) + ((((vec3<f32>(0.3f, 0.255f, 0.24f) + _e703) * _e747) * _e756) * (0.15f + (1.6f * (_e678 + _e676)))));
if _e526 {
return (_e762 * exp((_e525 * -0.028f)));
}
let _e770 = max(max(_e446, 0f), max(-(_e446), 0f));
phi_5166_ = _e762;
if (_e770 > 0f) {
let _e772 = clamp(_e705, 0f, 1f);
let _e777 = q_4[2u];
param_103 = _e543;
param_104 = 1f;
let _e785 = glShade_f((&param_103), (&param_104));
let _e788 = given.uKind[0i];
param_105 = _e788;
let _e789 = glDeep_f((&param_105));
let _e790 = pc_1[3u];
let _e795 = pc_1[3u];
let _e799 = q_4[0u];
let _e801 = given.uLoop;
let _e803 = q_4[2u];
let _e805 = (((_e801 * 44f) + _e803) - 5f);
param_106 = _e762;
param_107 = _e566;
param_108 = _e545;
param_109 = _e772;
param_110 = _e785;
param_111 = mix(_e789, _e615, vec3(clamp((_e790 * 5f), 0f, 1f)));
param_112 = clamp((_e795 * 1.3f), 0f, 1f);
param_113 = (((_e747 * _e756) + ((0.5f * _e723) * _e772)) + (0.5f * exp(-(pow(((_e777 - 5f) * 14f), 2f)))));
param_114 = vec2<f32>(_e799, (_e805 - (floor((_e805 / 44f)) * 44f)));
let _e811 = glBody_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
phi_5166_ = _e811;
}
let _e813 = phi_5166_;
let _e814 = glHorizon_f();
phi_5186_ = mix((_e814 * _e463), _e813, vec3(mix(exp((_e525 * -0.028f)), exp(((-(_e525) * _e525) * 0.0012f)), _e770)));
if _e527 {
phi_5186_ = _e523;
}
let _e826 = phi_5186_;
param_115 = _e826;
let _e827 = ro_2;
param_116 = _e827;
let _e828 = rd_4;
param_117 = _e828;
param_118 = _e525;
param_119 = 1f;
let _e829 = glWater_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
if (_e457 < 0f) {
let _e832 = given.uTime;
param_120 = _e829;
let _e835 = ro_2;
param_121 = _e835;
let _e836 = rd_4;
param_122 = _e836;
param_123 = _e525;
param_124 = 1.1f;
param_125 = vec2<f32>((_e832 * 0.1f), 0f);
let _e837 = glMisty_f((&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
phi_5188_ = _e837;
} else {
phi_5188_ = _e829;
}
let _e839 = phi_5188_;
return _e839;
}
fn glFlight_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var rd_5: vec3<f32>;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var q_5: vec3<f32>;
var param_129: vec2<f32>;
var q_6: vec3<f32>;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var q_7: vec3<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var pc_2: vec4<f32>;
var param_151: vec2<f32>;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
var phi_2213_: bool;
var phi_2220_: bool;
var phi_5073_: i32;
var phi_5072_: f32;
var phi_5078_: f32;
var phi_5080_: f32;
var phi_5077_: f32;
var phi_5074_: f32;
var phi_5082_: i32;
var phi_5079_: f32;
var phi_5076_: f32;
var phi_5128_: f32;
var phi_5090_: f32;
var phi_5089_: f32;
var phi_5124_: vec3<f32>;
var phi_5087_: f32;
var phi_5091_: f32;
var phi_5096_: f32;
var phi_5092_: vec3<f32>;
var phi_5097_: f32;
var phi_5093_: vec3<f32>;
var phi_5098_: vec3<f32>;
var phi_5108_: vec3<f32>;
var phi_5125_: vec3<f32>;
var phi_5127_: vec3<f32>;
var local_4: f32;
let _e351 = given.uTravel;
ro_3 = vec3<f32>((0.35f * sin((_e351 * 0.080000006f))), 0.62f, (_e351 * 1.6f));
let _e358 = (*p_7)[0u];
let _e360 = (*p_7)[1u];
rd_5 = normalize(vec3<f32>(_e358, (_e360 - 0.07f), 0.9f));
let _e365 = given.uTime;
param_126 = (0.03f * sin((_e365 * 0.11f)));
let _e369 = rot_f((&param_126));
let _e370 = rd_5;
let _e372 = (_e369 * _e370.xy);
rd_5[0u] = _e372.x;
rd_5[1u] = _e372.y;
let _e379 = given.uOwn[5i];
if (_e379 > 0f) {
let _e383 = ro_3[1u];
ro_3[1u] = (_e383 + (4.4f * _e379));
param_127 = (-0.62f * _e379);
let _e386 = rot_f((&param_127));
let _e387 = rd_5;
let _e389 = (_e386 * _e387.yz);
rd_5[1u] = _e389.x;
rd_5[2u] = _e389.y;
}
if (_e379 < 0f) {
let _e396 = ro_3[1u];
ro_3[1u] = (_e396 + (0.34f * _e379));
param_128 = (-0.09f * _e379);
let _e399 = rot_f((&param_128));
let _e400 = rd_5;
let _e402 = (_e399 * _e400.yz);
rd_5[1u] = _e402.x;
rd_5[2u] = _e402.y;
}
let _e408 = given.uOwn[1i];
let _e409 = (_e408 < 0f);
phi_2213_ = _e409;
if !(_e409) {
let _e413 = given.uOwn[0i];
phi_2213_ = (_e413 < 0f);
}
let _e416 = phi_2213_;
phi_2220_ = _e416;
if !(_e416) {
let _e420 = given.uOwn[7i];
phi_2220_ = (_e420 < 0f);
}
let _e423 = phi_2220_;
if _e423 {
let _e427 = given.uOwn[0i];
let _e432 = given.uOwn[7i];
let _e436 = ro_3[1u];
ro_3[1u] = (_e436 + max(max((-0.35f * _e408), (-0.9f * _e427)), (-0.5f * _e432)));
}
phi_5073_ = 0i;
phi_5072_ = 0.3f;
phi_5078_ = 0.3f;
loop {
let _e439 = phi_5073_;
let _e441 = phi_5072_;
let _e443 = phi_5078_;
let _e444 = ro_3;
let _e445 = rd_5;
let _e447 = (_e444 + (_e445 * _e441));
q_5 = _e447;
let _e449 = q_5[1u];
param_129 = _e447.xz;
let _e451 = glValley_f((&param_129));
let _e452 = (_e449 - _e451);
if (_e452 < 0f) {
phi_5080_ = _e441;
phi_5077_ = _e443;
phi_5074_ = 1f;
break;
}
if (_e441 > 70f) {
phi_5080_ = _e441;
phi_5077_ = _e443;
phi_5074_ = 0f;
break;
}
let _e458 = (_e441 + max((_e452 * 0.45f), (0.008f * _e441)));
continue;
continuing {
let _e459 = (_e439 + 1i);
phi_5073_ = _e459;
phi_5072_ = _e458;
phi_5078_ = _e441;
phi_5080_ = _e458;
phi_5077_ = _e441;
phi_5074_ = 0f;
break if !((_e459 < 60i));
}
}
let _e463 = phi_5080_;
let _e465 = phi_5077_;
let _e467 = phi_5074_;
phi_5089_ = _e463;
if (_e467 > 0.5f) {
phi_5082_ = 0i;
phi_5079_ = _e463;
phi_5076_ = _e465;
loop {
let _e470 = phi_5082_;
let _e472 = phi_5079_;
let _e474 = phi_5076_;
let _e476 = (0.5f * (_e474 + _e472));
let _e477 = ro_3;
let _e478 = rd_5;
let _e480 = (_e477 + (_e478 * _e476));
q_6 = _e480;
let _e482 = q_6[1u];
param_130 = _e480.xz;
let _e484 = glValley_f((&param_130));
if ((_e482 - _e484) < 0f) {
phi_5128_ = _e474;
phi_5090_ = _e476;
} else {
phi_5128_ = _e476;
phi_5090_ = _e472;
}
let _e488 = phi_5128_;
let _e490 = phi_5090_;
local_4 = _e490;
continue;
continuing {
let _e491 = (_e470 + 1i);
phi_5082_ = _e491;
phi_5079_ = _e490;
phi_5076_ = _e488;
break if !((_e491 < 5i));
}
}
let _e824 = local_4;
phi_5089_ = _e824;
}
let _e495 = phi_5089_;
let _e496 = rd_5;
param_131 = _e496;
let _e498 = given.uLow;
param_132 = _e498;
let _e499 = glSun_f((&param_131), (&param_132));
let _e500 = rd_5;
let _e503 = rd_5[2u];
param_133 = (_e500.xy / vec2(_e503));
param_134 = 30f;
let _e506 = glStars_f((&param_133), (&param_134));
let _e508 = rd_5[1u];
let _e512 = given.uHigh;
let _e518 = given.uOwn[3i];
let _e519 = max(_e518, 0f);
let _e522 = (_e499 + ((((vec3<f32>(0.8f, 0.85f, 1f) * _e506) * smoothstep(0.12f, 0.3f, _e508)) * (0.6f + (0.8f * _e512))) * (1f - _e519)));
let _e525 = given.uOwn[0i];
let _e531 = given.uOwn[2i];
let _e538 = given.uOwn[4i];
let _e544 = given.uOwn[6i];
let _e548 = given.uOwn[7i];
let _e554 = clamp((4f * max(max(max(abs(_e525), abs(_e408)), max(abs(_e531), abs(_e518))), max(max(abs(_e538), abs(_e379)), max(abs(_e544), abs(_e548))))), 0f, 1f);
let _e555 = (_e554 > 0f);
phi_5124_ = _e522;
if _e555 {
let _e556 = rd_5;
param_135 = _e556;
param_136 = _e522;
let _e557 = glSky_f((&param_135), (&param_136));
phi_5124_ = _e557;
}
let _e559 = phi_5124_;
let _e560 = (_e467 < 0.5f);
phi_5087_ = _e495;
if _e560 {
if (_e548 == 0f) {
return _e559;
}
phi_5087_ = 70f;
}
let _e563 = phi_5087_;
let _e564 = ro_3;
let _e565 = rd_5;
let _e567 = (_e564 + (_e565 * _e563));
q_7 = _e567;
let _e568 = _e567.xz;
param_137 = _e568;
let _e569 = glValley_f((&param_137));
let _e571 = (0.02f + (0.004f * _e563));
param_138 = (_e568 + vec2<f32>(_e571, 0f));
let _e574 = glValley_f((&param_138));
param_139 = (_e568 + vec2<f32>(0f, _e571));
let _e578 = glValley_f((&param_139));
let _e581 = normalize(vec3<f32>((_e569 - _e574), _e571, (_e569 - _e578)));
let _e584 = given.uRes[1u];
let _e588 = q_7[0u];
let _e591 = exp2((_e538 * 1.2f));
let _e594 = (((_e563 / (_e584 * 0.9f)) * 2.5f) * _e591);
let _e595 = (_e594 * 1.5f);
param_140 = ((_e588 * 2.5f) * _e591);
param_141 = _e595;
let _e596 = glLine_f((&param_140), (&param_141));
let _e598 = q_7[2u];
let _e601 = rd_5;
param_142 = ((_e598 * 2.5f) * _e591);
param_143 = (_e595 / max(abs(dot(_e601, _e581)), 0.08f));
let _e606 = glLine_f((&param_142), (&param_143));
let _e607 = max(_e596, _e606);
phi_5091_ = _e607;
if (_e531 < 0f) {
phi_5091_ = mix(_e607, _e606, -(_e531));
}
let _e612 = phi_5091_;
phi_5096_ = _e612;
if (_e531 > 0f) {
let _e616 = rd_5;
let _e623 = q_7[0u];
param_144 = (abs(_e623) * 0.11111111f);
let _e626 = band_f((&param_144));
param_145 = ((_e568 * 2.5f) * _e591);
param_146 = (vec2<f32>(1f, (1f / max(abs(dot(_e616, _e581)), 0.1f))) * _e594);
param_147 = (0.11f + (0.14f * _e626));
let _e629 = glDots_f((&param_145), (&param_146), (&param_147));
phi_5096_ = mix(_e612, (1.2f * _e629), _e531);
}
let _e633 = phi_5096_;
let _e634 = q_7[0u];
let _e635 = abs(_e634);
param_148 = (_e635 * 0.4888889f);
let _e638 = kindColour_f((&param_148));
param_149 = _e638;
let _e639 = glDeep_f((&param_149));
if _e555 {
let _e642 = given.uKind[3i];
param_150 = _e642;
let _e643 = glDeep_f((&param_150));
phi_5092_ = mix(vec3<f32>(1f, 0.25f, 0.6f), _e643, vec3(_e554));
} else {
phi_5092_ = vec3<f32>(1f, 0.25f, 0.6f);
}
let _e647 = phi_5092_;
let _e651 = mix(_e639, _e647, vec3(clamp((_e569 * 0.5f), 0f, 1f)));
let _e653 = given.uHits;
let _e654 = sqrt(_e653);
let _e655 = q_7[2u];
let _e657 = ro_3[2u];
let _e668 = given.uCue;
let _e670 = q_7[2u];
let _e671 = ro_3[2u];
let _e681 = ((_e654 * exp(-(pow(((((_e655 - _e657) - 2f) - (22f * _e653)) * 0.7f), 2f)))) + (sqrt(_e668) * exp(-(pow((((_e670 - _e671) - (36f * (1f - _e668))) * 0.6f), 2f)))));
phi_5097_ = 0f;
phi_5093_ = _e651;
if (_e544 < 0f) {
let _e683 = q_7[0u];
let _e686 = q_7[2u];
let _e687 = ro_3[2u];
param_151 = vec2<f32>(((_e683 * 0.07692308f) + 0.5f), (1f - (((_e686 - _e687) - 0.5f) * 0.06666667f)));
let _e693 = piece_f((&param_151));
pc_2 = _e693;
let _e696 = pc_2[3u];
let _e699 = (-(_e544) * clamp((_e696 * 1.4f), 0f, 1f));
let _e701 = pc_2[3u];
param_152 = (_e693.xyz / vec3(max(_e701, 0.02f)));
let _e705 = glDeep_f((&param_152));
phi_5097_ = _e699;
phi_5093_ = mix(_e651, (_e705 * 1.2f), vec3(_e699));
}
let _e710 = phi_5097_;
let _e712 = phi_5093_;
let _e719 = given.uLevel;
let _e720 = (0.25f * _e719);
if _e555 {
let _e729 = given.uKind[4i];
phi_5098_ = mix(vec3<f32>(1f, 0.8f, 0.9f), _e729, vec3(_e554));
} else {
phi_5098_ = vec3<f32>(1f, 0.8f, 0.9f);
}
let _e733 = phi_5098_;
let _e739 = rd_5;
param_153 = reflect(_e739, normalize((_e581 + vec3<f32>(0f, 2.5f, 0f))));
param_154 = _e498;
let _e743 = glSun_f((&param_153), (&param_154));
let _e752 = (((((_e712 * _e633) * ((((0.15f + (0.35f * clamp((_e569 * 0.9f), 0f, 1f))) + _e720) + (4f * _e681)) + (0.9f * _e710))) + ((_e733 * _e681) * (0.22f + (1.6f * _e633)))) + ((_e743 * 0.1f) * (1f - (0.6f * _e633)))) + ((_e712 * 0.004f) * clamp(_e569, 0f, 1f)));
let _e755 = exp((_e563 * -0.03f));
if (_e554 == 0f) {
return ((_e752 * _e755) + (vec3<f32>(0.015f, 0.0015f, 0.009f) * (1f - _e755)));
}
let _e762 = q_7[2u];
let _e763 = ro_3[2u];
let _e776 = max(_e519, max(-(_e518), 0f));
phi_5108_ = _e752;
if (_e776 > 0f) {
param_155 = _e567;
param_156 = 0f;
let _e778 = glShade_f((&param_155), (&param_156));
param_157 = (_e635 * 0.11111111f);
let _e779 = band_f((&param_157));
param_158 = _e752;
param_159 = _e581;
param_160 = _e569;
param_161 = _e633;
param_162 = _e778;
param_163 = _e712;
param_164 = clamp((((0.5f * _e779) + _e720) + _e710), 0f, 1f);
param_165 = (_e681 + ((0.6f * _e654) * exp(-(pow(((((_e762 - _e763) - 2f) - (8f * _e653)) * 0.25f), 2f)))));
param_166 = _e568;
let _e784 = glBody_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166));
phi_5108_ = _e784;
}
let _e786 = phi_5108_;
let _e787 = glHorizon_f();
phi_5125_ = mix(mix(vec3<f32>(0.015f, 0.0015f, 0.009f), _e787, vec3(_e554)), _e786, vec3(mix(_e755, exp(((-(_e563) * _e563) * 0.0009f)), _e776)));
if _e560 {
phi_5125_ = _e559;
}
let _e797 = phi_5125_;
param_167 = _e797;
let _e798 = ro_3;
param_168 = _e798;
let _e799 = rd_5;
param_169 = _e799;
param_170 = _e563;
param_171 = 0f;
let _e800 = glWater_f((&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
if (_e548 < 0f) {
param_172 = _e800;
let _e804 = ro_3;
param_173 = _e804;
let _e805 = rd_5;
param_174 = _e805;
param_175 = _e563;
param_176 = 0.55f;
param_177 = vec2<f32>((_e365 * 0.1f), 0f);
let _e806 = glMisty_f((&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
phi_5127_ = _e806;
} else {
phi_5127_ = _e800;
}
let _e808 = phi_5127_;
return _e808;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec3<f32>;
var phi_5190_: vec3<f32>;
let _e296 = given.uVar;
if (_e296 < 0.5f) {
let _e298 = (*p_8);
param_178 = _e298;
let _e299 = glFlight_f((&param_178));
phi_5190_ = _e299;
} else {
let _e300 = (*p_8);
param_179 = _e300;
let _e301 = glMap_f((&param_179));
phi_5190_ = _e301;
}
let _e303 = phi_5190_;
param_180 = _e303;
let _e304 = screenOf_f((&param_180));
return _e304;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_181: f32;
var phi_5191_: f32;
let _e295 = given.uStand[0u];
param_181 = _e295;
let _e296 = rot_f((&param_181));
let _e297 = (*p_9);
(*p_9) = (_e296 * _e297);
let _e301 = given.uBend[0u];
if (_e301 > 1.5f) {
let _e303 = (6.2831855f / _e301);
let _e304 = (*p_9);
let _e305 = length(_e304);
if (_e305 > 0.00001f) {
let _e308 = (*p_9)[1u];
let _e310 = (*p_9)[0u];
phi_5191_ = atan2(_e308, _e310);
} else {
phi_5191_ = 0f;
}
let _e313 = phi_5191_;
let _e320 = abs(((_e313 - (floor((_e313 / _e303)) * _e303)) - (3.1415927f / _e301)));
(*p_9) = (vec2<f32>(cos(_e320), sin(_e320)) * _e305);
}
let _e327 = given.uBend[1u];
let _e329 = (*p_9);
let _e330 = (*p_9);
let _e335 = (*p_9);
(*p_9) = (_e335 * max(0.2f, (1f + ((0.55f * _e327) * dot(_e329, _e330)))));
let _e339 = given.uBend[2u];
let _e342 = (*p_9)[1u];
let _e345 = given.uTime;
let _e349 = (*p_9)[1u];
let _e357 = (*p_9)[0u];
let _e362 = (*p_9)[0u];
let _e371 = (*p_9);
(*p_9) = (_e371 + (vec2<f32>((sin(((_e342 * 9f) + (_e345 * 0.53f))) + (0.6f * sin(((_e349 * 21f) - (_e345 * 0.71f))))), (sin(((_e357 * 8f) - (_e345 * 0.47f))) + (0.6f * sin(((_e362 * 19f) + (_e345 * 0.67f)))))) * (0.02f * _e339)));
let _e373 = (*p_9);
let _e376 = given.uStand[3u];
let _e380 = given.uStand;
return ((_e373 / vec2(_e376)) + _e380.yz);
}
fn main_1() {
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec3<f32>;
var param_185: vec2<f32>;
var param_186: vec3<f32>;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec2<f32>;
var phi_5014_: vec2<f32>;
var phi_5015_: vec3<f32>;
let _e300 = gl_FragCoord_1[0u];
let _e303 = given.uRes[1u];
let _e305 = gl_FragCoord_1[1u];
let _e307 = gl_FragCoord_1;
let _e312 = vec4<f32>(_e300, (_e303 - _e305), _e307.z, _e307.w).xy;
let _e314 = given.uRes;
let _e318 = ((_e312 - (_e314 * 0.5f)) / vec2(_e303));
let _e320 = given.uSize;
let _e323 = (_e318 / vec2((0.5f + _e320)));
let _e325 = given.uWorld;
let _e326 = (_e325 > 0.5f);
phi_5014_ = _e323;
if _e326 {
param_182 = _e323;
let _e327 = worldStand_f((&param_182));
phi_5014_ = _e327;
}
let _e329 = phi_5014_;
param_183 = _e329;
let _e330 = render_f((&param_183));
let _e331 = max(_e330, vec3<f32>(0f, 0f, 0f));
phi_5015_ = _e331;
if _e326 {
param_184 = _e331;
param_185 = _e318;
let _e332 = worldColour_f((&param_184), (&param_185));
phi_5015_ = _e332;
}
let _e334 = phi_5015_;
param_186 = _e334;
let _e336 = given.uHue;
param_187 = _e336;
let _e337 = hueShift_f((&param_186), (&param_187));
param_188 = _e337;
let _e338 = grade_f((&param_188));
let _e340 = given.uTime;
param_189 = (_e312 + vec2((fract(_e340) * 91.7f)));
let _e345 = hash21_f((&param_189));
let _e350 = clamp((_e338 + vec3(((_e345 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e350.x, _e350.y, _e350.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
