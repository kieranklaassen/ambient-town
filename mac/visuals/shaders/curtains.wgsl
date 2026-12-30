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
var<private> auAmp: f32;
var<private> auMine: f32;
var<private> auPale: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e286 = (*p);
(*p) = fract((_e286 * vec2<f32>(105.354f, 406.228f)));
let _e289 = (*p);
let _e290 = (*p);
let _e293 = (*p);
(*p) = (_e293 + vec2(dot(_e289, (_e290 + vec2<f32>(47.04f, 47.04f)))));
let _e297 = (*p)[0u];
let _e299 = (*p)[1u];
return fract((_e297 * _e299));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e286 = (*c);
let _e294 = (*c)[2u];
let _e298 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e286.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e298)) * _e294);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e288 = (*c_1);
let _e293 = (*c_1);
let _e299 = (*c_1)[2u];
let _e301 = (*c_1)[1u];
let _e304 = mix(vec4<f32>(_e288.z, _e288.y, -1f, 0.6666667f), vec4<f32>(_e293.y, _e293.z, 0f, -0.33333334f), vec4(step(_e299, _e301)));
q = _e304;
let _e307 = (*c_1)[0u];
let _e312 = (*c_1)[0u];
let _e317 = q[0u];
let _e318 = (*c_1)[0u];
r = mix(vec4<f32>(_e304.x, _e304.y, _e304.w, _e307), vec4<f32>(_e312, _e304.y, _e304.z, _e304.x), vec4(step(_e317, _e318)));
let _e323 = r[0u];
let _e325 = r[3u];
let _e327 = r[1u];
let _e329 = (_e323 - min(_e325, _e327));
let _e331 = r[2u];
let _e332 = r[3u];
let _e333 = r[1u];
let _e340 = r[0u];
let _e343 = r[0u];
return vec3<f32>(abs((_e331 + ((_e332 - _e333) / ((6f * _e329) + 0.000001f)))), (_e329 / (_e340 + 0.000001f)), _e343);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3782_: bool;
let _e290 = given.uCalm;
let _e291 = (_e290 <= 0f);
phi_3782_ = _e291;
if _e291 {
let _e293 = given.uPull;
phi_3782_ = (_e293 <= 0f);
}
let _e296 = phi_3782_;
if _e296 {
let _e297 = (*c_2);
return _e297;
}
let _e298 = (*c_2);
param = _e298;
let _e299 = gradeToHsv_f((&param));
h = _e299;
let _e301 = given.uArcMid;
let _e303 = given.uArcWide;
let _e305 = h[0u];
let _e313 = h[1u];
let _e316 = h[2u];
param_1 = vec3<f32>(fract((_e301 + (_e303 * sin((6.2831855f * (_e305 - 0.32f)))))), (_e313 * 0.9f), _e316);
let _e318 = gradeToRgb_f((&param_1));
let _e319 = (*c_2);
let _e321 = given.uPull;
(*c_2) = mix(_e319, _e318, vec3(_e321));
let _e324 = (*c_2);
let _e326 = (*c_2);
(*c_2) = mix(_e326, vec3(dot(_e324, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e290));
let _e330 = min(_e290, 0.5f);
let _e331 = (*c_2);
return ((_e331 * (1f - (0.2f * _e330))) + vec3((0.024f * _e330)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e287 = (*turn);
let _e288 = (_e287 * 6.2831855f);
let _e289 = cos(_e288);
let _e290 = (*c_3);
let _e292 = (*c_3);
let _e297 = (*c_3);
return (((_e290 * _e289) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e292) * sin(_e288))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e297)) * (1f - _e289)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e286 = (*c_4);
return dot(_e286, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4089_: f32;
var phi_4090_: vec3<f32>;
var phi_4091_: f32;
let _e290 = (*c_5);
let _e294 = given.uTouch[0u];
(*c_5) = (min(_e290, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e294)));
let _e298 = (*c_5);
let _e301 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e298, vec3((1f + (select(1.1f, 0.7f, (_e301 < 0f)) * _e301)))), vec3<f32>(0f, 0f, 0f));
let _e309 = (*c_5);
param_2 = _e309;
let _e310 = worldLight_f((&param_2));
let _e313 = given.uTouch[3u];
phi_4089_ = _e310;
if (_e313 > 0f) {
let _e315 = (*c_5);
(*c_5) = max((_e315 + vec3((_e313 * (1f - (2f * min(_e310, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e323 = (*c_5);
param_3 = _e323;
let _e324 = worldLight_f((&param_3));
phi_4089_ = _e324;
}
let _e326 = phi_4089_;
let _e328 = given.uToned;
if (_e328 > 0f) {
let _e330 = clamp(_e326, 0f, 1f);
if (_e330 < 0.5f) {
let _e334 = given.uTones[0i];
let _e337 = given.uTones[1i];
phi_4090_ = mix(_e334, _e337, vec3(smoothstep(0f, 0.5f, _e330)));
} else {
let _e343 = given.uTones[1i];
let _e346 = given.uTones[2i];
phi_4090_ = mix(_e343, _e346, vec3(smoothstep(0.5f, 1f, _e330)));
}
let _e351 = phi_4090_;
let _e352 = (*c_5);
(*c_5) = mix(_e352, _e351, vec3(_e328));
}
let _e355 = (*c_5);
param_4 = _e355;
let _e356 = worldLight_f((&param_4));
let _e358 = (*c_5);
let _e361 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e356), _e358, vec3((1f + (select(1.2f, 1f, (_e361 < 0f)) * _e361)))), vec3<f32>(0f, 0f, 0f));
let _e371 = given.uMist[3u];
if (_e371 > 0f) {
let _e374 = (*p_1)[1u];
let _e376 = clamp((0.5f + _e374), 0f, 1f);
let _e378 = given.uMistFrom;
if (_e378 < 0f) {
phi_4091_ = mix(1f, (1f - _e376), -(_e378));
} else {
phi_4091_ = mix(1f, _e376, _e378);
}
let _e385 = phi_4091_;
let _e386 = (*c_5);
let _e388 = given.uMist;
(*c_5) = mix(_e386, _e388.xyz, vec3(clamp((_e371 * mix(1f, (1.4f * _e385), abs(_e378))), 0f, 1f)));
}
let _e397 = (*c_5);
let _e399 = given.uEdge;
let _e400 = (*p_1);
return (_e397 * (1f - (_e399 * smoothstep(0.3f, 1.05f, length((_e400 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e286 = (*light);
(*light) = max(_e286, vec3<f32>(0f, 0f, 0f));
let _e288 = (*light);
let _e289 = (*light);
let _e293 = (*light);
(*light) = ((_e288 * (vec3<f32>(1f, 1f, 1f) + (_e289 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e293));
let _e296 = (*light);
return pow(_e296, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e288 = (*p_2);
param_5 = _e288;
let _e289 = hash21_f((&param_5));
let _e290 = (*p_2);
param_6 = ((_e290 + vec2(_e289)) + vec2<f32>(17.3f, 17.3f));
let _e294 = hash21_f((&param_6));
return vec2<f32>(_e289, _e294);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e286 = (*n);
return fract((sin((_e286 * 127.1f)) * 43758.547f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e286 = (*k);
(*k) = clamp(_e286, 0f, 4f);
let _e288 = (*k);
let _e290 = i32(floor(_e288));
let _e293 = given.uKind[_e290];
let _e298 = given.uKind[min((_e290 + 1i), 4i)];
let _e299 = (*k);
return mix(_e293, _e298, vec3(fract(_e299)));
}
fn hue2_f(x: ptr<function, f32>) -> vec3<f32> {
var param_7: f32;
let _e287 = (*x);
param_7 = (clamp(((_e287 * 0.071428575f) + 0.5f), 0f, 1f) * 4f);
let _e292 = kindColour_f((&param_7));
return (_e292 * 1.3f);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e291 = (*p_3);
let _e292 = floor(_e291);
let _e293 = (*p_3);
let _e294 = fract(_e293);
f = ((_e294 * _e294) * (vec2<f32>(3f, 3f) - (_e294 * 2f)));
param_8 = _e292;
let _e299 = hash21_f((&param_8));
param_9 = (_e292 + vec2<f32>(1f, 0f));
let _e301 = hash21_f((&param_9));
let _e303 = f[0u];
param_10 = (_e292 + vec2<f32>(0f, 1f));
let _e306 = hash21_f((&param_10));
param_11 = (_e292 + vec2<f32>(1f, 1f));
let _e308 = hash21_f((&param_11));
let _e309 = f[0u];
let _e312 = f[1u];
return mix(mix(_e299, _e301, _e303), mix(_e306, _e308, _e309), _e312);
}
fn auCaust_f(s: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var phi_4046_: f32;
var phi_4047_: f32;
let _e291 = given.uOwn[0i];
let _e296 = given.uOwn[1i];
let _e302 = (*s);
(*s) = (_e302 * (vec2<f32>(1f, (1f - (0.9f * max(_e296, 0f)))) * exp2((-1.1f * _e291))));
let _e304 = (*s);
let _e306 = (*t);
let _e308 = (*t);
param_12 = ((_e304 * 1.1f) + vec2<f32>((_e306 * 0.35f), (_e308 * 0.2f)));
let _e312 = noise_f((&param_12));
let _e313 = (*s);
let _e315 = (*t);
let _e317 = (*t);
param_13 = (((_e313 * 1.9f) - vec2<f32>((_e315 * 0.25f), (_e317 * -0.3f))) + vec2<f32>(5f, 5f));
let _e323 = noise_f((&param_13));
let _e328 = clamp((1f - (abs((_e312 - _e323)) * 2.6f)), 0f, 1f);
let _e330 = ((_e328 * _e328) * _e328);
phi_4046_ = _e330;
if (_e296 < 0f) {
phi_4046_ = mix(_e330, (smoothstep(0.6f, 0.72f, (((0.6f * _e312) + (0.4f * _e323)) + 0.06f)) * 0.95f), -(_e296));
}
let _e341 = phi_4046_;
let _e344 = given.uOwn[7i];
phi_4047_ = _e341;
if (_e344 > 0f) {
phi_4047_ = mix(_e341, (0.06f + (0.94f * smoothstep(0.05f, 0f, abs((_e312 - 0.5f))))), _e344);
}
let _e353 = phi_4047_;
return _e353;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e286 = (*x_1);
let _e288 = (clamp(_e286, 0f, 1f) * 15f);
let _e290 = i32(floor(_e288));
let _e293 = given.uBands[_e290];
let _e298 = given.uBands[min((_e290 + 1i), 15i)];
return mix(_e293, _e298, fract(_e288));
}
fn auDeep_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var sun: vec3<f32>;
var param_14: vec2<f32>;
var q_1: vec3<f32>;
var at: vec2<f32>;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: f32;
var q_2: vec3<f32>;
var at_1: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var q_3: vec3<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var h_1: vec2<f32>;
var param_37: vec2<f32>;
var phi_4048_: f32;
var phi_2268_: bool;
var phi_4058_: f32;
var phi_4050_: f32;
var phi_4079_: f32;
var phi_4052_: vec3<f32>;
var phi_4051_: i32;
var phi_4080_: f32;
var local: vec3<f32>;
var phi_4068_: f32;
var phi_4054_: vec3<f32>;
var phi_4060_: vec3<f32>;
var phi_4072_: vec3<f32>;
var phi_2736_: bool;
var phi_4061_: vec3<f32>;
var phi_4062_: vec3<f32>;
var phi_4077_: vec3<f32>;
var phi_4078_: vec3<f32>;
var phi_4073_: i32;
var phi_4076_: vec3<f32>;
var phi_4075_: vec3<f32>;
var phi_4074_: i32;
var local_1: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e320 = given.uTravel;
let _e322 = vec3<f32>(0f, 0f, (_e320 * 0.25f));
ro = _e322;
let _e324 = (*p_4)[0u];
let _e326 = (*p_4)[1u];
let _e330 = given.uOwn[5i];
let _e336 = normalize(vec3<f32>(_e324, ((_e326 + 0.42f) + (select(0.4f, 0.75f, (_e330 > 0f)) * _e330)), 0.75f));
rd = _e336;
let _e339 = given.uOwn[2i];
let _e344 = max(-(_e339), 0f);
let _e349 = normalize(vec3<f32>((0.1f + (0.95f * max(_e339, 0f))), 0.64f, (0.6f * (1f - (0.75f * _e344)))));
sun = _e349;
let _e351 = given.uTime;
let _e352 = (_e351 * 0.5f);
let _e353 = _e322.xz;
let _e361 = (_e353 + vec2<f32>((1.5f * sin((_e351 * 0.13f))), (4.5f + cos((_e351 * 0.1f)))));
let _e363 = given.uHits;
let _e365 = ((1f - _e363) * 2.6f);
let _e367 = given.uCue;
let _e368 = (1f - _e367);
let _e369 = (_e368 * 7f);
let _e371 = rd[1u];
if (_e371 > 0.02f) {
let _e373 = rd[1u];
phi_4048_ = min((3.2f / _e373), 16f);
} else {
phi_4048_ = 16f;
}
let _e377 = phi_4048_;
let _e380 = given.uOwn[6i];
let _e381 = max(_e380, 0f);
let _e382 = (_e353 + vec2<f32>(0.35f, 3.4f));
let _e383 = (_e381 > 0f);
phi_2268_ = _e383;
if _e383 {
let _e384 = rd[1u];
phi_2268_ = (_e384 < -0.01f);
}
let _e387 = phi_2268_;
phi_4058_ = 1000f;
phi_4050_ = _e377;
if _e387 {
let _e389 = rd[1u];
let _e391 = (mix(6f, 0.85f, _e381) / -(_e389));
phi_4058_ = _e391;
phi_4050_ = min(_e377, _e391);
}
let _e394 = phi_4058_;
let _e396 = phi_4050_;
let _e397 = (_e396 * 0.035714287f);
let _e399 = gl_FragCoord_1[0u];
let _e402 = given.uRes[1u];
let _e404 = gl_FragCoord_1[1u];
let _e406 = gl_FragCoord_1;
param_14 = vec4<f32>(_e399, (_e402 - _e404), _e406.z, _e406.w).xy;
let _e412 = hash21_f((&param_14));
phi_4079_ = (_e397 * _e412);
phi_4052_ = vec3<f32>(0f, 0f, 0f);
phi_4051_ = 0i;
loop {
let _e415 = phi_4079_;
let _e417 = phi_4052_;
let _e419 = phi_4051_;
local = _e417;
if (_e419 < 28i) {
let _e422 = (_e322 + (_e336 * _e415));
q_1 = _e422;
let _e426 = q_1[1u];
let _e430 = sun[1u];
let _e433 = (_e422.xz + ((_e349.xz * (3.2f - _e426)) / vec2(_e430)));
at = _e433;
let _e435 = at[0u];
let _e437 = ro[0u];
let _e440 = (((_e435 - _e437) * 0.071428575f) + 0.5f);
param_15 = _e440;
let _e441 = band_f((&param_15));
param_16 = _e433;
param_17 = _e352;
let _e442 = auCaust_f((&param_16), (&param_17));
let _e446 = ((_e442 * _e442) * (0.05f + (1.1f * _e441)));
phi_4080_ = _e446;
if (_e344 > 0f) {
param_18 = (_e433 * 1.3f);
let _e458 = noise_f((&param_18));
phi_4080_ = mix(_e446, (((0.16f + (0.9f * _e441)) * (0.35f + (0.65f * min((_e446 * 8f), 1f)))) * smoothstep(1.75f, 0.95f, (length((_e433 - _e382)) + (0.35f * _e458)))), _e344);
}
let _e465 = phi_4080_;
let _e467 = length((_e433 - _e361));
let _e487 = q_1[1u];
let _e488 = (3.2f - _e487);
param_19 = (_e440 * 4f);
let _e490 = kindColour_f((&param_19));
let _e491 = auMine;
let _e495 = mix(vec3<f32>(0.1f, 0.75f, 0.85f), _e490, vec3((0.6f + (0.35f * _e491))));
let _e501 = given.uKind[0i];
let _e504 = auMine;
let _e512 = given.uLevel;
let _e517 = given.uOwn[4i];
let _e523 = clamp((1f - (_e488 / ((2f + (1.3f * _e512)) * exp2((1.2f * _e517))))), 0f, 1f);
local_2 = (_e415 + _e397);
local_3 = (_e417 + (((((mix((((_e495 * _e495) * _e495) * 2.6f), mix(vec3<f32>(0.01f, 0.12f, 0.6f), ((_e501 * _e501) * 0.8f), vec3(_e504)), vec3(clamp((_e488 * 0.22f), 0f, 1f))) * (_e465 + (((1.1f * _e363) * exp(-(pow(((_e467 - _e365) * 3f), 2f)))) + (((0.7f * _e367) * exp(-(pow(((_e467 - _e369) * 1.6f), 2f)))) / (1f + (_e368 * 2.1000001f)))))) * _e523) * _e523) * exp((_e415 * -0.2f))) * _e397));
continue;
} else {
break;
}
continuing {
let _e1033 = local_2;
phi_4079_ = _e1033;
let _e1036 = local_3;
phi_4052_ = _e1036;
phi_4051_ = (_e419 + 1i);
}
}
let _e536 = local;
let _e537 = (_e536 * 2.6f);
let _e540 = given.uKind[1i];
let _e543 = given.uKind[0i];
let _e544 = rd[1u];
let _e549 = mix(_e540, _e543, vec3(clamp((0.55f - (0.75f * _e544)), 0f, 1f)));
let _e551 = auMine;
let _e554 = auPale;
phi_4068_ = 1f;
phi_4054_ = _e537;
if (_e554 > 0f) {
let _e557 = rd[1u];
let _e563 = rd[1u];
let _e567 = given.uLevel;
let _e573 = auPale;
let _e575 = auPale;
let _e579 = auPale;
phi_4068_ = mix(1f, exp((-0.07f * _e396)), _e573);
phi_4054_ = ((_e537 * (1f + (0.3f * _e575))) + (((mix((_e549 * _e549), vec3<f32>(0.8f, 0.8f, 0.8f), vec3((0.1f + (0.25f * clamp(_e557, 0f, 1f))))) * ((0.5f + (0.5f * _e563)) + (0.12f * _e567))) * _e579) * (1f - exp((-0.35f * _e396)))));
}
let _e587 = phi_4068_;
let _e589 = phi_4054_;
let _e592 = given.uOwn[3i];
phi_4060_ = _e589;
if (_e592 < 0f) {
let _e597 = given.uLow;
let _e601 = given.uLevel;
let _e605 = (*p_4)[1u];
phi_4060_ = (_e589 - ((((_e543 * _e592) * _e543) * ((0.2f + (0.45f * _e597)) + (0.25f * _e601))) * exp((-3.2f * max((_e605 + 0.5f), 0f)))));
}
let _e613 = phi_4060_;
phi_4072_ = _e613;
if (_e394 < 900f) {
let _e616 = (_e322 + (_e336 * _e394));
q_2 = _e616;
let _e617 = _e616.xz;
let _e620 = q_2[1u];
let _e624 = sun[1u];
let _e627 = (_e617 + ((_e349.xz * (3.2f - _e620)) / vec2(_e624)));
at_1 = _e627;
param_20 = ((_e617 * 1.25f) + vec2<f32>(3f, 3f));
param_21 = _e352;
let _e630 = auCaust_f((&param_20), (&param_21));
let _e632 = at_1[0u];
let _e634 = ro[0u];
param_22 = (((_e632 - _e634) * 0.071428575f) + 0.5f);
let _e638 = band_f((&param_22));
let _e640 = q_2[2u];
param_23 = (_e617 * 0.9f);
let _e643 = noise_f((&param_23));
let _e647 = q_2[0u];
let _e659 = given.uKind[2i];
param_24 = (_e617 * 23f);
let _e662 = noise_f((&param_24));
let _e670 = given.uLevel;
let _e673 = auPale;
let _e679 = at_1[0u];
let _e680 = ro[0u];
param_25 = (_e679 - _e680);
let _e682 = hue2_f((&param_25));
phi_4072_ = (_e613 + ((((((mix(_e659, vec3<f32>(0.8f, 0.74f, 0.64f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.85f + (0.3f * _e662))) * (0.75f + (0.25f * sin((((_e640 * 5f) + (2.6f * _e643)) + (_e647 * 0.8f)))))) * (vec3(((0.06f + (0.12f * _e670)) + (_e673 * 0.5f))) + (mix(_e682, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.22f + (0.9f * _e638)) * _e630)))) * mix(1f, (0.12f + (1.7f * smoothstep(2.4f, 0.6f, length((_e627 - _e382))))), _e344)) * exp((_e394 * -0.1f))) * _e381));
}
let _e696 = phi_4072_;
let _e697 = rd[1u];
let _e698 = (_e697 > 0.02f);
phi_2736_ = _e698;
if _e698 {
let _e699 = rd[1u];
phi_2736_ = ((3.2f / _e699) < 40f);
}
let _e703 = phi_2736_;
phi_4077_ = _e696;
if _e703 {
let _e704 = rd[1u];
let _e707 = (_e322 + (_e336 * (3.2f / _e704)));
q_3 = _e707;
let _e708 = _e707.xz;
param_26 = _e708;
param_27 = _e352;
let _e709 = auCaust_f((&param_26), (&param_27));
param_28 = (_e708 + vec2<f32>(0.12f, 0f));
param_29 = _e352;
let _e711 = auCaust_f((&param_28), (&param_29));
param_30 = (_e708 + vec2<f32>(0f, 0.12f));
param_31 = _e352;
let _e713 = auCaust_f((&param_30), (&param_31));
let _e715 = ((_e709 * _e709) * _e709);
let _e721 = normalize(vec3<f32>(((_e711 - _e709) * 0.5f), -1f, ((_e713 - _e709) * 0.5f)));
let _e727 = smoothstep(0.62f, 0.72f, normalize(((_e336 + (_e721 * 0.25f)) + vec3<f32>(0f, 0.25f, 0f))).y);
let _e729 = q_3[0u];
let _e731 = ro[0u];
param_32 = (((_e729 - _e731) * 0.071428575f) + 0.5f);
let _e735 = band_f((&param_32));
let _e740 = clamp(dot(normalize((_e336 + (_e721 * 0.3f))), _e349), 0f, 1f);
let _e742 = given.uLevel;
let _e754 = ((vec3<f32>(0.03f, 0.3f, 0.5f) * (0.12f + (0.2f * _e742))) + ((vec3<f32>(1f, 0.95f, 0.8f) * (0.5f + _e742)) * ((0.9f * pow(_e740, 16f)) + (3f * pow(_e740, 120f)))));
let _e758 = given.uKind[3i];
let _e761 = auMine;
let _e774 = (((mix(_e754, (mix(_e758, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)) * dot(_e754, vec3<f32>(0.4f, 0.4f, 0.4f))), vec3(_e761)) * _e727) * (0.3f + (1.4f * _e715))) + (((mix(vec3<f32>(0.05f, 0.35f, 0.5f), (_e540 * 0.6f), vec3(_e551)) * _e715) * (0.4f + (2f * _e735))) * (1f - _e727)));
let _e777 = given.uOwn[7i];
phi_4061_ = _e774;
if (_e777 > 0f) {
param_33 = ((_e708 * 0.8f) + vec2<f32>(4f, 4f));
let _e781 = noise_f((&param_33));
param_34 = (_e708 * 6f);
let _e786 = noise_f((&param_34));
phi_4061_ = mix(_e774, ((((mix(_e540, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)) * ((0.05f + (0.2f * _e781)) + (0.1f * _e786))) * (0.5f + (0.8f * _e742))) * (0.4f + _e727)) + ((_e774 * _e709) * 1.6f)), vec3(_e777));
}
let _e801 = phi_4061_;
phi_4062_ = _e801;
if (_e344 > 0f) {
param_35 = (_e708 * 1.3f);
let _e806 = noise_f((&param_35));
phi_4062_ = mix(_e801, ((_e801 * 0.12f) + (((mix(_e758, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.5f + (0.9f * _e742))) * (0.5f + (0.5f * _e715))) * smoothstep(1.75f, 1.6f, (length((_e708 - _e382)) + (0.35f * _e806))))), vec3(_e344));
}
let _e823 = phi_4062_;
let _e825 = length((_e708 - _e361));
let _e842 = rd[1u];
phi_4077_ = (_e696 + (((_e823 + (vec3<f32>(0.8f, 0.95f, 1f) * ((_e363 * exp(-(pow(((_e825 - _e365) * 5f), 2f)))) + ((0.6f * _e367) * exp(-(pow(((_e825 - _e369) * 3f), 2f))))))) * exp((-0.32000002f / _e842))) * _e587));
}
let _e850 = phi_4077_;
phi_4076_ = _e850;
if (_e380 < 0f) {
phi_4078_ = _e850;
phi_4073_ = 0i;
loop {
let _e853 = phi_4078_;
let _e855 = phi_4073_;
local_5 = _e853;
if (_e855 < 3i) {
let _e857 = f32(_e855);
let _e859 = (2.2f + (1.7f * _e857));
let _e861 = (*p_4)[1u];
let _e869 = (*p_4)[1u];
let _e876 = (*p_4)[0u];
let _e878 = (*p_4)[1u];
let _e885 = (((_e876 * _e859) + (((((0.09f * sin((((_e351 * 0.23f) + (_e861 * 2.6f)) + (_e857 * 2f)))) + (0.05f * sin((((_e351 * 0.31f) - (_e869 * 5f)) + _e857)))) * (_e878 + 0.8f)) * _e859) * 0.6f)) + (_e857 * 0.43f));
param_36 = (floor(_e885) + (17f * _e857));
let _e889 = hash11_f((&param_36));
let _e894 = ((fract(_e885) - 0.5f) - (0.5f * (_e889 - 0.5f)));
let _e895 = (*p_4)[1u];
let _e909 = (*p_4)[1u];
let _e917 = (0.022f + ((0.13f * smoothstep(0.42f, 0.05f, abs((fract((((_e895 * (2.6f + (1.2f * _e857))) + (_e889 * 7f)) + (0.5f * step(0f, _e894)))) - 0.5f)))) * (0.6f + (0.4f * sin(((_e909 * 3f) + (_e889 * 20f)))))));
let _e918 = (*p_4)[1u];
let _e924 = ((1.6f * _e859) / _e402);
let _e937 = given.uKind[2i];
let _e939 = auPale;
local_4 = mix(_e853, ((_e853 * (0.1f + (0.2f * _e857))) + ((_e937 * _e937) * ((0.012f + (0.03f * _e939)) + (0.02f * _e857)))), vec3((-(_e380) * ((smoothstep((_e917 + _e924), (_e917 - _e924), abs(_e894)) * step(0.2f, _e889)) * smoothstep(0.1f, -0.05f, (_e918 - ((_e889 * 1.3f) - 0.35f)))))));
continue;
} else {
break;
}
continuing {
let _e1050 = local_4;
phi_4078_ = _e1050;
phi_4073_ = (_e855 + 1i);
}
}
let _e1054 = local_5;
phi_4076_ = _e1054;
}
let _e952 = phi_4076_;
let _e955 = given.uOwn[7i];
let _e957 = max(-(_e955), 0f);
phi_4075_ = _e952;
phi_4074_ = 0i;
loop {
let _e959 = phi_4075_;
let _e961 = phi_4074_;
local_1 = _e959;
if (_e961 < 2i) {
let _e963 = f32(_e961);
let _e966 = (*p_4);
let _e976 = (((_e966 + (vec2<f32>((0.01f * _e351), (0.014f * _e351)) * (1f + _e963))) + vec2<f32>(0f, (_e320 * 0.02f))) * (26f + (22f * _e963)));
param_37 = (floor(_e976) + vec2((_e963 * 31f)));
let _e983 = hash22_f((&param_37));
h_1 = _e983;
let _e992 = given.uKind[3i];
let _e998 = h_1[0u];
let _e1003 = h_1[1u];
let _e1009 = given.uHigh;
let _e1013 = h_1[1u];
let _e1016 = h_1[1u];
local_6 = (_e959 + ((((((_e959 + vec3<f32>(0.01f, 0.01f, 0.01f)) + (_e992 * (0.05f * _e957))) * step((0.93f - (0.55f * _e957)), _e998)) * smoothstep((0.09f + ((0.12f * _e957) * _e1003)), 0f, length(((fract(_e976) - vec2<f32>(0.5f, 0.5f)) - ((_e983 - vec2<f32>(0.5f, 0.5f)) * 0.8f))))) * (1.5f + (3f * _e1009))) * (0.5f + (0.5f * sin(((_e351 * (0.5f + _e1013)) + (_e1016 * 30f)))))));
continue;
} else {
break;
}
continuing {
let _e1057 = local_6;
phi_4075_ = _e1057;
phi_4074_ = (_e961 + 1i);
}
}
let _e1026 = local_1;
return _e1026;
}
fn auHour_f(c_6: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e288 = (*rd_1)[1u];
let _e289 = max(_e288, 0f);
let _e292 = given.uOwn[3i];
let _e295 = auPale;
if (_e295 > 0f) {
let _e299 = given.uKind[3i];
let _e303 = given.uKind[0i];
let _e313 = (*c_6)[0u];
let _e315 = (*c_6)[1u];
let _e317 = (*c_6)[2u];
let _e320 = (*c_6);
let _e322 = (*c_6);
let _e328 = auPale;
(*c_6) = mix(_e320, ((mix(mix(_e299, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)), mix(_e303, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(clamp((_e289 * 1.2f), 0f, 1f))) * (1.8f - (0.5f * _e289))) * exp(((vec3((max(_e313, max(_e315, _e317)) * 1.24f)) - _e322) * -3.2f))), vec3(_e328));
}
let _e331 = (*c_6);
let _e334 = given.uKind[3i];
let _e343 = given.uKind[4i];
let _e352 = given.uKind[0i];
let _e358 = given.uLevel;
return (_e331 + (((((((_e334 * _e334) * 0.85f) * exp((_e289 * -9f))) + (((_e343 * _e343) * 0.3f) * exp((_e289 * -3.6f)))) + ((_e352 * _e352) * 0.12f)) * max(-(_e292), 0f)) * (0.75f + (0.35f * _e358))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e286 = (*a);
let _e287 = cos(_e286);
let _e288 = (*a);
let _e289 = sin(_e288);
return mat2x2<f32>(vec2<f32>(_e287, -(_e289)), vec2<f32>(_e289, _e287));
}
fn auStars_f(p_5: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_2: vec2<f32>;
var param_38: vec2<f32>;
let _e290 = (*p_5);
let _e291 = (*n_1);
let _e292 = (_e290 * _e291);
let _e296 = (*seed);
param_38 = (floor(_e292) + vec2(_e296));
let _e299 = hash22_f((&param_38));
h_2 = _e299;
let _e305 = h_2[0u];
let _e308 = given.uTime;
let _e310 = h_2[1u];
let _e314 = h_2[1u];
return (((pow(_e305, 14f) * (0.7f + (0.3f * sin(((_e308 * (0.8f + (2f * _e310))) + (_e314 * 40f)))))) * smoothstep(0.08f, 0f, length(((fract(_e292) - vec2<f32>(0.5f, 0.5f)) - ((_e299 - vec2<f32>(0.5f, 0.5f)) * 0.7f))))) * 3f);
}
fn auWaveDx_f(x_2: ptr<function, f32>, i: ptr<function, f32>, t_1: ptr<function, f32>) -> f32 {
let _e288 = (*x_2);
let _e290 = (*i);
let _e293 = (*t_1);
let _e298 = (*x_2);
let _e300 = (*i);
let _e303 = (*t_1);
let _e308 = (*x_2);
let _e310 = (*i);
let _e313 = (*t_1);
return (((0.345f * cos((((_e288 * 0.23f) + (_e290 * 2.1f)) + (_e293 * 0.6f)))) + (0.456f * cos((((_e298 * 0.57f) - (_e300 * 1.3f)) - _e303)))) + (0.4585f * cos((((_e308 * 1.31f) + (_e310 * 4f)) + (_e313 * 1.7f)))));
}
fn auWave_f(x_3: ptr<function, f32>, i_1: ptr<function, f32>, t_2: ptr<function, f32>) -> f32 {
let _e288 = (*x_3);
let _e290 = (*i_1);
let _e293 = (*t_2);
let _e298 = (*x_3);
let _e300 = (*i_1);
let _e303 = (*t_2);
let _e308 = (*x_3);
let _e310 = (*i_1);
let _e313 = (*t_2);
return (((1.5f * sin((((_e288 * 0.23f) + (_e290 * 2.1f)) + (_e293 * 0.6f)))) + (0.8f * sin((((_e298 * 0.57f) - (_e300 * 1.3f)) - _e303)))) + (0.35f * sin((((_e308 * 1.31f) + (_e310 * 4f)) + (_e313 * 1.7f)))));
}
fn auFolds_f(rd_2: ptr<function, vec3<f32>>, back: ptr<function, f32>) -> vec3<f32> {
var dir: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var q_4: vec3<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var phi_3960_: vec3<f32>;
var phi_3959_: i32;
var phi_3962_: f32;
var phi_3961_: i32;
var local_7: f32;
var phi_3968_: f32;
var phi_3965_: f32;
var phi_3966_: f32;
var phi_3970_: f32;
var phi_3974_: f32;
var phi_4000_: f32;
var phi_3991_: f32;
var phi_3986_: vec3<f32>;
var phi_3987_: vec3<f32>;
var phi_3988_: vec3<f32>;
var phi_3989_: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_4014_: f32;
var phi_4020_: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
let _e307 = given.uOwn[0i];
let _e309 = exp2((-1.6f * _e307));
let _e312 = given.uOwn[2i];
let _e313 = max(_e312, 0f);
let _e315 = max(-(_e312), 0f);
let _e318 = given.uOwn[4i];
let _e319 = max(_e318, 0f);
let _e321 = max(-(_e318), 0f);
let _e324 = given.uOwn[5i];
let _e325 = max(_e324, 0f);
let _e327 = given.uTravel;
let _e328 = (_e327 * 0.16f);
let _e329 = (*rd_2);
dir = normalize(_e329.xz);
let _e333 = given.uTime;
let _e339 = given.uCue;
phi_3960_ = vec3<f32>(0f, 0f, 0f);
phi_3959_ = 0i;
loop {
let _e344 = phi_3960_;
let _e346 = phi_3959_;
local_11 = _e344;
if (_e346 < 6i) {
let _e348 = f32(_e346);
let _e357 = (((6.5f + ((2.1f * _e348) * _e348)) * (1f - (0.45f * _e319))) * (1f + (0.5f * _e321)));
let _e358 = (*back);
let _e359 = (_e348 + _e358);
param_39 = (_e348 * 0.16666667f);
let _e361 = band_f((&param_39));
param_40 = ((_e348 + 0.4f) * 0.16666667f);
let _e364 = band_f((&param_40));
param_41 = ((_e348 + 0.8f) * 0.16666667f);
let _e368 = band_f((&param_41));
let _e369 = max(max(_e361, _e364), _e368);
let _e371 = (*rd_2)[2u];
phi_3962_ = (_e357 / _e371);
phi_3961_ = 0i;
loop {
let _e374 = phi_3962_;
let _e376 = phi_3961_;
local_7 = _e374;
local_8 = _e374;
local_9 = _e374;
local_10 = _e374;
if (_e376 < 3i) {
let _e378 = auAmp;
let _e380 = (*rd_2)[0u];
param_42 = (_e380 * _e374);
param_43 = _e359;
param_44 = _e328;
let _e382 = auWave_f((&param_42), (&param_43), (&param_44));
let _e385 = (*rd_2)[2u];
local_13 = mix(_e374, ((_e357 + (_e378 * _e382)) / _e385), 0.8f);
continue;
} else {
break;
}
continuing {
let _e709 = local_13;
phi_3962_ = _e709;
phi_3961_ = (_e376 + 1i);
}
}
let _e389 = (*rd_2);
let _e391 = local_7;
q_4 = (_e389 * _e391);
let _e393 = auAmp;
let _e395 = q_4[0u];
param_45 = _e395;
param_46 = _e359;
param_47 = _e328;
let _e396 = auWaveDx_f((&param_45), (&param_46), (&param_47));
let _e397 = (_e393 * _e396);
let _e399 = dir[1u];
let _e401 = dir[0u];
let _e412 = (1f + (0.04f * _e357));
let _e413 = q_4[0u];
param_48 = vec2<f32>((((((_e413 * 2.2f) * _e309) / _e412) + (_e327 * 0.24f)) + (_e359 * 9f)), (_e327 * 0.111999996f));
let _e423 = noise_f((&param_48));
let _e425 = q_4[0u];
param_49 = vec2<f32>(((((_e425 * 8f) * _e309) / _e412) - (_e327 * 0.48f)), _e359);
let _e432 = noise_f((&param_49));
let _e441 = mix((0.12f + (0.88f * clamp((((_e423 * _e423) * (0.5f + _e432)) * 1.9f), 0f, 1f))), (1.3f * smoothstep(0.66f, 0.86f, _e423)), _e315);
phi_3968_ = _e441;
if (_e307 < 0f) {
phi_3968_ = mix(_e441, ((_e441 * _e441) * 1.5f), -(_e307));
}
let _e448 = phi_3968_;
let _e450 = given.uHits;
let _e451 = q_4[0u];
let _e461 = (_e346 == 1i);
let _e462 = (_e346 == 3i);
if (_e461 || _e462) {
phi_3966_ = 1f;
} else {
if (_e346 == 0i) {
phi_3965_ = (0.75f * _e321);
} else {
phi_3965_ = 0f;
}
let _e467 = phi_3965_;
phi_3966_ = (0.25f + _e467);
}
let _e470 = phi_3966_;
let _e472 = q_4[0u];
let _e479 = (((_e450 * exp(-(pow(((((_e451 - (9f * sin(((_e333 * 0.17f) + 2f)))) - (2f * _e348)) + 5f) * 0.5f), 2f)))) * _e470) + (_e339 * exp(-(pow(((_e472 - (-26f + (52f * (1f - _e339)))) * 0.22f), 2f)))));
let _e483 = (0.5f + (0.08f * _e357));
let _e484 = q_4[0u];
let _e487 = (_e359 * 3f);
let _e489 = (_e327 * 0.08f);
param_50 = vec2<f32>((((_e484 * 0.4f) / _e412) + _e487), _e489);
let _e491 = noise_f((&param_50));
let _e496 = (((2.1f + (0.12f * _e348)) + (_e483 * (_e491 - 0.5f))) - (0.4f * _e479));
let _e508 = given.uOwn[1i];
phi_3974_ = _e496;
if (_e508 != 0f) {
if (_e508 < 0f) {
phi_3970_ = _e508;
} else {
phi_3970_ = (1.7f * _e508);
}
let _e513 = phi_3970_;
let _e515 = q_4[0u];
param_51 = vec2<f32>((((_e515 * 0.4f) / _e412) + _e487), _e489);
let _e520 = noise_f((&param_51));
phi_3974_ = (_e496 + ((_e483 * _e513) * (_e520 - 0.5f)));
}
let _e525 = phi_3974_;
let _e528 = (_e479 + ((_e325 * 0.5f) * _e450));
let _e529 = mix(_e525, 0f, _e315);
let _e538 = ((((0.5f + (0.12f * _e357)) * ((0.5f + (4.2f * _e369)) + (1.5f * _e479))) * (0.45f + _e448)) * (((1f + (0.9f * _e319)) * (1f + (0.5f * _e315))) * (1f + (2.6f * _e325))));
let _e540 = q_4[1u];
let _e543 = max(((_e540 - _e529) / _e538), -1f);
let _e554 = ((smoothstep(-0.02f, 0.02f, _e543) * (exp((_e543 * -2.6f)) + (1.6f * exp((_e543 * -14f))))) * smoothstep(1.7f, 0.8f, _e543));
phi_4000_ = _e554;
phi_3991_ = _e543;
if (_e313 > 0f) {
let _e558 = q_4[0u];
param_52 = vec2<f32>((((_e558 * 0.21f) / _e412) - (_e359 * 5f)), (_e327 * 0.064f));
let _e565 = noise_f((&param_52));
let _e570 = q_4[1u];
let _e573 = (((_e529 + ((0.9f + (0.14f * _e357)) * (0.6f + (1.7f * _e565)))) - _e570) / (_e538 * 1.6f));
let _e575 = max(_e573, 0f);
phi_4000_ = mix(_e554, (smoothstep(-0.03f, 0.03f, _e573) * ((0.75f * exp((_e575 * -1.5f))) + (1.1f * exp((_e575 * -11f))))), _e313);
phi_3991_ = mix(_e543, _e573, _e313);
}
let _e588 = phi_4000_;
let _e590 = phi_3991_;
let _e603 = (_e346 == 0i);
if _e603 {
phi_3989_ = vec3<f32>(0.08f, 1f, 0.55f);
} else {
if _e461 {
phi_3988_ = vec3<f32>(0.3f, 1f, 0.25f);
} else {
if (_e346 == 2i) {
phi_3987_ = vec3<f32>(0.05f, 0.85f, 1f);
} else {
if _e462 {
phi_3986_ = vec3<f32>(0.5f, 0.3f, 1f);
} else {
phi_3986_ = select(vec3<f32>(1f, 0.2f, 0.5f), vec3<f32>(1f, 0.55f, 0.3f), vec3((_e346 == 4i)));
}
let _e609 = phi_3986_;
phi_3987_ = _e609;
}
let _e611 = phi_3987_;
phi_3988_ = _e611;
}
let _e613 = phi_3988_;
phi_3989_ = _e613;
}
let _e615 = phi_3989_;
param_53 = (_e348 * 0.75f);
let _e617 = kindColour_f((&param_53));
let _e618 = auMine;
param_54 = (4f - (_e348 * 0.8f));
let _e628 = kindColour_f((&param_54));
let _e630 = auMine;
let _e639 = max(_e590, 0f);
let _e650 = local_8;
let _e653 = local_9;
let _e657 = (*rd_2)[2u];
if (_e325 > 0f) {
let _e662 = local_10;
let _e667 = (*rd_2)[0u];
let _e670 = (*rd_2)[2u];
let _e672 = (*rd_2)[2u];
let _e678 = given.uRes[1u];
phi_4014_ = mix(1f, ((0.95f * exp((_e662 * -0.03f))) / (1f + pow(((((abs(_e667) * _e357) / (((_e412 * _e670) * _e672) + 0.001f)) / _e678) * 12f), 2f))), _e325);
} else {
phi_4014_ = 1f;
}
let _e686 = phi_4014_;
if (_e346 > 0i) {
phi_4020_ = mix(1f, select(0f, 0.12f, _e461), _e321);
} else {
phi_4020_ = 1f;
}
let _e697 = phi_4020_;
local_12 = (_e344 + ((((((((mix(mix(_e615, _e617, vec3((0.3f + (0.68f * _e618)))), mix(mix(vec3<f32>(0.45f, 0.1f, 0.95f), vec3<f32>(0.95f, 0.1f, 0.3f), vec3((_e348 * 0.2f))), (_e628 * 0.7f), vec3((0.9f * _e630))), vec3(clamp(((_e590 * 1.3f) - 0.2f), 0f, 1f))) + (((vec3<f32>(1f, 0.75f, 0.9f) * exp((_e639 * -30f))) * 0.5f) * _e528)) * _e588) * (((((0.035f + ((1.2f * _e369) * (0.45f + (0.7f * _e369)))) + (1.6f * _e528)) * (0.35f + (0.65f * _e448))) * (1f / max((abs((_e399 - (_e397 * _e401))) * inverseSqrt((1f + (_e397 * _e397)))), 0.3f))) * 0.42f)) * exp((_e653 * -0.012f))) * step(0f, _e657)) * _e686) * (1f + ((0.6f * _e321) * select(0f, 1f, _e603)))) * _e697));
continue;
} else {
break;
}
continuing {
let _e705 = local_12;
phi_3960_ = _e705;
phi_3959_ = (_e346 + 1i);
}
}
let _e702 = local_11;
return _e702;
}
fn auSky_f(rd_3: ptr<function, vec3<f32>>, sharp: ptr<function, f32>) -> vec3<f32> {
var was: vec3<f32>;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: vec3<f32>;
var param_60: f32;
var sp: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var phi_4035_: vec3<f32>;
var phi_4040_: vec3<f32>;
var phi_4039_: vec3<f32>;
var phi_4036_: f32;
let _e320 = (*rd_3);
was = _e320;
let _e323 = given.uOwn[5i];
let _e324 = max(_e323, 0f);
let _e325 = (_e324 > 0f);
if _e325 {
let _e327 = (*rd_3)[2u];
let _e328 = (*rd_3)[2u];
let _e331 = (*rd_3)[0u];
let _e332 = (*rd_3)[0u];
let _e334 = (*rd_3)[2u];
let _e335 = (*rd_3)[2u];
let _e341 = mix(1f, smoothstep(0.28f, 0.72f, ((_e327 * _e328) / (((_e331 * _e332) + (_e334 * _e335)) + 0.00001f))), _e324);
let _e342 = (*rd_3)[2u];
let _e343 = (*rd_3)[2u];
(*rd_3)[2u] = mix(_e342, (abs(_e343) + 0.02f), clamp((_e324 * 20f), 0f, 1f));
phi_4035_ = vec3<f32>(0f, 0f, 0f);
if (_e341 > 0.002f) {
let _e351 = was[2u];
let _e354 = (*rd_3);
param_55 = _e354;
param_56 = (step(_e351, 0f) * 3.3f);
let _e355 = auFolds_f((&param_55), (&param_56));
phi_4035_ = (_e355 * _e341);
}
let _e358 = phi_4035_;
phi_4040_ = _e358;
if (_e341 < 0.998f) {
let _e362 = was[2u];
let _e364 = was[1u];
let _e366 = was[0u];
let _e370 = was[0u];
param_57 = vec3<f32>(_e362, _e364, (abs(_e366) + 0.02f));
param_58 = (7.1f + (step(_e370, 0f) * 3.3f));
let _e374 = auFolds_f((&param_57), (&param_58));
phi_4040_ = (_e358 + (_e374 * (1f - _e341)));
}
let _e378 = phi_4040_;
phi_4039_ = _e378;
} else {
let _e379 = (*rd_3);
param_59 = _e379;
param_60 = 0f;
let _e380 = auFolds_f((&param_59), (&param_60));
phi_4039_ = _e380;
}
let _e382 = phi_4039_;
let _e383 = (*rd_3);
let _e386 = (*rd_3)[2u];
sp = (_e383.xy / vec2(max(_e386, 0.05f)));
if _e325 {
let _e390 = sp;
let _e393 = (*rd_3)[1u];
sp = mix(_e390, ((_e320.xz / vec2(max(_e393, 0.05f))) * 0.8f), vec2(_e324));
}
let _e400 = sp;
param_61 = _e400;
param_62 = 22f;
param_63 = 1f;
let _e401 = auStars_f((&param_61), (&param_62), (&param_63));
let _e402 = sp;
param_64 = 0.3f;
let _e403 = rot_f((&param_64));
param_65 = ((_e402 * _e403) + vec2<f32>(4f, 4f));
param_66 = 47f;
param_67 = 3f;
let _e406 = auStars_f((&param_65), (&param_66), (&param_67));
let _e408 = (_e401 + (0.5f * _e406));
let _e411 = given.uOwn[7i];
phi_4036_ = _e408;
if (_e411 < 0f) {
let _e413 = sp;
param_68 = 0.7f;
let _e414 = rot_f((&param_68));
param_69 = (((_e413 * _e414) * vec2<f32>(3f, 4.3f)) + vec2<f32>(3f, 3f));
let _e418 = noise_f((&param_69));
let _e419 = sp;
param_70 = -0.5f;
let _e420 = rot_f((&param_70));
param_71 = ((_e419 * _e420) * 9f);
let _e423 = noise_f((&param_71));
let _e425 = sp;
param_72 = 0.3f;
let _e426 = rot_f((&param_72));
param_73 = ((_e425 * _e426) * 21f);
let _e429 = noise_f((&param_73));
let _e432 = (_e418 * ((0.6f * _e423) + (0.4f * _e429)));
let _e434 = sp[0u];
let _e437 = sp[1u];
let _e438 = ((_e434 * 0.6f) - _e437);
let _e444 = sp;
param_74 = 1.1f;
let _e445 = rot_f((&param_74));
param_75 = (_e444 * _e445);
param_76 = 33f;
param_77 = 7f;
let _e447 = auStars_f((&param_75), (&param_76), (&param_77));
let _e449 = sp;
param_78 = 2f;
let _e450 = rot_f((&param_78));
param_79 = (_e449 * _e450);
param_80 = 64f;
param_81 = 9f;
let _e452 = auStars_f((&param_79), (&param_80), (&param_81));
let _e455 = sp;
param_82 = 2.6f;
let _e456 = rot_f((&param_82));
param_83 = (_e455 * _e456);
param_84 = 90f;
param_85 = 13f;
let _e458 = auStars_f((&param_83), (&param_84), (&param_85));
phi_4036_ = (_e408 - (_e411 * ((((0.8f * _e447) + (0.6f * _e452)) + (0.5f * _e458)) + (exp((((-0.35f - _e438) * (_e438 + 0.35f)) * 5f)) * (0.015f + ((0.3f * _e432) * _e432))))));
}
let _e469 = phi_4036_;
let _e470 = auPale;
let _e474 = (*sharp);
let _e477 = given.uHigh;
let _e482 = (*rd_3)[1u];
return (_e382 + (((((vec3<f32>(0.8f, 0.88f, 1f) * (_e469 * (1f - _e470))) * _e474) * (0.6f + (0.6f * _e477))) * smoothstep(0f, 0.08f, _e482)) / vec3((1f + (4f * dot(_e382, vec3<f32>(1f, 1f, 1f)))))));
}
fn auLand_f(x_4: ptr<function, f32>, hills: ptr<function, f32>) -> f32 {
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: f32;
var phi_4042_: f32;
var phi_4041_: i32;
var local_14: f32;
var local_15: f32;
let _e293 = given.uOwn[6i];
if (_e293 > 0f) {
let _e295 = (*x_4);
param_86 = vec2<f32>(((_e295 * 2.3f) + 5f), 1.5f);
let _e299 = noise_f((&param_86));
let _e303 = (1f - abs(((2f * _e299) - 1f)));
let _e304 = (*x_4);
param_87 = vec2<f32>((_e304 * 6.1f), 4.5f);
let _e307 = noise_f((&param_87));
let _e312 = (0.21f * _e303);
let _e314 = (0.075f * (1f - abs(((2f * _e307) - 1f))));
let _e318 = (*x_4);
param_88 = vec2<f32>((_e318 * 31f), 8.5f);
let _e321 = noise_f((&param_88));
let _e325 = (*hills);
(*hills) = (_e325 + (_e293 * ((_e303 * (_e312 + _e314)) + (0.02f * _e321))));
}
if (_e293 < 0f) {
phi_4042_ = 0f;
phi_4041_ = 0i;
loop {
let _e329 = phi_4042_;
let _e331 = phi_4041_;
local_14 = _e329;
if (_e331 < 2i) {
let _e333 = (_e331 == 0i);
let _e335 = (*x_4);
let _e337 = f32(_e331);
let _e339 = ((_e335 * select(29f, 17f, _e333)) + (_e337 * 0.37f));
param_89 = (floor(_e339) + (3f * _e337));
let _e345 = hash11_f((&param_89));
let _e353 = (1f - (abs(((fract(_e339) - 0.5f) + (0.2f * (_e345 - 0.5f)))) * (2.6f + (0.9f * _e345))));
local_15 = max(_e329, (((0.06f + ((0.15f * _e345) * _e345)) * select(0.75f, 1f, _e333)) * (_e353 - (0.09f * fract((_e353 * 7f))))));
continue;
} else {
break;
}
continuing {
let _e377 = local_15;
phi_4042_ = _e377;
phi_4041_ = (_e331 + 1i);
}
}
let _e366 = (*hills);
let _e367 = (*hills);
let _e369 = local_14;
(*hills) = mix(_e366, max(_e367, (_e369 + 0.01f)), -(_e293));
}
let _e374 = (*hills);
return _e374;
}
fn auNight_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_4: vec3<f32>;
var param_90: f32;
var param_91: f32;
var flat: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var w: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var up: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var phi_4043_: f32;
var phi_4045_: vec3<f32>;
var phi_4044_: vec3<f32>;
let _e315 = (*p_6)[0u];
let _e317 = (*p_6)[1u];
rd_4 = normalize(vec3<f32>(_e315, _e317, 0.8f));
let _e322 = given.uOwn[5i];
if (_e322 == 0f) {
param_90 = 0.36f;
let _e324 = rot_f((&param_90));
let _e325 = rd_4;
let _e327 = (_e324 * _e325.yz);
rd_4[1u] = _e327.x;
rd_4[2u] = _e327.y;
} else {
param_91 = (0.36f + (select(0.28f, 1.12f, (_e322 > 0f)) * _e322));
let _e336 = rot_f((&param_91));
let _e337 = rd_4;
let _e339 = (_e336 * _e337.yz);
rd_4[1u] = _e339.x;
rd_4[2u] = _e339.y;
}
let _e345 = rd_4[0u];
let _e347 = rd_4[2u];
let _e350 = rd_4[1u];
flat = vec2<f32>(atan2(_e345, _e347), _e350);
let _e353 = flat[0u];
param_92 = vec2<f32>(((_e353 * 4f) + 3f), 0.5f);
let _e357 = noise_f((&param_92));
let _e360 = flat[0u];
param_93 = vec2<f32>((_e360 * 13f), 2.5f);
let _e363 = noise_f((&param_93));
let _e365 = ((0.012f + (0.03f * _e357)) + (0.012f * _e363));
let _e368 = given.uOwn[6i];
phi_4043_ = _e365;
if (_e368 != 0f) {
let _e370 = flat[0u];
param_94 = _e370;
param_95 = _e365;
let _e371 = auLand_f((&param_94), (&param_95));
phi_4043_ = _e371;
}
let _e373 = phi_4043_;
let _e374 = auPale;
let _e377 = given.uKind[0i];
let _e381 = given.uKind[1i];
let _e384 = (mix((_e377 * 0.14f), (_e381 * 0.3f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e374);
let _e385 = rd_4[1u];
if (_e385 > 0f) {
let _e387 = rd_4;
param_96 = _e387;
param_97 = 1f;
let _e388 = auSky_f((&param_96), (&param_97));
param_98 = _e388;
let _e389 = rd_4;
param_99 = _e389;
let _e390 = auHour_f((&param_98), (&param_99));
let _e391 = (_e373 + 0.004f);
let _e392 = rd_4[1u];
let _e395 = rd_4[1u];
phi_4044_ = ((_e390 * smoothstep(_e373, _e391, _e392)) + (_e384 * smoothstep(_e391, _e373, _e395)));
} else {
let _e399 = rd_4;
let _e401 = rd_4[1u];
let _e404 = (_e399.xz * (-0.5f / _e401));
w = _e404;
let _e406 = w[0u];
let _e409 = w[1u];
let _e412 = given.uTime;
param_100 = vec2<f32>((_e406 * 1.1f), ((_e409 * 7f) + (_e412 * 0.2f)));
let _e416 = noise_f((&param_100));
let _e418 = w[0u];
let _e421 = w[1u];
param_101 = vec2<f32>(((_e418 * 3f) + 7f), ((_e421 * 19f) - (_e412 * 0.3f)));
let _e426 = noise_f((&param_101));
let _e429 = ((_e416 - 0.5f) + (0.5f * (_e426 - 0.5f)));
let _e430 = rd_4[0u];
let _e433 = rd_4[1u];
let _e439 = rd_4[2u];
let _e441 = normalize(vec3<f32>((_e430 + (_e429 * 0.012f)), ((-(_e433) * (1f + (_e429 * 0.5f))) + 0.002f), _e439));
up = _e441;
let _e443 = up[1u];
let _e448 = auPale;
param_102 = _e441;
param_103 = 0.5f;
let _e451 = auSky_f((&param_102), (&param_103));
param_104 = _e451;
param_105 = _e441;
let _e452 = auHour_f((&param_104), (&param_105));
let _e455 = (_e373 + 0.006f);
let _e456 = up[1u];
let _e460 = up[1u];
let _e463 = ((((_e452 * mix((0.25f + (0.75f * pow((1f - _e443), 4f))), 0.9f, (0.55f * _e448))) * 0.85f) * smoothstep(_e373, _e455, _e456)) + ((_e384 * 0.7f) * smoothstep(_e455, _e373, _e460)));
let _e466 = given.uOwn[7i];
phi_4045_ = _e463;
if (_e466 > 0f) {
param_106 = 0.05f;
let _e468 = band_f((&param_106));
param_107 = 0.3f;
let _e473 = band_f((&param_107));
let _e478 = given.uKind[2i];
param_108 = 0.5f;
let _e480 = band_f((&param_108));
let _e485 = given.uKind[3i];
param_109 = 0.75f;
let _e487 = band_f((&param_109));
let _e492 = given.uKind[4i];
let _e494 = given.uHits;
let _e497 = given.uCue;
let _e502 = w[1u];
let _e506 = w[0u];
let _e508 = w[1u];
let _e511 = w[1u];
param_110 = vec2<f32>(((_e506 * 0.45f) + (0.3f * _e508)), (_e511 * 1.5f));
let _e514 = noise_f((&param_110));
param_111 = (_e404 * vec2<f32>(5f, 12f));
let _e516 = noise_f((&param_111));
let _e517 = auPale;
let _e522 = auPale;
let _e535 = (((vec3<f32>(0.86f, 0.9f, 1f) * ((((((((_e377 * (0.1f + (0.5f * _e468))) + ((_e381 * 0.45f) * _e473)) + ((_e478 * 0.4f) * _e480)) + ((_e485 * 0.4f) * _e487)) + (_e492 * ((_e494 * 0.4f) + (0.3f * _e497)))) * (0.5f - (0.3f * _e517))) + vec3<f32>(0.05f, 0.05f, 0.05f)) + vec3((_e522 * 0.75f)))) * ((0.45f + (0.75f * _e514)) + ((0.16f * (_e516 - 0.5f)) * (1f / (1f + (0.1f * _e502)))))) + (_e463 * 0.12f));
param_112 = _e535;
param_113 = vec3<f32>(0f, 0.4f, 0f);
let _e536 = auHour_f((&param_112), (&param_113));
let _e537 = auPale;
let _e540 = auPale;
let _e543 = rd_4[1u];
phi_4045_ = mix(_e463, ((_e536 * (1f - _e537)) + (_e535 * _e540)), vec3((_e466 * smoothstep(0f, 0.02f, -(_e543)))));
}
let _e550 = phi_4045_;
phi_4044_ = _e550;
}
let _e552 = phi_4044_;
return _e552;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var phi_4086_: f32;
var phi_4087_: vec3<f32>;
let _e291 = given.uOwn[0i];
let _e295 = given.uOwn[1i];
let _e300 = given.uOwn[2i];
let _e305 = given.uOwn[3i];
let _e310 = given.uOwn[4i];
let _e315 = given.uOwn[5i];
let _e320 = given.uOwn[6i];
let _e325 = given.uOwn[7i];
auMine = clamp((5f * (((((((abs(_e291) + abs(_e295)) + abs(_e300)) + abs(_e305)) + abs(_e310)) + abs(_e315)) + abs(_e320)) + abs(_e325))), 0f, 1f);
if (_e295 < 0f) {
phi_4086_ = (1f + _e295);
} else {
phi_4086_ = (1f + (1.3f * _e295));
}
let _e335 = phi_4086_;
auAmp = _e335;
auPale = max(_e305, 0f);
let _e338 = given.uVar;
if (_e338 < 0.5f) {
let _e340 = (*p_7);
param_114 = _e340;
let _e341 = auNight_f((&param_114));
phi_4087_ = _e341;
} else {
let _e342 = (*p_7);
param_115 = _e342;
let _e343 = auDeep_f((&param_115));
phi_4087_ = _e343;
}
let _e345 = phi_4087_;
param_116 = _e345;
let _e346 = screenOf_f((&param_116));
return _e346;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_117: f32;
var phi_4088_: f32;
let _e289 = given.uStand[0u];
param_117 = _e289;
let _e290 = rot_f((&param_117));
let _e291 = (*p_8);
(*p_8) = (_e290 * _e291);
let _e295 = given.uBend[0u];
if (_e295 > 1.5f) {
let _e297 = (6.2831855f / _e295);
let _e298 = (*p_8);
let _e299 = length(_e298);
if (_e299 > 0.00001f) {
let _e302 = (*p_8)[1u];
let _e304 = (*p_8)[0u];
phi_4088_ = atan2(_e302, _e304);
} else {
phi_4088_ = 0f;
}
let _e307 = phi_4088_;
let _e314 = abs(((_e307 - (floor((_e307 / _e297)) * _e297)) - (3.1415927f / _e295)));
(*p_8) = (vec2<f32>(cos(_e314), sin(_e314)) * _e299);
}
let _e321 = given.uBend[1u];
let _e323 = (*p_8);
let _e324 = (*p_8);
let _e329 = (*p_8);
(*p_8) = (_e329 * max(0.2f, (1f + ((0.55f * _e321) * dot(_e323, _e324)))));
let _e333 = given.uBend[2u];
let _e336 = (*p_8)[1u];
let _e339 = given.uTime;
let _e343 = (*p_8)[1u];
let _e351 = (*p_8)[0u];
let _e356 = (*p_8)[0u];
let _e365 = (*p_8);
(*p_8) = (_e365 + (vec2<f32>((sin(((_e336 * 9f) + (_e339 * 0.53f))) + (0.6f * sin(((_e343 * 21f) - (_e339 * 0.71f))))), (sin(((_e351 * 8f) - (_e339 * 0.47f))) + (0.6f * sin(((_e356 * 19f) + (_e339 * 0.67f)))))) * (0.02f * _e333)));
let _e367 = (*p_8);
let _e370 = given.uStand[3u];
let _e374 = given.uStand;
return ((_e367 / vec2(_e370)) + _e374.yz);
}
fn main_1() {
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var phi_3957_: vec2<f32>;
var phi_3958_: vec3<f32>;
let _e294 = gl_FragCoord_1[0u];
let _e297 = given.uRes[1u];
let _e299 = gl_FragCoord_1[1u];
let _e301 = gl_FragCoord_1;
let _e306 = vec4<f32>(_e294, (_e297 - _e299), _e301.z, _e301.w).xy;
let _e308 = given.uRes;
let _e312 = ((_e306 - (_e308 * 0.5f)) / vec2(_e297));
let _e314 = given.uSize;
let _e317 = (_e312 / vec2((0.5f + _e314)));
let _e319 = given.uWorld;
let _e320 = (_e319 > 0.5f);
phi_3957_ = _e317;
if _e320 {
param_118 = _e317;
let _e321 = worldStand_f((&param_118));
phi_3957_ = _e321;
}
let _e323 = phi_3957_;
param_119 = _e323;
let _e324 = render_f((&param_119));
let _e325 = max(_e324, vec3<f32>(0f, 0f, 0f));
phi_3958_ = _e325;
if _e320 {
param_120 = _e325;
param_121 = _e312;
let _e326 = worldColour_f((&param_120), (&param_121));
phi_3958_ = _e326;
}
let _e328 = phi_3958_;
param_122 = _e328;
let _e330 = given.uHue;
param_123 = _e330;
let _e331 = hueShift_f((&param_122), (&param_123));
param_124 = _e331;
let _e332 = grade_f((&param_124));
let _e334 = given.uTime;
param_125 = (_e306 + vec2((fract(_e334) * 91.7f)));
let _e339 = hash21_f((&param_125));
let _e344 = clamp((_e332 + vec3(((_e339 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e344.x, _e344.y, _e344.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
