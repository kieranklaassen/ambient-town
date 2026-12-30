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
var<private> ltPale: f32;
var<private> ltRib: f32;
var<private> ltUp: f32;
var<private> gPulse: f32;
var<private> gCuePulse: f32;
var<private> ltRock: f32;
var<private> ltSky: f32;
var<private> ltWater: f32;
var<private> ltDyed: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e298 = (*p);
(*p) = fract((_e298 * vec2<f32>(105.354f, 406.228f)));
let _e301 = (*p);
let _e302 = (*p);
let _e305 = (*p);
(*p) = (_e305 + vec2(dot(_e301, (_e302 + vec2<f32>(47.04f, 47.04f)))));
let _e309 = (*p)[0u];
let _e311 = (*p)[1u];
return fract((_e309 * _e311));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e298 = (*c);
let _e306 = (*c)[2u];
let _e310 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e298.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e310)) * _e306);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e300 = (*c_1);
let _e305 = (*c_1);
let _e311 = (*c_1)[2u];
let _e313 = (*c_1)[1u];
let _e316 = mix(vec4<f32>(_e300.z, _e300.y, -1f, 0.6666667f), vec4<f32>(_e305.y, _e305.z, 0f, -0.33333334f), vec4(step(_e311, _e313)));
q = _e316;
let _e319 = (*c_1)[0u];
let _e324 = (*c_1)[0u];
let _e329 = q[0u];
let _e330 = (*c_1)[0u];
r = mix(vec4<f32>(_e316.x, _e316.y, _e316.w, _e319), vec4<f32>(_e324, _e316.y, _e316.z, _e316.x), vec4(step(_e329, _e330)));
let _e335 = r[0u];
let _e337 = r[3u];
let _e339 = r[1u];
let _e341 = (_e335 - min(_e337, _e339));
let _e343 = r[2u];
let _e344 = r[3u];
let _e345 = r[1u];
let _e352 = r[0u];
let _e355 = r[0u];
return vec3<f32>(abs((_e343 + ((_e344 - _e345) / ((6f * _e341) + 0.000001f)))), (_e341 / (_e352 + 0.000001f)), _e355);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4145_: bool;
let _e302 = given.uCalm;
let _e303 = (_e302 <= 0f);
phi_4145_ = _e303;
if _e303 {
let _e305 = given.uPull;
phi_4145_ = (_e305 <= 0f);
}
let _e308 = phi_4145_;
if _e308 {
let _e309 = (*c_2);
return _e309;
}
let _e310 = (*c_2);
param = _e310;
let _e311 = gradeToHsv_f((&param));
h = _e311;
let _e313 = given.uArcMid;
let _e315 = given.uArcWide;
let _e317 = h[0u];
let _e325 = h[1u];
let _e328 = h[2u];
param_1 = vec3<f32>(fract((_e313 + (_e315 * sin((6.2831855f * (_e317 - 0.32f)))))), (_e325 * 0.9f), _e328);
let _e330 = gradeToRgb_f((&param_1));
let _e331 = (*c_2);
let _e333 = given.uPull;
(*c_2) = mix(_e331, _e330, vec3(_e333));
let _e336 = (*c_2);
let _e338 = (*c_2);
(*c_2) = mix(_e338, vec3(dot(_e336, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e302));
let _e342 = min(_e302, 0.5f);
let _e343 = (*c_2);
return ((_e343 * (1f - (0.2f * _e342))) + vec3((0.024f * _e342)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e299 = (*turn);
let _e300 = (_e299 * 6.2831855f);
let _e301 = cos(_e300);
let _e302 = (*c_3);
let _e304 = (*c_3);
let _e309 = (*c_3);
return (((_e302 * _e301) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e304) * sin(_e300))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e309)) * (1f - _e301)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e298 = (*c_4);
return dot(_e298, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4571_: f32;
var phi_4572_: vec3<f32>;
var phi_4573_: f32;
let _e302 = (*c_5);
let _e306 = given.uTouch[0u];
(*c_5) = (min(_e302, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e306)));
let _e310 = (*c_5);
let _e313 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e310, vec3((1f + (select(1.1f, 0.7f, (_e313 < 0f)) * _e313)))), vec3<f32>(0f, 0f, 0f));
let _e321 = (*c_5);
param_2 = _e321;
let _e322 = worldLight_f((&param_2));
let _e325 = given.uTouch[3u];
phi_4571_ = _e322;
if (_e325 > 0f) {
let _e327 = (*c_5);
(*c_5) = max((_e327 + vec3((_e325 * (1f - (2f * min(_e322, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e335 = (*c_5);
param_3 = _e335;
let _e336 = worldLight_f((&param_3));
phi_4571_ = _e336;
}
let _e338 = phi_4571_;
let _e340 = given.uToned;
if (_e340 > 0f) {
let _e342 = clamp(_e338, 0f, 1f);
if (_e342 < 0.5f) {
let _e346 = given.uTones[0i];
let _e349 = given.uTones[1i];
phi_4572_ = mix(_e346, _e349, vec3(smoothstep(0f, 0.5f, _e342)));
} else {
let _e355 = given.uTones[1i];
let _e358 = given.uTones[2i];
phi_4572_ = mix(_e355, _e358, vec3(smoothstep(0.5f, 1f, _e342)));
}
let _e363 = phi_4572_;
let _e364 = (*c_5);
(*c_5) = mix(_e364, _e363, vec3(_e340));
}
let _e367 = (*c_5);
param_4 = _e367;
let _e368 = worldLight_f((&param_4));
let _e370 = (*c_5);
let _e373 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e368), _e370, vec3((1f + (select(1.2f, 1f, (_e373 < 0f)) * _e373)))), vec3<f32>(0f, 0f, 0f));
let _e383 = given.uMist[3u];
if (_e383 > 0f) {
let _e386 = (*p_1)[1u];
let _e388 = clamp((0.5f + _e386), 0f, 1f);
let _e390 = given.uMistFrom;
if (_e390 < 0f) {
phi_4573_ = mix(1f, (1f - _e388), -(_e390));
} else {
phi_4573_ = mix(1f, _e388, _e390);
}
let _e397 = phi_4573_;
let _e398 = (*c_5);
let _e400 = given.uMist;
(*c_5) = mix(_e398, _e400.xyz, vec3(clamp((_e383 * mix(1f, (1.4f * _e397), abs(_e390))), 0f, 1f)));
}
let _e409 = (*c_5);
let _e411 = given.uEdge;
let _e412 = (*p_1);
return (_e409 * (1f - (_e411 * smoothstep(0.3f, 1.05f, length((_e412 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e298 = (*light);
(*light) = max(_e298, vec3<f32>(0f, 0f, 0f));
let _e300 = (*light);
let _e301 = (*light);
let _e305 = (*light);
(*light) = ((_e300 * (vec3<f32>(1f, 1f, 1f) + (_e301 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e305));
let _e308 = (*light);
return pow(_e308, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e299 = (*c_6);
let _e302 = (*c_6);
let _e303 = (*k);
return max(mix(vec3(dot(_e299, vec3<f32>(0.33f, 0.33f, 0.33f))), _e302, vec3(_e303)), vec3<f32>(0f, 0f, 0f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_459_: bool;
var phi_466_: bool;
var phi_473_: bool;
let _e299 = (*uv)[0u];
let _e300 = (_e299 < 0f);
phi_459_ = _e300;
if !(_e300) {
let _e302 = (*uv)[0u];
phi_459_ = (_e302 > 1f);
}
let _e305 = phi_459_;
phi_466_ = _e305;
if !(_e305) {
let _e308 = (*uv)[1u];
phi_466_ = (_e308 < 0f);
}
let _e311 = phi_466_;
phi_473_ = _e311;
if !(_e311) {
let _e314 = (*uv)[1u];
phi_473_ = (_e314 > 1f);
}
let _e317 = phi_473_;
if _e317 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e318 = (*uv);
let _e319 = textureSample(uMapT, uMapS, _e318);
return _e319;
}
fn lampA_f(w: ptr<function, vec2<f32>>, z: ptr<function, f32>, soft: ptr<function, f32>) -> vec3<f32> {
var id: vec2<f32>;
var f: vec2<f32>;
var m: vec4<f32>;
var param_5: vec2<f32>;
var b: vec2<f32>;
var param_6: vec3<f32>;
var param_7: f32;
var param_8: vec3<f32>;
var param_9: f32;
var phi_4337_: f32;
var phi_4339_: f32;
var phi_4338_: f32;
var phi_1035_: bool;
var phi_4340_: f32;
var phi_4341_: f32;
var phi_4343_: f32;
var phi_4347_: f32;
var phi_4349_: f32;
let _e311 = given.uOwn[1i];
if (_e311 < 0f) {
phi_4337_ = exp2(_e311);
} else {
phi_4337_ = exp2(_e311);
}
let _e316 = phi_4337_;
let _e317 = (_e311 != 0f);
if _e317 {
let _e318 = (*w);
(*w) = (_e318 * _e316);
}
let _e320 = (*w);
id = floor(_e320);
let _e322 = (*w);
let _e324 = (fract(_e322) - vec2<f32>(0.5f, 0.5f));
f = _e324;
let _e326 = id[0u];
let _e329 = (abs((_e326 + 0.5f)) * 0.0625f);
phi_4339_ = _e329;
phi_4338_ = 64f;
if _e317 {
phi_4339_ = (_e329 / _e316);
phi_4338_ = (64f * _e316);
}
let _e333 = phi_4339_;
let _e335 = phi_4338_;
let _e337 = id[1u];
param_5 = vec2<f32>((((_e337 - (floor((_e337 / _e335)) * _e335)) + 0.5f) / _e335), _e333);
let _e345 = piece_f((&param_5));
m = _e345;
let _e347 = m[3u];
let _e349 = given.uEnergy;
let _e355 = (*w)[1u];
let _e364 = given.uOwn[6i];
let _e365 = (_e364 != 0f);
phi_1035_ = _e365;
if !(_e365) {
phi_1035_ = _e317;
}
let _e368 = phi_1035_;
phi_4341_ = (abs((fract(((_e355 * 0.25f) + 0.5f)) - 0.5f)) * 4f);
if _e368 {
let _e369 = id[1u];
let _e374 = ltRib;
if (((_e364 < 0f) || (_e374 > 0f)) || (_e316 < 1f)) {
phi_4340_ = 9f;
} else {
phi_4340_ = (1f + (((abs((fract((((_e369 + 0.5f) / (4f * _e316)) + 0.5f)) - 0.5f)) - 0.06f) - (0.125f / _e316)) * 30f));
}
let _e389 = phi_4340_;
phi_4341_ = _e389;
}
let _e391 = phi_4341_;
phi_4343_ = clamp((_e347 * (0.7f + (0.6f * _e349))), 0f, 1f);
if (_e391 < 0.5f) {
phi_4343_ = 0f;
}
let _e394 = phi_4343_;
let _e396 = sqrt(_e394);
let _e400 = (abs(_e324) - (vec2<f32>(0.2f, 0.36f) * (0.35f + (0.65f * _e396))));
b = _e400;
let _e404 = b[0u];
let _e406 = b[1u];
let _e410 = ((length(max(_e400, vec2<f32>(0f, 0f))) + min(max(_e404, _e406), 0f)) - 0.06f);
let _e413 = given.uOwn[2i];
phi_4347_ = _e410;
if (_e413 > 0f) {
phi_4347_ = mix(_e410, (length(_e324) - (0.44f * (0.3f + (0.7f * _e396)))), _e413);
}
let _e422 = phi_4347_;
phi_4349_ = _e422;
if (_e413 < 0f) {
let _e425 = f[0u];
phi_4349_ = mix(_e422, (abs(_e425) - (0.16f * (0.25f + (0.75f * _e396)))), -(_e413));
}
let _e434 = phi_4349_;
let _e435 = (*soft);
let _e436 = (*soft);
let _e439 = (*soft);
let _e441 = max(_e434, 0f);
let _e448 = m[3u];
param_6 = (_e345.xyz / vec3(max(_e448, 0.001f)));
param_7 = 1.7f;
let _e452 = rich_f((&param_6), (&param_7));
let _e453 = id[1u];
let _e456 = given.uLoop;
let _e474 = given.uKind[4i];
param_8 = _e474;
param_9 = 1.6f;
let _e475 = rich_f((&param_8), (&param_9));
let _e476 = (*z);
let _e477 = gPulse;
let _e485 = given.uHits;
let _e489 = (*z);
let _e490 = gCuePulse;
let _e498 = given.uCue;
return ((((_e452 * (0.012f + ((_e394 * _e394) * (0.75f + (1.5f * exp(-(pow((((fract((((_e453 / _e335) - _e456) + 0.5f)) - 0.5f) * _e335) * 0.5f), 2f)))))))) + (((_e475 * exp(-(pow(((_e476 - _e477) * 1.2f), 2f)))) * _e485) * 1.2f)) + (((vec3<f32>(0.8f, 0.9f, 1f) * exp(-(pow(((_e489 - _e490) * 0.8f), 2f)))) * _e498) * 1.2f)) * (smoothstep(_e435, -(_e436), _e434) + ((_e439 * 0.6f) * exp((_e441 * -6f)))));
}
fn ltBead_f(zr: ptr<function, f32>) -> f32 {
var phi_4322_: f32;
let _e298 = ltRib;
if (_e298 > 0f) {
let _e300 = (*zr);
phi_4322_ = smoothstep(0.17f, 0.07f, (_e300 * 0.5f));
} else {
phi_4322_ = 0f;
}
let _e304 = phi_4322_;
let _e305 = (*zr);
let _e307 = (*zr);
let _e312 = ltRib;
let _e317 = given.uOwn[6i];
let _e322 = ltRib;
return ((((0.02f * exp(((-(_e305) * _e307) * 900f))) * (1f - _e312)) * (1f - max(-(_e317), 0f))) + ((0.17f * _e322) * _e304));
}
fn ltStep_f() -> f32 {
let _e297 = ltRib;
return exp2(_e297);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e298 = (*a);
let _e299 = cos(_e298);
let _e300 = (*a);
let _e301 = sin(_e300);
return mat2x2<f32>(vec2<f32>(_e299, -(_e301)), vec2<f32>(_e301, _e299));
}
fn path_f(z_1: ptr<function, f32>) -> vec2<f32> {
let _e298 = (*z_1);
let _e302 = (*z_1);
let _e307 = (*z_1);
let _e311 = (*z_1);
let _e318 = given.uVar;
let _e323 = given.uOwn[5i];
let _e333 = given.uOwn[4i];
return (((vec2<f32>(((sin((_e298 * 0.19f)) * 0.55f) + (sin((_e302 * 0.071f)) * 0.6f)), ((cos((_e307 * 0.153f)) * 0.4f) + (sin((_e311 * 0.047f)) * 0.3f))) * mix(1f, 1.5f, _e318)) * ((1f - max(_e323, 0f)) + (1.5f * max(-(_e323), 0f)))) * vec2<f32>(1f, (1f - clamp((-3f * _e333), 0f, 1f))));
}
fn wallA_f(p_2: ptr<function, vec3<f32>>, w_1: ptr<function, vec2<f32>>, rib: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var param_10: f32;
var param_11: f32;
var b_1: vec2<f32>;
var param_12: f32;
var phi_4323_: f32;
var phi_4331_: f32;
var phi_4326_: f32;
var phi_4327_: f32;
var phi_4328_: f32;
let _e305 = (*p_2);
let _e308 = (*p_2)[2u];
param_10 = _e308;
let _e309 = path_f((&param_10));
q_1 = (_e305.xy - _e309);
let _e311 = ltUp;
if (_e311 < 1f) {
let _e313 = (*p_2)[2u];
let _e317 = given.uOwn[5i];
let _e324 = given.uTime;
let _e327 = ltUp;
param_11 = ((((_e313 * 0.07f) * (1f + (3f * max(-(_e317), 0f)))) + (_e324 * 0.02f)) * (1f - _e327));
let _e330 = rot_f((&param_11));
let _e331 = q_1;
q_1 = (_e331 * _e330);
}
let _e334 = q_1[0u];
let _e336 = q_1[1u];
let _e337 = atan2(_e334, _e336);
let _e339 = (_e337 * 1.2732395f);
let _e340 = floor(_e339);
let _e342 = ((_e339 - _e340) - 0.5f);
let _e343 = q_1;
let _e346 = (_e342 * 0.7853982f);
let _e349 = (1f - (length(_e343) * cos(_e346)));
let _e350 = tan(_e346);
let _e353 = (*p_2)[2u];
let _e357 = abs((fract((_e353 + 0.5f)) - 0.5f));
let _e360 = given.uOwn[0i];
phi_4323_ = _e349;
if (_e360 > 0f) {
let _e362 = q_1;
phi_4323_ = mix(_e349, (1f - length(_e362)), _e360);
}
let _e367 = phi_4323_;
let _e368 = (_e360 < 0f);
phi_4331_ = _e367;
if _e368 {
let _e369 = q_1;
b_1 = (vec2<f32>(0.86f, 1.08f) - abs(_e369));
let _e373 = b_1[0u];
let _e375 = b_1[1u];
phi_4331_ = mix(_e367, min(_e373, _e375), -(_e360));
}
let _e380 = phi_4331_;
(*rib) = _e357;
let _e381 = ltRib;
phi_4326_ = _e357;
if (_e381 > 0f) {
let _e383 = (*p_2)[2u];
let _e384 = ltStep_f();
let _e390 = ltStep_f();
phi_4326_ = (abs((fract(((_e383 / _e384) + 0.5f)) - 0.5f)) * _e390);
}
let _e393 = phi_4326_;
(*rib) = _e393;
let _e397 = (*p_2)[2u];
(*w_1) = vec2<f32>((((_e340 + 0.5f) + (_e350 * 1.2071067f)) * 4f), (_e397 * 4f));
if _e368 {
let _e400 = q_1[0u];
let _e403 = q_1[1u];
if ((abs(_e400) * 1.08f) > (abs(_e403) * 0.86f)) {
let _e407 = q_1[0u];
let _e409 = q_1[1u];
phi_4328_ = (sign(_e407) * (2f - (1.3f * _e409)));
} else {
let _e413 = q_1[1u];
if (_e413 > 0f) {
let _e415 = q_1[0u];
phi_4327_ = (_e415 * 0.7f);
} else {
let _e417 = q_1[0u];
let _e420 = q_1[0u];
phi_4327_ = ((sign(_e417) * 4f) - (_e420 * 0.7f));
}
let _e424 = phi_4327_;
phi_4328_ = _e424;
}
let _e426 = phi_4328_;
let _e428 = (*w_1)[0u];
(*w_1)[0u] = mix(_e428, (_e426 * 4f), -(_e360));
}
let _e434 = given.uOwn[6i];
if (_e434 != 0f) {
param_12 = _e393;
let _e436 = ltBead_f((&param_12));
return (_e380 - _e436);
}
return (_e380 - (0.02f * exp(((-(_e393) * _e393) * 900f))));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e298 = (*k_1);
(*k_1) = clamp(_e298, 0f, 4f);
let _e300 = (*k_1);
let _e302 = i32(floor(_e300));
let _e305 = given.uKind[_e302];
let _e310 = given.uKind[min((_e302 + 1i), 4i)];
let _e311 = (*k_1);
return mix(_e305, _e310, vec3(fract(_e311)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e298 = (*x);
let _e300 = (clamp(_e298, 0f, 1f) * 15f);
let _e302 = i32(floor(_e300));
let _e305 = given.uBands[_e302];
let _e310 = given.uBands[min((_e302 + 1i), 15i)];
return mix(_e305, _e310, fract(_e300));
}
fn ribA_f(z_2: ptr<function, f32>) -> vec3<f32> {
var param_13: f32;
var param_14: f32;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: f32;
var phi_4357_: f32;
let _e304 = ltRib;
if (_e304 > 0f) {
let _e306 = (*z_2);
let _e307 = ltStep_f();
phi_4357_ = ((_e306 / _e307) + 0.5f);
} else {
let _e310 = (*z_2);
phi_4357_ = (_e310 + 0.5f);
}
let _e313 = phi_4357_;
let _e314 = floor(_e313);
let _e318 = (_e314 - (floor((_e314 / 16f)) * 16f));
param_13 = (_e318 * 0.06666667f);
let _e320 = band_f((&param_13));
param_14 = (_e318 * 0.26666668f);
let _e322 = kindColour_f((&param_14));
param_15 = _e322;
param_16 = 1.45f;
let _e323 = rich_f((&param_15), (&param_16));
let _e330 = given.uKind[4i];
param_17 = _e330;
param_18 = 1.5f;
let _e331 = rich_f((&param_17), (&param_18));
let _e333 = (*z_2);
let _e334 = gPulse;
let _e342 = given.uHits;
let _e347 = (*z_2);
let _e348 = gCuePulse;
let _e356 = given.uCue;
let _e361 = ltPale;
let _e362 = ltRock;
let _e366 = given.uOwn[6i];
let _e368 = max(-(_e366), 0f);
return (((((_e323 * (0.07f + ((2.4f * _e320) * _e320))) + ((((_e331 + vec3<f32>(0.7f, 0.7f, 0.7f)) * exp(-(pow(((_e333 - _e334) * 1.2f), 2f)))) * sqrt(_e342)) * 4f)) + (((vec3<f32>(1f, 1f, 1f) * exp(-(pow(((_e347 - _e348) * 0.8f), 2f)))) * sqrt(_e356)) * 4f)) * (1f - (0.75f * max(max(_e361, _e362), _e368)))) * (1f - _e368));
}
fn lightA_f(pos: ptr<function, vec3<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_19: vec3<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
let _e306 = (*pos);
param_19 = _e306;
let _e307 = wallA_f((&param_19), (&param_20), (&param_21));
let _e308 = param_20;
let _e309 = param_21;
let _e310 = (*soft_1);
let _e315 = (*pos)[2u];
param_22 = _e315;
let _e316 = ribA_f((&param_22));
param_23 = _e308;
let _e323 = (*pos)[2u];
param_24 = _e323;
let _e324 = (*soft_1);
param_25 = _e324;
let _e325 = lampA_f((&param_23), (&param_24), (&param_25));
return ((_e316 * (smoothstep((0.02f + (_e310 * 0.3f)), 0.008f, _e309) + (0.1f * exp((_e309 * -12f))))) + _e325);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
let _e300 = (*p_3);
param_26 = _e300;
let _e301 = hash21_f((&param_26));
let _e302 = (*p_3);
param_27 = ((_e302 + vec2(_e301)) + vec2<f32>(17.3f, 17.3f));
let _e306 = hash21_f((&param_27));
return vec2<f32>(_e301, _e306);
}
fn ltSkyOf_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e301 = (*rd)[1u];
let _e304 = clamp(((_e301 * 1.1f) + 0.12f), 0f, 1f);
let _e307 = given.uKind[1i];
let _e312 = given.uKind[0i];
let _e318 = ltPale;
let _e321 = (*rd);
let _e324 = (*rd)[2u];
let _e329 = ((_e321.xy / vec2((abs(_e324) + 0.4f))) * 34f);
let _e330 = floor(_e329);
param_28 = _e330;
let _e331 = hash21_f((&param_28));
let _e332 = ltPale;
param_29 = (_e330 + vec2<f32>(3f, 3f));
let _e341 = hash22_f((&param_29));
return ((mix(((_e307 * _e307) * 1.1f), ((_e312 * _e312) * 0.6f), vec3(smoothstep(0f, 0.8f, _e304))) * mix(0.35f, 1.5f, _e318)) + vec3((((((1f - _e332) * 0.5f) * step(0.94f, _e331)) * _e304) * smoothstep(0.14f, 0f, length(((fract(_e329) - vec2<f32>(0.3f, 0.3f)) - (_e341 * 0.4f)))))));
}
fn wallB_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var q_2: vec2<f32>;
var param_30: f32;
var phi_4358_: f32;
var phi_4359_: f32;
var phi_4360_: f32;
var phi_4361_: f32;
var phi_4362_: f32;
var phi_4363_: f32;
let _e300 = (*p_4);
let _e303 = (*p_4)[2u];
param_30 = _e303;
let _e304 = path_f((&param_30));
let _e305 = (_e300.xy - _e304);
q_2 = _e305;
let _e307 = q_2[0u];
let _e309 = q_2[1u];
let _e310 = atan2(_e307, _e309);
let _e311 = (*p_4)[2u];
let _e313 = (_e310 * 3f);
let _e322 = (_e310 * 5f);
let _e329 = (_e310 * 2f);
let _e337 = (((0.2f * sin(((_e313 + (_e311 * 0.8f)) + (1.7f * sin((_e311 * 0.37f)))))) + (0.11f * sin((_e322 - (_e311 * 1.9f))))) + ((0.07f * sin(((_e311 * 4.1f) + _e329))) * sin(((_e310 * 7f) + _e311))));
let _e340 = given.uOwn[0i];
phi_4358_ = _e337;
if (_e340 > 0f) {
phi_4358_ = (_e337 * (1f - (0.85f * _e340)));
}
let _e346 = phi_4358_;
phi_4359_ = _e346;
if (_e340 < 0f) {
phi_4359_ = mix(_e346, ((0.42f * sin((_e313 + (0.5f * _e311)))) + (0.2f * sin(((_e322 - (1.1f * _e311)) + sin((_e311 * 0.5f)))))), -(_e340));
}
let _e363 = phi_4359_;
let _e366 = given.uOwn[1i];
phi_4360_ = _e363;
if (_e366 > 0f) {
phi_4360_ = mix(_e363, (((0.5f * _e363) + (0.11f * sin(((_e310 * 11f) + (1.5f * sin((_e311 * 0.6f))))))) + (0.05f * sin(((_e310 * 22f) + _e311)))), _e366);
}
let _e384 = phi_4360_;
phi_4361_ = _e384;
if (_e366 < 0f) {
phi_4361_ = mix(_e384, ((0.26f * sin(((_e329 + (_e311 * 0.5f)) + sin((_e311 * 0.3f))))) + (0.1f * sin(((_e311 * 1.1f) + _e310)))), -(_e366));
}
let _e401 = phi_4361_;
let _e402 = ltRib;
phi_4362_ = _e401;
if (_e402 > 0f) {
let _e414 = ltRib;
phi_4362_ = mix(_e401, (((0.4f * _e401) - (0.3f * pow((0.5f + (0.5f * cos(((_e311 * 3f) + _e310)))), 4f))) + 0.1f), _e414);
}
let _e417 = phi_4362_;
let _e419 = given.uLow;
let _e423 = given.uTime;
let _e435 = sin(((_e311 * 9f) + (2.5f * sin((_e313 + (_e311 * 0.3f))))));
let _e437 = ((_e417 + ((0.06f * _e419) * sin(((_e311 * 1.4f) - (_e423 * 1.3f))))) + (0.022f * _e435));
let _e440 = given.uOwn[6i];
phi_4363_ = _e437;
if (_e440 < 0f) {
phi_4363_ = (_e437 + ((_e440 * 0.022f) * _e435));
}
let _e446 = phi_4363_;
let _e449 = ltRib;
return (((1.05f + _e446) - length(_e305)) * (0.62f - (0.17f * max(_e449, max(-(_e340), max(_e366, 0f))))));
}
fn hash31_f(p_5: ptr<function, vec3<f32>>) -> f32 {
let _e298 = (*p_5);
(*p_5) = fract((_e298 * 0.1031f));
let _e301 = (*p_5);
let _e302 = (*p_5);
let _e306 = (*p_5);
(*p_5) = (_e306 + vec3(dot(_e301, (_e302.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e310 = (*p_5)[0u];
let _e312 = (*p_5)[1u];
let _e315 = (*p_5)[2u];
return fract(((_e310 + _e312) * _e315));
}
fn noise_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
let _e307 = (*p_6);
let _e308 = floor(_e307);
let _e309 = (*p_6);
let _e310 = fract(_e309);
f_1 = ((_e310 * _e310) * (vec3<f32>(3f, 3f, 3f) - (_e310 * 2f)));
param_31 = _e308;
let _e315 = hash31_f((&param_31));
param_32 = (_e308 + vec3<f32>(1f, 0f, 0f));
let _e317 = hash31_f((&param_32));
let _e319 = f_1[0u];
param_33 = (_e308 + vec3<f32>(0f, 1f, 0f));
let _e322 = hash31_f((&param_33));
param_34 = (_e308 + vec3<f32>(1f, 1f, 0f));
let _e324 = hash31_f((&param_34));
let _e325 = f_1[0u];
let _e328 = f_1[1u];
param_35 = (_e308 + vec3<f32>(0f, 0f, 1f));
let _e331 = hash31_f((&param_35));
param_36 = (_e308 + vec3<f32>(1f, 0f, 1f));
let _e333 = hash31_f((&param_36));
let _e334 = f_1[0u];
param_37 = (_e308 + vec3<f32>(0f, 1f, 1f));
let _e337 = hash31_f((&param_37));
param_38 = (_e308 + vec3<f32>(1f, 1f, 1f));
let _e339 = hash31_f((&param_38));
let _e340 = f_1[0u];
let _e342 = f_1[1u];
let _e345 = f_1[2u];
return mix(mix(mix(_e315, _e317, _e319), mix(_e322, _e324, _e325), _e328), mix(mix(_e331, _e333, _e334), mix(_e337, _e339, _e340), _e342), _e345);
}
fn fbm_f(p_7: ptr<function, vec3<f32>>) -> f32 {
var param_39: vec3<f32>;
var phi_4321_: f32;
var phi_4320_: f32;
var phi_4319_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4321_ = 0.5f;
phi_4320_ = 0f;
phi_4319_ = 0i;
loop {
let _e300 = phi_4321_;
let _e302 = phi_4320_;
let _e304 = phi_4319_;
local = _e302;
if (_e304 < 4i) {
let _e306 = (*p_7);
param_39 = _e306;
let _e307 = noise_f((&param_39));
let _e310 = (*p_7);
(*p_7) = ((_e310 * 2.03f) + vec3<f32>(3.7f, 3.7f, 3.7f));
local_1 = (_e300 * 0.5f);
local_2 = (_e302 + (_e300 * _e307));
continue;
} else {
break;
}
continuing {
let _e319 = local_1;
phi_4321_ = _e319;
let _e322 = local_2;
phi_4320_ = _e322;
phi_4319_ = (_e304 + 1i);
}
}
let _e316 = local;
return _e316;
}
fn mapd_f(p_8: ptr<function, vec3<f32>>) -> f32 {
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: f32;
let _e303 = given.uVar;
if (_e303 > 0.5f) {
let _e305 = (*p_8);
param_40 = _e305;
let _e306 = wallB_f((&param_40));
return _e306;
}
let _e307 = (*p_8);
param_41 = _e307;
let _e308 = wallA_f((&param_41), (&param_42), (&param_43));
return _e308;
}
fn ltStuff_f(was: ptr<function, vec3<f32>>, pos_1: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, ld: ptr<function, vec3<f32>>, glow: ptr<function, vec3<f32>>, tint: ptr<function, vec3<f32>>, endCol: ptr<function, vec3<f32>>, t: ptr<function, f32>, joint: ptr<function, f32>) -> vec3<f32> {
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var phi_4392_: vec3<f32>;
var phi_4393_: vec3<f32>;
let _e313 = (*was);
let _e314 = (*pos_1);
let _e315 = (*n);
param_44 = (_e314 + (_e315 * 0.4f));
let _e318 = mapd_f((&param_44));
let _e321 = (*pos_1);
let _e322 = (*n);
param_45 = (_e321 + (_e322 * 0.12f));
let _e325 = mapd_f((&param_45));
let _e330 = (clamp((_e318 * 2.7777777f), 0f, 1f) * (0.35f + (0.65f * clamp((_e325 * 9.090909f), 0f, 1f))));
let _e331 = ltPale;
phi_4392_ = _e313;
if (_e331 > 0f) {
let _e334 = (*n)[1u];
let _e336 = (0.5f + (0.5f * _e334));
let _e337 = (*pos_1);
param_46 = (_e337 * 6f);
let _e339 = noise_f((&param_46));
let _e340 = (*tint);
let _e351 = (mix(vec3<f32>(0.97f, 0.95f, 0.92f), (_e340 * (0.6f + (0.5f * _e330))), vec3((0.55f + (0.45f * (1f - _e330))))) * (0.94f + (0.1f * _e339)));
let _e355 = (*n);
let _e356 = (*ld);
let _e362 = (*n)[0u];
let _e368 = (*n);
let _e369 = (*rd_1);
let _e378 = given.uLevel;
let _e385 = (*joint);
let _e390 = (*glow)[0u];
let _e392 = (*glow)[1u];
let _e394 = (*glow)[2u];
let _e402 = (*glow);
let _e405 = ltPale;
phi_4392_ = mix(_e313, (((((((_e351 * _e351) * ((((0.05f + ((0.42f * _e336) * _e336)) + (0.6f * clamp(dot(_e355, _e356), 0f, 1f))) + (0.5f * clamp(((0.8f * _e362) - 0.1f), 0f, 1f))) + (0.16f * clamp(dot(_e368, -(_e369)), 0f, 1f)))) * (1.9f + (0.3f * _e378))) * (0.24f + (0.76f * _e330))) * (1f - (0.35f * _e385))) * (1f - (0.85f * clamp((max(_e390, max(_e392, _e394)) * 1.3f), 0f, 1f)))) + (_e402 * 0.75f)), vec3(_e405));
}
let _e409 = phi_4392_;
let _e410 = ltRock;
phi_4393_ = _e409;
if (_e410 > 0f) {
let _e412 = (*pos_1);
let _e413 = (_e412 * 2.6f);
param_47 = _e413;
let _e414 = fbm_f((&param_47));
let _e415 = (*ld);
param_48 = ((_e413 + (_e415 * 0.12f)) + vec3<f32>(0f, 0.05f, 0f));
let _e419 = fbm_f((&param_48));
let _e420 = (*pos_1);
param_49 = (_e420 * 19f);
let _e422 = noise_f((&param_49));
let _e423 = (*joint);
let _e429 = (*tint);
let _e437 = (*n);
let _e438 = (*ld);
let _e450 = (*n);
let _e451 = (*rd_1);
let _e457 = (*endCol);
let _e460 = (*glow);
let _e464 = (*glow);
let _e466 = given.uVar;
let _e471 = ltRock;
phi_4393_ = mix(_e409, (((((_e429 * ((1f - (0.7f * _e423)) * (0.25f + (0.75f * _e330)))) * (0.3f + (0.8f * _e414))) * (0.7f + (0.5f * _e422))) * (((vec3<f32>(0.25f, 0.25f, 0.25f) + _e457) * ((0.05f + ((0.55f * clamp((0.25f + (0.75f * dot(_e437, _e438))), 0f, 1f)) * clamp((1f + (5f * (_e414 - _e419))), 0f, 1f))) + (0.1f * clamp(dot(_e450, -(_e451)), 0f, 1f)))) + (_e460 * 1.6f))) + (_e464 * select(0.22f, 0.65f, (_e466 > 0.5f)))), vec3(_e471));
}
let _e475 = phi_4393_;
return _e475;
}
fn veinsB_f(p_9: ptr<function, vec3<f32>>, fine: ptr<function, f32>) -> vec3<f32> {
var q_3: vec2<f32>;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: f32;
var phi_4364_: f32;
var phi_4365_: f32;
var phi_4367_: vec3<f32>;
var phi_4366_: i32;
var phi_4370_: f32;
var phi_4371_: f32;
var phi_4372_: f32;
var phi_4373_: f32;
var phi_4374_: f32;
var phi_4381_: f32;
var phi_4382_: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e303 = (*p_9);
let _e306 = (*p_9)[2u];
param_50 = _e306;
let _e307 = path_f((&param_50));
q_3 = (_e303.xy - _e307);
let _e310 = q_3[0u];
let _e312 = q_3[1u];
let _e313 = atan2(_e310, _e312);
let _e314 = (*p_9)[2u];
let _e317 = given.uOwn[1i];
if (_e317 == 0f) {
phi_4364_ = 1f;
} else {
phi_4364_ = exp2(_e317);
}
let _e321 = phi_4364_;
if (_e317 < 0f) {
phi_4365_ = exp2((1.5f * _e317));
} else {
phi_4365_ = 1f;
}
let _e326 = phi_4365_;
phi_4367_ = vec3<f32>(0f, 0f, 0f);
phi_4366_ = 0i;
loop {
let _e329 = phi_4367_;
let _e331 = phi_4366_;
local_3 = _e329;
if (_e331 < 5i) {
let _e333 = f32(_e331);
if (_e331 == 0i) {
let _e336 = given.uDrone;
phi_4373_ = _e336;
} else {
if (_e331 == 1i) {
let _e339 = given.uPad;
phi_4372_ = _e339;
} else {
if (_e331 == 2i) {
let _e342 = given.uTexture;
phi_4371_ = _e342;
} else {
if (_e331 == 3i) {
let _e345 = given.uPhrase;
phi_4370_ = _e345;
} else {
let _e347 = given.uHits;
phi_4370_ = _e347;
}
let _e349 = phi_4370_;
phi_4371_ = _e349;
}
let _e351 = phi_4371_;
phi_4372_ = _e351;
}
let _e353 = phi_4372_;
phi_4373_ = _e353;
}
let _e355 = phi_4373_;
let _e362 = (_e333 * 1.3f);
let _e364 = (0.13f * _e333);
let _e378 = ((((_e313 * (2f + (_e333 - (floor((_e333 / 3f)) * 3f)))) + _e362) + (1.6f * sin(((_e314 * (0.5f + _e364)) + (_e333 * 2.1f))))) + (0.5f * sin((((_e314 * 2.3f) + (_e313 * 3f)) + _e333))));
let _e389 = abs(sin(((_e378 * 0.5f) + ((0.5f * _e314) * ((_e333 - (floor((_e333 / 2f)) * 2f)) - 0.5f)))));
phi_4374_ = _e389;
if (_e317 > 0f) {
phi_4374_ = mix(_e389, abs(sin(((_e378 * 1.5f) + _e333))), _e317);
}
let _e397 = phi_4374_;
let _e400 = given.uOwn[2i];
phi_4381_ = _e397;
if (_e400 < 0f) {
phi_4381_ = mix(_e397, (abs(sin(((((1.1f * _e314) * (1f + _e364)) + _e362) + (0.35f * sin(((_e313 * 2f) + _e333)))))) * 1.4f), -(_e400));
}
let _e417 = phi_4381_;
let _e420 = given.uTime;
let _e429 = (0.5f + (0.5f * sin((((_e314 * 1.7f) - (_e420 * (1.1f + (0.2f * _e333)))) + (_e333 * 1.9f)))));
let _e432 = given.uKind[_e331];
param_51 = _e432;
param_52 = 1.8f;
let _e433 = rich_f((&param_51), (&param_52));
let _e439 = (*fine);
let _e440 = (*fine);
if (_e400 > 0f) {
let _e458 = (*fine);
phi_4382_ = mix(1f, (2.2f * smoothstep(0.1f, 0.85f, sin(((((_e314 * 11f) * _e321) + (_e333 * 2f)) + (2f * sin((_e313 * 2f))))))), (_e400 * smoothstep(1.5f, 0.2f, _e458)));
} else {
phi_4382_ = 1f;
}
let _e463 = phi_4382_;
local_4 = (_e329 + (((_e433 * (0.04f + (((1.6f * _e355) * _e429) * _e429))) * (_e439 / (_e440 + ((_e417 * _e417) * (90f * _e326))))) * _e463));
continue;
} else {
break;
}
continuing {
let _e497 = local_4;
phi_4367_ = _e497;
phi_4366_ = (_e331 + 1i);
}
}
let _e467 = gPulse;
let _e475 = given.uHits;
let _e479 = local_3;
let _e481 = gCuePulse;
let _e489 = given.uCue;
return ((_e479 + (((vec3<f32>(1f, 0.6f, 0.45f) * exp(-(pow(((_e314 - _e467) * 1.1f), 2f)))) * _e475) * 0.5f)) + (((vec3<f32>(1f, 0.85f, 0.7f) * exp(-(pow(((_e314 - _e481) * 0.8f), 2f)))) * _e489) * 0.5f));
}
fn noise_ff(p_10: ptr<function, vec2<f32>>) -> f32 {
var f_2: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
let _e303 = (*p_10);
let _e304 = floor(_e303);
let _e305 = (*p_10);
let _e306 = fract(_e305);
f_2 = ((_e306 * _e306) * (vec2<f32>(3f, 3f) - (_e306 * 2f)));
param_53 = _e304;
let _e311 = hash21_f((&param_53));
param_54 = (_e304 + vec2<f32>(1f, 0f));
let _e313 = hash21_f((&param_54));
let _e315 = f_2[0u];
param_55 = (_e304 + vec2<f32>(0f, 1f));
let _e318 = hash21_f((&param_55));
param_56 = (_e304 + vec2<f32>(1f, 1f));
let _e320 = hash21_f((&param_56));
let _e321 = f_2[0u];
let _e324 = f_2[1u];
return mix(mix(_e311, _e313, _e315), mix(_e318, _e320, _e321), _e324);
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var param_57: f32;
var ta: vec3<f32>;
var param_58: f32;
var pr: vec2<f32>;
var param_59: f32;
var rd_2: vec3<f32>;
var param_60: f32;
var param_61: vec3<f32>;
var pos_2: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: vec3<f32>;
var w_2: vec2<f32>;
var param_100: vec3<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var m_1: vec4<f32>;
var param_103: vec2<f32>;
var wf: vec2<f32>;
var je: vec2<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: vec3<f32>;
var phi_4395_: f32;
var phi_4394_: i32;
var phi_4415_: bool;
var local_5: f32;
var phi_4414_: bool;
var phi_2438_: bool;
var local_6: f32;
var phi_4417_: bool;
var phi_4403_: bool;
var phi_4400_: f32;
var phi_4412_: bool;
var phi_4401_: bool;
var phi_4399_: f32;
var phi_4407_: vec3<f32>;
var phi_4405_: f32;
var phi_4461_: f32;
var phi_4502_: vec3<f32>;
var phi_4500_: vec3<f32>;
var phi_2854_: bool;
var phi_4511_: vec3<f32>;
var phi_4540_: vec3<f32>;
var phi_4522_: f32;
var phi_4521_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var phi_4539_: vec3<f32>;
var phi_4549_: vec3<f32>;
var phi_4547_: vec3<f32>;
var phi_4558_: vec3<f32>;
var phi_4559_: f32;
var phi_4428_: vec3<f32>;
var phi_4424_: f32;
var phi_4423_: i32;
var local_10: f32;
var local_11: f32;
var phi_4435_: f32;
var local_12: f32;
var local_13: f32;
var phi_4453_: vec3<f32>;
var phi_4467_: vec3<f32>;
var phi_4466_: vec3<f32>;
var phi_4464_: f32;
var phi_4479_: vec3<f32>;
var phi_4477_: vec3<f32>;
var phi_4489_: f32;
var phi_4490_: vec3<f32>;
var phi_4497_: vec3<f32>;
var phi_4562_: vec3<f32>;
var phi_4569_: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
let _e373 = given.uVar;
let _e374 = (_e373 > 0.5f);
let _e377 = given.uOwn[3i];
ltPale = max(_e377, 0f);
ltRock = max(-(_e377), 0f);
let _e383 = given.uOwn[4i];
ltSky = max(_e383, 0f);
ltWater = max(-(_e383), 0f);
let _e389 = given.uOwn[6i];
ltRib = max(_e389, 0f);
let _e393 = given.uOwn[0i];
let _e396 = ltSky;
let _e397 = ltWater;
ltUp = max(max(-(_e393), 0f), max(_e396, _e397));
let _e400 = abs(_e393);
let _e403 = given.uOwn[1i];
let _e404 = abs(_e403);
let _e408 = given.uOwn[2i];
let _e417 = given.uOwn[5i];
let _e424 = given.uOwn[7i];
ltDyed = clamp((3f * (((((((_e400 + _e404) + abs(_e408)) + abs(_e377)) + abs(_e383)) + abs(_e417)) + abs(_e389)) + abs(_e424))), 0f, 1f);
let _e429 = max(_e424, 0f);
let _e431 = max(-(_e424), 0f);
let _e433 = given.uTravel;
let _e434 = (_e433 * 1.6f);
param_57 = _e434;
let _e435 = path_f((&param_57));
ro = vec3<f32>(_e435.x, _e435.y, _e434);
let _e439 = (_e434 + 2.2f);
param_58 = _e439;
let _e440 = path_f((&param_58));
let _e443 = vec3<f32>(_e440.x, _e440.y, _e439);
ta = _e443;
let _e444 = ro;
let _e447 = mix(_e444.xy, _e443.xy, vec2<f32>(0.15f, 0.15f));
ro[0u] = _e447.x;
ro[1u] = _e447.y;
if !(_e374) {
let _e453 = ro[1u];
ro[1u] = (_e453 - 0.42f);
let _e456 = ta[1u];
ta[1u] = (_e456 - 0.2f);
}
let _e458 = ta;
let _e459 = ro;
let _e461 = normalize((_e458 - _e459));
let _e463 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e461));
let _e466 = given.uTime;
let _e470 = ltUp;
param_59 = ((0.12f * sin((_e466 * 0.11f))) * (1f - (0.8f * _e470)));
let _e474 = rot_f((&param_59));
let _e475 = (*p_11);
pr = (_e474 * _e475);
let _e477 = max(_e417, 0f);
let _e482 = pr[0u];
let _e486 = pr[1u];
let _e489 = normalize((((_e461 * (0.55f + (0.75f * _e477))) + (_e463 * _e482)) + (cross(_e461, _e463) * _e486)));
rd_2 = _e489;
let _e490 = (_e434 + 1f);
let _e492 = given.uHits;
gPulse = (_e490 + ((1f - _e492) * 13f));
let _e497 = given.uCue;
gCuePulse = (_e490 + ((1f - _e497) * 22f));
let _e501 = (_e434 + 30f);
param_60 = _e501;
let _e502 = path_f((&param_60));
let _e505 = vec3<f32>(_e502.x, _e502.y, _e501);
let _e506 = ro;
let _e510 = clamp(dot(_e489, normalize((_e505 - _e506))), 0f, 1f);
phi_4395_ = 0.05f;
phi_4394_ = 0i;
loop {
let _e512 = phi_4395_;
let _e514 = phi_4394_;
local_5 = _e512;
local_6 = _e512;
local_15 = _e512;
local_16 = _e512;
phi_4415_ = false;
if (_e514 < 48i) {
let _e516 = ro;
param_61 = (_e516 + (_e489 * _e512));
let _e519 = mapd_f((&param_61));
if (_e519 < (0.003f * (1f + _e512))) {
phi_4415_ = true;
break;
}
if (_e512 > 30f) {
phi_4415_ = false;
break;
}
local_14 = (_e512 + (_e519 * 0.95f));
continue;
} else {
break;
}
continuing {
let _e1335 = local_14;
phi_4395_ = _e1335;
phi_4394_ = (_e514 + 1i);
}
}
let _e528 = phi_4415_;
let _e530 = local_5;
phi_4414_ = _e528;
if (_e530 < 30f) {
phi_4414_ = true;
}
let _e533 = phi_4414_;
let _e534 = ltWater;
let _e535 = (_e534 > 0f);
phi_2438_ = _e535;
if _e535 {
let _e537 = rd_2[1u];
phi_2438_ = (_e537 < 0f);
}
let _e540 = phi_2438_;
phi_4412_ = _e533;
phi_4401_ = false;
let _e1351 = local_16;
phi_4399_ = _e1351;
if _e540 {
let _e542 = ltWater;
let _e547 = ro[1u];
let _e550 = rd_2[1u];
let _e551 = ((-(mix(1.5f, select(0.72f, 0.5f, _e374), clamp((3f * _e542), 0f, 1f))) - _e547) / _e550);
let _e554 = local_6;
phi_4417_ = _e533;
phi_4403_ = false;
let _e1346 = local_15;
phi_4400_ = _e1346;
if ((_e551 > 0f) && (_e551 < _e554)) {
phi_4417_ = true;
phi_4403_ = true;
phi_4400_ = _e551;
}
let _e558 = phi_4417_;
let _e560 = phi_4403_;
let _e562 = phi_4400_;
phi_4412_ = _e558;
phi_4401_ = _e560;
phi_4399_ = _e562;
}
let _e564 = phi_4412_;
let _e566 = phi_4401_;
let _e568 = phi_4399_;
let _e569 = ro;
let _e571 = (_e569 + (_e489 * _e568));
pos_2 = _e571;
let _e574 = (vec2<f32>(0.004f, -0.004f) * (1f + (_e568 * 0.3f)));
let _e575 = _e574.xyy;
param_62 = (_e571 + _e575);
let _e577 = mapd_f((&param_62));
let _e579 = _e574.yyx;
param_63 = (_e571 + _e579);
let _e581 = mapd_f((&param_63));
let _e584 = _e574.yxy;
param_64 = (_e571 + _e584);
let _e586 = mapd_f((&param_64));
let _e589 = _e574.xxx;
param_65 = (_e571 + _e589);
let _e591 = mapd_f((&param_65));
let _e596 = normalize((_e505 - _e571));
phi_4407_ = normalize(((((_e575 * _e577) + (_e579 * _e581)) + (_e584 * _e586)) + (_e589 * _e591)));
if _e566 {
let _e598 = given.uLow;
let _e605 = _e571.xz;
param_66 = ((_e605 * vec2<f32>(4f, 2f)) + vec2((_e466 * 0.21f)));
let _e610 = noise_ff((&param_66));
param_67 = (((_e605 * vec2<f32>(3f, 2.5f)) - vec2((_e466 * 0.17f))) + vec2<f32>(9f, 9f));
let _e617 = noise_ff((&param_67));
phi_4407_ = normalize((vec3<f32>(0f, 1f, 0f) + ((vec3<f32>((_e610 - 0.5f), 0f, (_e617 - 0.5f)) * ((0.006f + (0.012f * _e598)) * exp((_e568 * -0.12f)))) * 6f)));
}
let _e625 = phi_4407_;
let _e626 = ltSky;
phi_4461_ = 0f;
if (_e626 > 0f) {
let _e629 = pos_2[1u];
let _e631 = pos_2[2u];
param_68 = _e631;
let _e632 = path_f((&param_68));
let _e634 = (_e629 - _e632.y);
let _e635 = ltSky;
if _e374 {
let _e639 = pos_2[2u];
let _e642 = pos_2[0u];
param_69 = (_e571.xz * 2.2f);
let _e651 = noise_ff((&param_69));
phi_4405_ = smoothstep(0f, (0.03f + (0.012f * _e568)), (((_e634 - 0.3f) - (0.14f * sin(((_e639 * 0.9f) + (sign(_e642) * 1.2f))))) - (0.16f * _e651)));
} else {
phi_4405_ = smoothstep(-0.4f, -0.15f, _e634);
}
let _e657 = phi_4405_;
phi_4461_ = (_e635 * _e657);
}
let _e660 = phi_4461_;
let _e663 = clamp(dot(_e625, -(_e489)), 0f, 1f);
let _e665 = pow((1f - _e663), 3f);
if _e374 {
let _e667 = given.uTone;
let _e671 = given.uLevel;
let _e675 = given.uSpace;
let _e678 = (mix(vec3<f32>(1f, 0.5f, 0.28f), vec3<f32>(1f, 0.72f, 0.5f), vec3(_e667)) * ((0.5f + (0.9f * _e671)) + (0.4f * _e675)));
let _e679 = ltDyed;
phi_4502_ = _e678;
if (_e679 > 0f) {
let _e683 = given.uKind[3i];
let _e687 = given.uKind[1i];
let _e698 = ltDyed;
phi_4502_ = (mix(_e678, (mix((_e683 * _e683), (_e687 * _e687), vec3((0.35f - (0.2f * _e667)))) * ((0.6f + (0.8f * _e671)) + (0.3f * _e675))), vec3(_e698)) * (1f - (0.85f * _e431)));
}
let _e705 = phi_4502_;
phi_4547_ = vec3<f32>(0f, 0f, 0f);
if _e564 {
let _e707 = clamp(dot(_e625, _e596), 0f, 1f);
let _e708 = reflect(_e489, _e625);
let _e710 = clamp(dot(_e708, _e596), 0f, 1f);
let _e713 = pos_2[2u];
let _e719 = mix(vec3<f32>(0.55f, 0.04f, 0.12f), vec3<f32>(0.3f, 0.05f, 0.42f), vec3((0.5f + (0.5f * sin((_e713 * 0.4f))))));
let _e720 = ltDyed;
phi_4500_ = _e719;
if (_e720 > 0f) {
let _e724 = given.uKind[0i];
let _e728 = given.uKind[1i];
let _e730 = pos_2[2u];
let _e738 = ltDyed;
phi_4500_ = mix(_e719, (mix((_e724 * _e724), (_e728 * _e728), vec3((0.5f + (0.5f * sin((_e730 * 0.4f)))))) * 0.55f), vec3(_e738));
}
let _e742 = phi_4500_;
param_70 = _e571;
param_71 = 0.1f;
let _e743 = veinsB_f((&param_70), (&param_71));
param_72 = _e571;
param_73 = 2.2f;
let _e744 = veinsB_f((&param_72), (&param_73));
let _e764 = pos_2[2u];
let _e765 = gPulse;
let _e771 = pos_2[2u];
let _e772 = gCuePulse;
let _e779 = ((exp(-(pow((_e764 - _e765), 2f))) * _e492) + (exp(-(pow(((_e771 - _e772) * 0.7f), 2f))) * _e497));
let _e784 = (0.25f + (0.75f * _e665));
let _e788 = ((((((_e742 * _e705) * (0.012f + ((0.5f * _e707) * _e707))) + (((_e705 * pow(_e710, 22f)) * 0.5f) + ((_e705 * _e665) * 0.05f))) + (((_e742 + vec3<f32>(0.25f, 0.25f, 0.25f)) * _e744) * 0.55f)) + (_e743 * (0.5f + (0.5f * _e663)))) + ((((_e742 * 1.6f) + vec3<f32>(0.5f, 0.2f, 0.12f)) * _e779) * (_e784 + (0.6f * _e707))));
let _e790 = sqrt((_e742 * vec3<f32>(1.8181818f, 1.8181818f, 1.8181818f)));
let _e791 = ltRib;
let _e793 = max(_e400, max(_e404, _e791));
let _e794 = (_e793 > 0f);
phi_2854_ = _e794;
if _e794 {
let _e795 = ltPale;
let _e796 = ltRock;
phi_2854_ = ((_e795 + _e796) < 1f);
}
let _e800 = phi_2854_;
phi_4511_ = _e788;
if _e800 {
param_74 = (_e571 + (_e625 * 0.4f));
let _e803 = mapd_f((&param_74));
let _e805 = clamp((_e803 * 2.7777777f), 0f, 1f);
phi_4511_ = (_e788 + ((((_e742 * _e793) * (0.03f + (((0.3f * _e805) * _e805) * _e805))) * ((0.35f + (0.65f * clamp(dot(_e625, vec3<f32>(-0.34188172f, 0.91168463f, 0.22792116f)), 0f, 1f))) + _e707)) * exp((_e568 * -0.05f))));
}
let _e824 = phi_4511_;
let _e825 = ltPale;
let _e827 = ltRock;
phi_4540_ = _e824;
if ((_e825 > 0f) || (_e827 > 0f)) {
let _e832 = ltPale;
let _e839 = given.uKind[4i];
let _e843 = pos_2[2u];
param_75 = (_e571 * 0.9f);
let _e846 = noise_f((&param_75));
param_76 = (_e571 * 4f);
let _e850 = noise_f((&param_76));
param_77 = ((_e571 * 1.7f) + vec3<f32>(5f, 5f, 5f));
let _e856 = noise_f((&param_77));
param_78 = _e824;
param_79 = _e571;
param_80 = _e625;
param_81 = _e489;
param_82 = _e596;
param_83 = (((_e743 * 0.9f) + ((_e744 * 0.3f) * (1f - (0.7f * _e832)))) + ((_e839 * _e779) * 0.5f));
param_84 = _e790;
param_85 = _e705;
param_86 = _e568;
param_87 = ((0.8f * smoothstep(0.15f, 0.95f, (sin((((_e843 * 17f) + (6f * _e846)) + (2f * _e850))) * (0.4f + (0.9f * _e856))))) * smoothstep(8f, 1f, _e568));
let _e864 = ltStuff_f((&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
phi_4540_ = _e864;
}
let _e866 = phi_4540_;
phi_4539_ = _e866;
if _e566 {
phi_4522_ = 0.05f;
phi_4521_ = 0i;
loop {
let _e868 = phi_4522_;
let _e870 = phi_4521_;
local_7 = _e868;
local_8 = _e868;
local_9 = _e868;
if (_e870 < 14i) {
param_88 = (_e571 + (_e708 * _e868));
let _e874 = wallB_f((&param_88));
if ((_e874 < 0.01f) || (_e868 > 12f)) {
break;
}
local_17 = (_e868 + _e874);
continue;
} else {
break;
}
continuing {
let _e1362 = local_17;
phi_4522_ = _e1362;
phi_4521_ = (_e870 + 1i);
}
}
let _e881 = local_7;
let _e883 = (_e571 + (_e708 * _e881));
param_89 = _e883;
param_90 = 0.2f;
let _e884 = veinsB_f((&param_89), (&param_90));
let _e885 = ltPale;
param_91 = _e883;
param_92 = 2.2f;
let _e893 = veinsB_f((&param_91), (&param_92));
let _e899 = ltPale;
let _e905 = ltPale;
let _e910 = local_8;
let _e913 = local_9;
let _e921 = given.uKind[4i];
phi_4539_ = (mix(mix((_e742 * 0.1f), (_e790 * 0.5f), vec3((0.6f * _e905))), ((((_e884 * (0.8f - (0.5f * _e885))) + ((_e705 * 0.8f) * pow(_e710, 14f))) + mix(((_e742 * _e893) * 0.6f), (vec3<f32>(0.5f, 0.5f, 0.5f) * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e790 * 0.6f))), vec3(_e899))) * exp((_e913 * -0.1f))), vec3(_e784)) + ((_e921 * _e779) * 0.2f));
}
let _e926 = phi_4539_;
phi_4549_ = _e926;
if (_e660 > 0f) {
param_93 = _e489;
let _e928 = ltSkyOf_f((&param_93));
phi_4549_ = mix(_e926, (_e928 + ((_e743 * 0.14f) * exp((_e568 * -0.3f)))), vec3(_e660));
}
let _e938 = phi_4549_;
phi_4547_ = _e938;
}
let _e940 = phi_4547_;
let _e946 = ltPale;
let _e951 = (1f - exp((((_e568 * -0.085f) * (1f + (0.8f * _e429))) * (1f - (0.35f * _e946)))));
let _e952 = ltPale;
phi_4558_ = _e940;
if (_e952 > 0f) {
let _e957 = ltPale;
phi_4558_ = mix(_e940, ((_e705 * 0.95f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((((_e951 * _e951) * _e957) * 0.85f) * (1f - _e660))));
}
let _e965 = phi_4558_;
phi_4559_ = _e951;
if (_e660 > 0f) {
phi_4559_ = (_e951 * (1f - _e660));
}
let _e970 = phi_4559_;
let _e983 = ltPale;
phi_4562_ = (((_e965 * (1f - _e970)) + ((((_e705 * _e970) * _e970) * 0.6f) * pow(_e510, 5f))) + ((((_e705 * 0.9f) * pow(_e510, 40f)) * _e970) * (1f - (0.6f * _e983))));
} else {
let _e989 = given.uTone;
let _e993 = given.uLevel;
let _e996 = given.uSpace;
let _e997 = (0.3f * _e996);
let _e999 = (mix(vec3<f32>(0.5f, 0.72f, 1f), vec3<f32>(1f, 0.84f, 0.66f), vec3(_e989)) * ((0.35f + _e993) + _e997));
let _e1000 = ltDyed;
phi_4428_ = _e999;
if (_e1000 > 0f) {
let _e1004 = given.uKind[0i];
let _e1008 = given.uKind[3i];
let _e1018 = ltDyed;
phi_4428_ = (mix(_e999, (mix((_e1004 * _e1004), (_e1008 * _e1008), vec3((0.5f + (0.4f * _e989)))) * ((0.5f + (0.9f * _e993)) + _e997)), vec3(_e1018)) * (1f - (0.85f * _e431)));
}
let _e1025 = phi_4428_;
phi_4477_ = vec3<f32>(0f, 0f, 0f);
if _e564 {
let _e1027 = (0.03f + (_e568 * 0.012f));
param_94 = _e571;
param_95 = _e1027;
let _e1028 = lightA_f((&param_94), (&param_95));
let _e1029 = reflect(_e489, _e625);
phi_4424_ = 0.1f;
phi_4423_ = 0i;
loop {
let _e1031 = phi_4424_;
let _e1033 = phi_4423_;
local_10 = _e1031;
local_11 = _e1031;
local_12 = _e1031;
local_13 = _e1031;
if (_e1033 < 14i) {
param_96 = (_e571 + (_e1029 * _e1031));
let _e1037 = mapd_f((&param_96));
if ((_e1037 < 0.01f) || (_e1031 > 12f)) {
break;
}
local_18 = (_e1031 + _e1037);
continue;
} else {
break;
}
continuing {
let _e1375 = local_18;
phi_4424_ = _e1375;
phi_4423_ = (_e1033 + 1i);
}
}
let _e1044 = local_10;
let _e1048 = local_11;
param_97 = (_e571 + (_e1029 * _e1044));
param_98 = (0.08f + (_e1048 * 0.03f));
let _e1051 = lightA_f((&param_97), (&param_98));
let _e1057 = (_e1051 + ((_e1025 * 2f) * pow(clamp(dot(_e1029, _e596), 0f, 1f), 50f)));
if _e566 {
phi_4435_ = 0f;
} else {
let _e1058 = ltPale;
let _e1060 = ltRock;
phi_4435_ = max((_e1058 * 0.85f), _e1060);
}
let _e1063 = phi_4435_;
let _e1068 = local_12;
let _e1071 = local_13;
let _e1073 = exp((_e1071 * -0.08f));
let _e1077 = (_e1028 + (((_e1057 * (0.07f + (0.75f * _e665))) * _e1073) * (1f - _e1063)));
let _e1080 = given.uKind[0i];
let _e1083 = given.uKind[1i];
let _e1085 = pos_2[2u];
let _e1091 = mix(_e1080, _e1083, vec3((0.35f + (0.3f * sin((_e1085 * 0.3f))))));
if _e566 {
let _e1092 = ltSky;
phi_4453_ = _e1057;
if (_e1092 > 0f) {
param_99 = _e1029;
let _e1094 = ltSkyOf_f((&param_99));
let _e1095 = ltSky;
phi_4453_ = mix(_e1057, _e1094, vec3(_e1095));
}
let _e1099 = phi_4453_;
let _e1101 = ltPale;
let _e1106 = ltPale;
phi_4466_ = mix(((_e1080 * _e1080) * mix(0.03f, 0.5f, _e1101)), (((_e1099 * 1.4f) * _e1073) + ((vec3<f32>(0.45f, 0.45f, 0.45f) * _e1106) * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e1091 * 0.6f)))), vec3((0.2f + (0.8f * _e665))));
} else {
let _e1116 = ltPale;
let _e1118 = ltRock;
phi_4467_ = _e1077;
if ((_e1116 > 0f) || (_e1118 > 0f)) {
param_100 = _e571;
let _e1121 = wallA_f((&param_100), (&param_101), (&param_102));
let _e1122 = param_101;
w_2 = _e1122;
let _e1123 = param_102;
let _e1125 = w_2[1u];
let _e1129 = w_2[0u];
param_103 = vec2<f32>(fract((_e1125 * 0.015625f)), min((abs(_e1129) * 0.0625f), 0.99f));
let _e1134 = piece_f((&param_103));
m_1 = _e1134;
wf = (_e1122 * exp2(_e403));
let _e1137 = ltRock;
if (_e1137 > 0f) {
let _e1140 = wf[1u];
let _e1141 = floor(_e1140);
let _e1147 = ltRock;
let _e1150 = wf[0u];
wf[0u] = (_e1150 + ((0.5f * (_e1141 - (floor((_e1141 / 2f)) * 2f))) * _e1147));
}
let _e1152 = wf;
je = (vec2<f32>(0.5f, 0.5f) - abs((fract(_e1152) - vec2<f32>(0.5f, 0.5f))));
let _e1157 = (0.016f * _e568);
let _e1163 = je[0u];
let _e1165 = je[1u];
let _e1171 = ltRock;
param_104 = _e1077;
param_105 = _e571;
param_106 = _e625;
param_107 = _e489;
param_108 = _e596;
param_109 = _e1077;
param_110 = mix(_e1091, (_e1091 * _e1091), vec3(_e1171));
param_111 = _e1025;
param_112 = _e568;
param_113 = (smoothstep((_e1157 + 0.06f), (0.03f - (0.2f * (0.03f + _e1157))), min(_e1163, _e1165)) * smoothstep(14f, 2f, _e568));
let _e1174 = ltStuff_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
let _e1175 = _e1134.xyz;
let _e1178 = m_1[3u];
let _e1181 = ltRock;
let _e1184 = ltPale;
let _e1190 = ltPale;
let _e1191 = ltRock;
let _e1194 = ltRib;
let _e1200 = ltRib;
phi_4467_ = ((_e1174 + (((_e1175 * _e1175) * (0.5f + _e1178)) * (((_e1091 * _e1181) * 0.9f) + vec3((_e1184 * 0.1f))))) * (1f - (((0.35f * max(_e1190, _e1191)) * smoothstep(0.1f, 0f, abs((_e1123 - (0.2f * _e1194))))) * step(0.01f, _e1200))));
}
let _e1206 = phi_4467_;
phi_4466_ = _e1206;
}
let _e1208 = phi_4466_;
phi_4479_ = _e1208;
if (_e660 > 0f) {
param_114 = _e571;
let _e1210 = wallA_f((&param_114), (&param_115), (&param_116));
let _e1211 = param_115;
let _e1212 = param_116;
let _e1213 = ltRib;
if (_e1213 > 0f) {
phi_4464_ = smoothstep(0.3f, 0.2f, _e1212);
} else {
phi_4464_ = (smoothstep(0.03f, 0.015f, _e1212) * (1f - max(-(_e389), 0f)));
}
let _e1222 = phi_4464_;
param_117 = _e489;
let _e1223 = ltSkyOf_f((&param_117));
param_118 = _e1211;
let _e1224 = pos_2[2u];
param_119 = _e1224;
param_120 = _e1027;
let _e1225 = lampA_f((&param_118), (&param_119), (&param_120));
phi_4479_ = mix(_e1208, (_e1223 + _e1225), vec3((_e660 * (1f - _e1222))));
}
let _e1232 = phi_4479_;
phi_4477_ = _e1232;
}
let _e1234 = phi_4477_;
let _e1235 = ltPale;
let _e1242 = (_e1234 * mix(1f, exp((_e568 * -0.075f)), (1f - max(_e660, _e1235))));
let _e1245 = (1f - exp((_e568 * -0.06f)));
let _e1246 = (_e429 > 0f);
phi_4489_ = _e1245;
if _e1246 {
phi_4489_ = mix(_e1245, (1f - exp((_e568 * -0.1f))), _e429);
}
let _e1252 = phi_4489_;
let _e1253 = ltPale;
phi_4490_ = _e1242;
if (_e1253 > 0f) {
let _e1257 = ltPale;
phi_4490_ = mix(_e1242, ((_e1025 * 0.75f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(((((_e1257 * (1f - _e660)) * _e1252) * _e1252) * 0.85f)));
}
let _e1266 = phi_4490_;
phi_4497_ = _e1266;
if _e1246 {
let _e1272 = ltPale;
phi_4497_ = mix(_e1266, (_e1025 * 0.4f), vec3((((((_e429 * _e1252) * _e1252) * (1f - _e660)) * (1f - _e1272)) * 0.75f)));
}
let _e1279 = phi_4497_;
phi_4562_ = (_e1279 + ((_e1025 * (_e1252 * (1f - (0.7f * _e660)))) * ((1.4f * pow(_e510, 90f)) + (0.25f * pow(_e510, 12f)))));
}
let _e1292 = phi_4562_;
phi_4569_ = _e1292;
if (_e429 > 0f) {
let _e1296 = given.uKind[3i];
let _e1300 = given.uLevel;
let _e1305 = acos(min(_e510, 1f));
let _e1310 = given.uLow;
let _e1312 = ((0.3f / (1f + (0.6f * _e477))) + (0.02f * _e1310));
let _e1319 = max((_e1305 - _e1312), 0f);
phi_4569_ = mix(_e1292, (mix((_e1296 * _e1296), vec3<f32>(1f, 0.96f, 0.88f), vec3<f32>(0.35f, 0.35f, 0.35f)) * (0.8f + (0.6f * _e1300))), vec3(((_e429 * smoothstep(4f, 9f, _e568)) * (smoothstep((_e1312 + 0.012f), (_e1312 - 0.012f), _e1305) + ((0.35f * exp((_e1319 * -5f))) * step(_e1312, _e1305))))));
}
let _e1331 = phi_4569_;
param_121 = _e1331;
let _e1332 = screenOf_f((&param_121));
return _e1332;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_122: f32;
var phi_4570_: f32;
let _e301 = given.uStand[0u];
param_122 = _e301;
let _e302 = rot_f((&param_122));
let _e303 = (*p_12);
(*p_12) = (_e302 * _e303);
let _e307 = given.uBend[0u];
if (_e307 > 1.5f) {
let _e309 = (6.2831855f / _e307);
let _e310 = (*p_12);
let _e311 = length(_e310);
if (_e311 > 0.00001f) {
let _e314 = (*p_12)[1u];
let _e316 = (*p_12)[0u];
phi_4570_ = atan2(_e314, _e316);
} else {
phi_4570_ = 0f;
}
let _e319 = phi_4570_;
let _e326 = abs(((_e319 - (floor((_e319 / _e309)) * _e309)) - (3.1415927f / _e307)));
(*p_12) = (vec2<f32>(cos(_e326), sin(_e326)) * _e311);
}
let _e333 = given.uBend[1u];
let _e335 = (*p_12);
let _e336 = (*p_12);
let _e341 = (*p_12);
(*p_12) = (_e341 * max(0.2f, (1f + ((0.55f * _e333) * dot(_e335, _e336)))));
let _e345 = given.uBend[2u];
let _e348 = (*p_12)[1u];
let _e351 = given.uTime;
let _e355 = (*p_12)[1u];
let _e363 = (*p_12)[0u];
let _e368 = (*p_12)[0u];
let _e377 = (*p_12);
(*p_12) = (_e377 + (vec2<f32>((sin(((_e348 * 9f) + (_e351 * 0.53f))) + (0.6f * sin(((_e355 * 21f) - (_e351 * 0.71f))))), (sin(((_e363 * 8f) - (_e351 * 0.47f))) + (0.6f * sin(((_e368 * 19f) + (_e351 * 0.67f)))))) * (0.02f * _e345)));
let _e379 = (*p_12);
let _e382 = given.uStand[3u];
let _e386 = given.uStand;
return ((_e379 / vec2(_e382)) + _e386.yz);
}
fn main_1() {
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: vec2<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec2<f32>;
var phi_4317_: vec2<f32>;
var phi_4318_: vec3<f32>;
let _e306 = gl_FragCoord_1[0u];
let _e309 = given.uRes[1u];
let _e311 = gl_FragCoord_1[1u];
let _e313 = gl_FragCoord_1;
let _e318 = vec4<f32>(_e306, (_e309 - _e311), _e313.z, _e313.w).xy;
let _e320 = given.uRes;
let _e324 = ((_e318 - (_e320 * 0.5f)) / vec2(_e309));
let _e326 = given.uSize;
let _e329 = (_e324 / vec2((0.5f + _e326)));
let _e331 = given.uWorld;
let _e332 = (_e331 > 0.5f);
phi_4317_ = _e329;
if _e332 {
param_123 = _e329;
let _e333 = worldStand_f((&param_123));
phi_4317_ = _e333;
}
let _e335 = phi_4317_;
param_124 = _e335;
let _e336 = render_f((&param_124));
let _e337 = max(_e336, vec3<f32>(0f, 0f, 0f));
phi_4318_ = _e337;
if _e332 {
param_125 = _e337;
param_126 = _e324;
let _e338 = worldColour_f((&param_125), (&param_126));
phi_4318_ = _e338;
}
let _e340 = phi_4318_;
param_127 = _e340;
let _e342 = given.uHue;
param_128 = _e342;
let _e343 = hueShift_f((&param_127), (&param_128));
param_129 = _e343;
let _e344 = grade_f((&param_129));
let _e346 = given.uTime;
param_130 = (_e318 + vec2((fract(_e346) * 91.7f)));
let _e351 = hash21_f((&param_130));
let _e356 = clamp((_e344 + vec3(((_e351 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e356.x, _e356.y, _e356.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
