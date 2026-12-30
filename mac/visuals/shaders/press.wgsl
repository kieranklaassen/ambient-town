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
var<private> turnA: mat2x2<f32>;
var<private> turnB: mat2x2<f32>;
var<private> pressIn: f32;
var<private> dotVary: f32;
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
var phi_2760_: bool;
let _e294 = given.uCalm;
let _e295 = (_e294 <= 0f);
phi_2760_ = _e295;
if _e295 {
let _e297 = given.uPull;
phi_2760_ = (_e297 <= 0f);
}
let _e300 = phi_2760_;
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
var phi_2994_: f32;
var phi_2995_: vec3<f32>;
var phi_2996_: f32;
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
phi_2994_ = _e314;
if (_e317 > 0f) {
let _e319 = (*c_5);
(*c_5) = max((_e319 + vec3((_e317 * (1f - (2f * min(_e314, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e327 = (*c_5);
param_3 = _e327;
let _e328 = worldLight_f((&param_3));
phi_2994_ = _e328;
}
let _e330 = phi_2994_;
let _e332 = given.uToned;
if (_e332 > 0f) {
let _e334 = clamp(_e330, 0f, 1f);
if (_e334 < 0.5f) {
let _e338 = given.uTones[0i];
let _e341 = given.uTones[1i];
phi_2995_ = mix(_e338, _e341, vec3(smoothstep(0f, 0.5f, _e334)));
} else {
let _e347 = given.uTones[1i];
let _e350 = given.uTones[2i];
phi_2995_ = mix(_e347, _e350, vec3(smoothstep(0.5f, 1f, _e334)));
}
let _e355 = phi_2995_;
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
phi_2996_ = mix(1f, (1f - _e380), -(_e382));
} else {
phi_2996_ = mix(1f, _e380, _e382);
}
let _e389 = phi_2996_;
let _e390 = (*c_5);
let _e392 = given.uMist;
(*c_5) = mix(_e390, _e392.xyz, vec3(clamp((_e375 * mix(1f, (1.4f * _e389), abs(_e382))), 0f, 1f)));
}
let _e401 = (*c_5);
let _e403 = given.uEdge;
let _e404 = (*p_1);
return (_e401 * (1f - (_e403 * smoothstep(0.3f, 1.05f, length((_e404 * vec2<f32>(0.8f, 1.1f)))))));
}
fn kick_f() -> f32 {
let _e290 = given.uHits;
let _e294 = given.uCue;
return (clamp((_e290 * 1.3f), 0f, 1f) + (0.6f * _e294));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e295 = (*p_2);
let _e296 = floor(_e295);
let _e297 = (*p_2);
let _e298 = fract(_e297);
f = ((_e298 * _e298) * (vec2<f32>(3f, 3f) - (_e298 * 2f)));
param_5 = _e296;
let _e303 = hash21_f((&param_5));
param_6 = (_e296 + vec2<f32>(1f, 0f));
let _e305 = hash21_f((&param_6));
let _e307 = f[0u];
param_7 = (_e296 + vec2<f32>(0f, 1f));
let _e310 = hash21_f((&param_7));
param_8 = (_e296 + vec2<f32>(1f, 1f));
let _e312 = hash21_f((&param_8));
let _e313 = f[0u];
let _e316 = f[1u];
return mix(mix(_e303, _e305, _e307), mix(_e310, _e312, _e313), _e316);
}
fn dotPaper_f(dark: ptr<function, f32>, f_1: ptr<function, vec2<f32>>, edge: ptr<function, f32>) -> f32 {
var phi_2958_: f32;
var phi_2959_: f32;
var phi_2960_: f32;
let _e292 = (*dark);
let _e294 = pow(max(_e292, 0f), 0.6f);
let _e295 = (0.66f * _e294);
let _e296 = (*f_1);
let _e298 = (length(_e296) - _e295);
let _e301 = given.uOwn[7i];
phi_2958_ = _e298;
if (_e301 < 0f) {
let _e304 = dotVary;
phi_2958_ = (_e298 + (-(_e301) * ((_e295 * (0.8f - (0.8f * _e304))) + (_e294 * 0.0792f))));
}
let _e313 = phi_2958_;
let _e316 = given.uOwn[1i];
phi_2959_ = _e313;
if (_e316 > 0f) {
let _e319 = (*f_1)[1u];
phi_2959_ = mix(_e313, (abs(_e319) - (_e294 * 0.5148f)), _e316);
}
let _e325 = phi_2959_;
phi_2960_ = _e325;
if (_e316 < 0f) {
let _e327 = (*f_1);
phi_2960_ = mix(_e325, ((abs(((length(_e327) - 0.16f) - (_e294 * 0.23760001f))) - 0.04f) - (_e294 * 0.1056f)), -(_e316));
}
let _e339 = phi_2960_;
let _e340 = (*dark);
let _e342 = (*edge);
let _e343 = (*edge);
return (smoothstep(0.01f, 0.05f, _e340) * smoothstep(_e342, -(_e343), _e339));
}
fn dotOf_f(v: ptr<function, f32>, f_2: ptr<function, vec2<f32>>, edge_1: ptr<function, f32>) -> f32 {
var phi_2955_: f32;
var phi_2956_: f32;
var phi_2957_: f32;
let _e292 = (*v);
let _e296 = (1f - exp((_e292 * -1.25f)));
let _e297 = pow(_e296, 0.62f);
let _e298 = (0.6f * _e297);
let _e299 = (*f_2);
let _e301 = (length(_e299) - _e298);
let _e304 = given.uOwn[7i];
phi_2955_ = _e301;
if (_e304 < 0f) {
let _e307 = dotVary;
phi_2955_ = (_e301 + (-(_e304) * ((_e298 * (1f - _e307)) + (_e297 * 0.072000004f))));
}
let _e315 = phi_2955_;
let _e318 = given.uOwn[1i];
phi_2956_ = _e315;
if (_e318 > 0f) {
let _e321 = (*f_2)[1u];
phi_2956_ = mix(_e315, (abs(_e321) - (_e297 * 0.51600003f)), _e318);
}
let _e327 = phi_2956_;
phi_2957_ = _e327;
if (_e318 < 0f) {
let _e329 = (*f_2);
phi_2957_ = mix(_e327, ((abs(((length(_e329) - 0.16f) - (_e297 * 0.21600002f))) - 0.05f) - (_e297 * 0.08400001f)), -(_e318));
}
let _e341 = phi_2957_;
let _e345 = (*edge_1);
let _e346 = (*edge_1);
let _e352 = max(_e341, 0f);
return (smoothstep(0.004f, 0.03f, _e296) * (((0.42f + (0.58f * _e296)) * smoothstep(_e345, -(_e346), _e341)) + (((_e296 * _e296) * 0.22f) * exp((_e352 * -6f)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_292_: bool;
var phi_299_: bool;
var phi_306_: bool;
let _e291 = (*uv)[0u];
let _e292 = (_e291 < 0f);
phi_292_ = _e292;
if !(_e292) {
let _e294 = (*uv)[0u];
phi_292_ = (_e294 > 1f);
}
let _e297 = phi_292_;
phi_299_ = _e297;
if !(_e297) {
let _e300 = (*uv)[1u];
phi_299_ = (_e300 < 0f);
}
let _e303 = phi_299_;
phi_306_ = _e303;
if !(_e303) {
let _e306 = (*uv)[1u];
phi_306_ = (_e306 > 1f);
}
let _e309 = phi_306_;
if _e309 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e310 = (*uv);
let _e311 = textureSample(uMapT, uMapS, _e310);
return _e311;
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e292 = (*b);
let _e293 = (*a);
let _e296 = (*k);
let _e299 = clamp((0.5f + ((0.5f * (_e292 - _e293)) / _e296)), 0f, 1f);
let _e300 = (*b);
let _e301 = (*a);
let _e303 = (*k);
return (mix(_e300, _e301, _e299) - ((_e303 * _e299) * (1f - _e299)));
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e290 = (*p_3);
(*p_3) = fract((_e290 * 0.1031f));
let _e293 = (*p_3);
let _e294 = (*p_3);
let _e298 = (*p_3);
(*p_3) = (_e298 + vec3(dot(_e293, (_e294.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e302 = (*p_3)[0u];
let _e304 = (*p_3)[1u];
let _e307 = (*p_3)[2u];
return fract(((_e302 + _e304) * _e307));
}
fn body_f(q_1: ptr<function, vec3<f32>>) -> f32 {
var str: vec3<f32>;
var w: vec3<f32>;
var s: vec3<f32>;
var rq: vec3<f32>;
var hp: vec2<f32>;
var param_9: vec3<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var phi_2933_: f32;
var phi_2934_: f32;
var phi_2935_: f32;
var phi_2936_: f32;
let _e306 = given.uTravel;
str = vec3<f32>(1f, 1f, 1f);
let _e310 = given.uOwn[6i];
if (_e310 > 0f) {
let _e312 = str;
str = mix(_e312, vec3<f32>(1.35f, 0.56f, 1.35f), vec3(_e310));
}
if (_e310 < 0f) {
let _e316 = str;
str = mix(_e316, vec3<f32>(0.72f, 2.3f, 0.72f), vec3(-(_e310)));
}
let _e320 = str;
let _e321 = (*q_1);
(*q_1) = (_e321 * _e320);
let _e323 = (*q_1);
w = _e323;
let _e324 = turnA;
let _e326 = (_e324 * _e323.xz);
w[0u] = _e326.x;
w[2u] = _e326.y;
let _e331 = turnB;
let _e332 = w;
let _e334 = (_e331 * _e332.xy);
w[0u] = _e334.x;
w[1u] = _e334.y;
let _e339 = given.uLow;
let _e343 = given.uLevel;
let _e344 = (0.1f * _e343);
let _e348 = given.uOwn[4i];
let _e349 = max(_e348, 0f);
let _e354 = (((0.2f + (0.13f * _e339)) + _e344) * ((1f - (0.6f * _e349)) + min(_e348, 0f)));
let _e355 = w;
let _e361 = (_e306 * 0.33f);
let _e371 = (_e306 * 0.18f);
let _e376 = ((_e355 + (sin(((_e355.yzx * 2.3f) + vec3<f32>((_e306 * 0.39000002f), (_e306 * -0.27f), _e361))) * _e354)) + (sin(((_e355.zxy * 4.1f) + vec3<f32>((_e306 * -0.3f), (_e306 * 0.51000005f), _e371))) * (0.5f * _e354)));
s = _e376;
let _e379 = ((length(_e376) - 0.6f) - _e344);
let _e382 = given.uOwn[3i];
phi_2933_ = _e379;
if (_e382 > 0f) {
let _e384 = (*q_1);
rq = _e384;
let _e385 = turnB;
let _e387 = (_e385 * _e384.yz);
rq[1u] = _e387.x;
rq[2u] = _e387.y;
let _e392 = turnB;
let _e393 = rq;
let _e395 = (_e392 * _e393.xz);
rq[0u] = _e395.x;
rq[2u] = _e395.y;
let _e399 = w;
let _e402 = rq;
let _e403 = (_e402 + ((_e376 - _e399) * 0.45f));
rq = _e403;
let _e407 = rq[2u];
phi_2933_ = mix(_e379, ((length(vec2<f32>((length(_e403.xy) - 0.8f), _e407)) - 0.2f) - (0.09f * _e343)), _e382);
}
let _e415 = phi_2933_;
phi_2934_ = _e415;
if (_e382 < 0f) {
let _e417 = (*q_1);
hp = (_e417.xz + vec2<f32>(0f, (_e306 * 0.075f)));
let _e423 = hp[0u];
let _e426 = hp[1u];
let _e433 = hp[1u];
let _e435 = hp[0u];
let _e444 = hp[0u];
let _e446 = hp[1u];
let _e453 = (*q_1)[1u];
let _e460 = (*q_1)[2u];
phi_2934_ = mix(_e415, ((((_e453 + 0.82f) - ((0.19f + (0.06f * _e339)) * ((sin((((_e423 * 1.25f) + (1.3f * sin((_e426 * 0.5f)))) + 0.6f)) + (0.8f * sin(((_e433 * 1.5f) + (1.1f * sin((_e435 * 0.8f))))))) + ((_e354 * 2f) * sin(((_e444 * 2.6f) - (_e446 * 1.9f))))))) - (0.07f * max(_e460, 0f))) * 1.2f), -(_e382));
}
let _e468 = phi_2934_;
phi_2935_ = _e468;
if (_e348 > 0f) {
let _e472 = s[0u];
let _e475 = s[1u];
let _e482 = s[1u];
let _e488 = s[2u];
let _e490 = s[0u];
phi_2935_ = (_e468 + ((((0.11f * _e348) * sin(((7f * _e472) + (2f * sin((3f * _e475)))))) * sin(((6.5f * _e482) - (_e306 * 0.3f)))) * sin(((7.5f * _e488) + (2f * sin((3f * _e490)))))));
}
let _e499 = phi_2935_;
let _e502 = given.uOwn[5i];
phi_2936_ = _e499;
if (_e502 > 0f) {
let _e504 = w;
let _e508 = clamp(floor(((_e504 * vec3<f32>(1.6666666f, 1.6666666f, 1.6666666f)) + vec3<f32>(0.5f, 0.5f, 0.5f))), vec3<f32>(-1f, -1f, -1f), vec3<f32>(1f, 1f, 1f));
param_9 = (_e508 + vec3<f32>(5f, 5f, 5f));
let _e512 = hash31_f((&param_9));
phi_2936_ = mix(_e499, (((length(((_e504 - (_e508 * 0.6f)) + (sin((vec3(((_e306 * 0.24000001f) + (6f * _e512))) + vec3<f32>(0f, 2f, 4f))) * 0.07f))) - 0.15f) - (0.15f * _e512)) - (0.08f * _e343)), _e502);
}
let _e529 = phi_2936_;
let _e538 = (((1.2f * max(-(_e502), 0f)) + (0.6f * max(_e502, 0f))) + (0.9f * abs(_e382)));
let _e547 = ((_e306 * 0.24000001f) + 2.3f);
let _e560 = ((_e306 * 0.22500001f) + 0.5f);
let _e566 = (*q_1);
let _e571 = given.uPad;
param_10 = _e529;
param_11 = (((length((_e566 - (vec3<f32>(cos(_e361), (0.45f * sin((_e306 * 0.21000001f))), sin(_e361)) * 0.98f))) - 0.16f) - (0.2f * _e571)) + _e538);
param_12 = 0.5f;
let _e575 = smin_f((&param_10), (&param_11), (&param_12));
let _e576 = (*q_1);
let _e581 = given.uTexture;
param_13 = _e575;
param_14 = (((length((_e576 - (vec3<f32>(cos(_e547), (0.7f * cos(((_e306 * 0.27f) + 1f))), sin(_e547)) * 0.94f))) - 0.12f) - (0.22f * _e581)) + _e538);
param_15 = 0.45f;
let _e585 = smin_f((&param_13), (&param_14), (&param_15));
let _e586 = (*q_1);
let _e591 = given.uPhrase;
param_16 = _e585;
param_17 = (((length((_e586 - (vec3<f32>((0.5f * sin((_e371 + 4f))), cos(_e560), (0.8f * sin(_e560))) * 0.9f))) - 0.1f) - (0.24f * _e591)) + _e538);
param_18 = 0.45f;
let _e595 = smin_f((&param_16), (&param_17), (&param_18));
let _e597 = (*q_1)[1u];
let _e599 = given.uHits;
let _e605 = (_e597 - (1.2f - (2.6f * (1f - clamp((_e599 * 1.3f), 0f, 1f)))));
let _e606 = kick_f();
let _e616 = str[0u];
let _e618 = str[1u];
return ((((_e595 - ((0.1f * _e606) * exp(((-(_e605) * _e605) * 9f)))) * 0.62f) / max(1f, max(_e616, _e618))) / (1f + (0.7f * _e349)));
}
fn scene_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_19: vec3<f32>;
var q_2: vec3<f32>;
var n: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var w_1: vec3<f32>;
var dir: vec3<f32>;
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_24: vec2<f32>;
var dp: vec2<f32>;
var m_1: vec4<f32>;
var param_25: vec2<f32>;
var phi_2941_: f32;
var phi_2939_: f32;
var phi_2938_: f32;
var phi_2937_: i32;
var phi_2943_: f32;
var phi_2942_: f32;
var phi_2947_: vec3<f32>;
var phi_2948_: vec3<f32>;
var phi_2946_: vec3<f32>;
var phi_2953_: vec3<f32>;
var local: f32;
ro = vec3<f32>(0f, 0.1f, -3.9f);
let _e307 = (*p_4);
let _e308 = (_e307 - vec2<f32>(0f, 0.03f));
let _e312 = normalize(vec3<f32>(_e308.x, _e308.y, 1.6f));
rd = _e312;
let _e315 = given.uOwn[2i];
let _e317 = max(-(_e315), 0f);
pressIn = 0f;
let _e318 = dot(vec3<f32>(0f, 0.1f, -3.9f), _e312);
let _e321 = given.uOwn[6i];
let _e326 = ((_e318 * _e318) - (12.157501f - (0.6f * abs(_e321))));
let _e329 = given.uOwn[3i];
let _e331 = max(-(_e329), 0f);
let _e333 = (_e331 > 0f);
phi_2942_ = -1f;
if ((_e326 > 0f) || _e333) {
let _e336 = sqrt(max(_e326, 0f));
let _e337 = -(_e318);
let _e338 = (_e337 - _e336);
let _e339 = (_e337 + _e336);
phi_2941_ = _e339;
phi_2939_ = _e338;
if _e333 {
phi_2941_ = mix(_e339, 14f, _e331);
phi_2939_ = mix(_e338, 0.9f, _e331);
}
let _e343 = phi_2941_;
let _e345 = phi_2939_;
phi_2938_ = _e345;
phi_2937_ = 0i;
loop {
let _e347 = phi_2938_;
let _e349 = phi_2937_;
let _e352 = given.uOwn[4i];
phi_2943_ = -1f;
if (_e349 < (((44i + select(0i, 16i, (_e352 > 0f))) + select(0i, 6i, (_e321 != 0f))) + select(0i, 12i, (_e329 < 0f)))) {
param_19 = (vec3<f32>(0f, 0.1f, -3.9f) + (_e312 * _e347));
let _e365 = body_f((&param_19));
if (_e365 < (0.004f + ((0.005f * _e331) * _e347))) {
phi_2943_ = _e347;
break;
}
let _e370 = (_e347 + _e365);
local = _e370;
if (_e370 > _e343) {
phi_2943_ = -1f;
break;
}
continue;
} else {
break;
}
continuing {
let _e795 = local;
phi_2938_ = _e795;
phi_2937_ = (_e349 + 1i);
}
}
let _e374 = phi_2943_;
phi_2942_ = _e374;
}
let _e376 = phi_2942_;
if (_e376 > 0f) {
pressIn = exp(((-0.16f * _e331) * max((_e376 - 3f), 0f)));
let _e383 = (_e312 * _e376);
let _e384 = (vec3<f32>(0f, 0.1f, -3.9f) + _e383);
q_2 = _e384;
param_20 = (_e383 + vec3<f32>(0.012f, 0.088f, -3.9120002f));
let _e386 = body_f((&param_20));
param_21 = (_e383 + vec3<f32>(-0.012f, 0.088f, -3.888f));
let _e389 = body_f((&param_21));
param_22 = (_e383 + vec3<f32>(-0.012f, 0.112f, -3.9120002f));
let _e393 = body_f((&param_22));
param_23 = (_e383 + vec3<f32>(0.012f, 0.112f, -3.888f));
let _e397 = body_f((&param_23));
let _e400 = normalize(((((vec3<f32>(0.012f, -0.012f, -0.012f) * _e386) + (vec3<f32>(-0.012f, -0.012f, 0.012f) * _e389)) + (vec3<f32>(-0.012f, 0.012f, -0.012f) * _e393)) + (vec3<f32>(0.012f, 0.012f, 0.012f) * _e397)));
n = _e400;
w_1 = _e384;
let _e401 = turnA;
let _e403 = (_e401 * _e384.xz);
w_1[0u] = _e403.x;
w_1[2u] = _e403.y;
let _e408 = w_1;
dir = normalize(_e408);
let _e411 = dir[0u];
let _e413 = dir[2u];
let _e418 = given.uLoop;
let _e422 = dir[1u];
uv_1 = vec2<f32>(fract(((atan2(_e411, -(_e413)) * 0.15915494f) + _e418)), (acos(clamp(_e422, -1f, 1f)) * 0.31830987f));
if _e333 {
let _e427 = uv_1;
let _e429 = q_2[0u];
let _e433 = q_2[2u];
uv_1 = mix(_e427, vec2<f32>((0.5f + (_e429 * 0.17f)), clamp((0.8f - (0.15f * _e433)), 0f, 1f)), vec2(_e331));
}
let _e441 = uv_1[1u];
uv_1[1u] = mix(0.04f, 0.96f, _e441);
let _e443 = uv_1;
param_24 = _e443;
let _e444 = piece_f((&param_24));
m = _e444;
let _e447 = m[3u];
let _e454 = dot(_e400, vec3<f32>(-0.60286057f, 0.6492345f, -0.4637389f));
let _e455 = clamp(_e454, 0f, 1f);
let _e457 = clamp(dot(_e400, vec3<f32>(0.970495f, -0.107832775f, -0.21566555f)), 0f, 1f);
let _e461 = clamp(((dot(_e400, vec3<f32>(0.20177332f, -0.80709326f, 0.5548766f)) * 0.6f) + 0.4f), 0f, 1f);
let _e466 = pow((1f - clamp(-(dot(_e400, _e312)), 0f, 1f)), 3f);
let _e474 = clamp(((_e454 * 0.62f) + 0.38f), 0f, 1f);
let _e477 = given.uKind[0i];
let _e480 = given.uKind[1i];
let _e482 = n[1u];
let _e489 = given.uLevel;
let _e507 = (1f - (0.9f * _e317));
let _e513 = given.uPad;
let _e521 = given.uDrone;
let _e528 = given.uKind[2i];
let _e530 = n[0u];
let _e538 = given.uHigh;
let _e542 = given.uTexture;
let _e554 = n[1u];
let _e567 = given.uKind[4i];
let _e568 = kick_f();
let _e572 = q_2[1u];
let _e574 = given.uHits;
let _e577 = (1f - clamp((_e574 * 1.3f), 0f, 1f));
let _e586 = ((((((((((((_e444.xyz * (1.2f + (1.2f * _e447))) * (1f - (0.8f * _e317))) + (mix(_e477, _e480, vec3(clamp((0.5f + (0.6f * _e482)), 0f, 1f))) * (0.2f + (0.25f * _e489)))) * (0.07f + ((1.1f * _e474) * _e474))) * (1f - (0.75f * _e317))) + ((((vec3<f32>(1f, 0.9f, 0.78f) * _e455) * _e455) * (0.1f + (0.3f * _e489))) * _e507)) + (((_e480 * _e457) * _e457) * (0.06f + (0.9f * _e513)))) + (((_e477 * _e461) * _e461) * (0.14f + (0.7f * _e521)))) + ((mix(_e477, _e528, vec3(clamp(((_e530 * 0.5f) + 0.5f), 0f, 1f))) * _e466) * ((0.25f + (0.5f * _e538)) + (0.5f * _e542)))) + (((vec3<f32>(1f, 0.95f, 0.9f) * pow(clamp(dot(_e400, normalize((vec3<f32>(-0.60286057f, 0.6492345f, -0.4637389f) - _e312))), 0f, 1f), 40f)) * (0.9f + (1.5f * _e489))) * _e507)) + (((mix(_e528, _e480, vec3(clamp((0.5f - (0.6f * _e554)), 0f, 1f))) * (_e317 * 1.4f)) * _e466) * (0.4f + _e489))) + (((_e567 * _e568) * 1.4f) * exp(-(pow(((_e572 - (1.2f - (2.6f * _e577))) * 3.2f), 2f)))));
phi_2947_ = _e586;
if _e333 {
let _e588 = q_2[2u];
let _e591 = ((_e588 + 2f) - (6f * _e577));
let _e594 = kick_f();
let _e602 = pressIn;
phi_2947_ = ((_e586 + ((((_e567 * _e331) * 2.5f) * _e594) * exp(((-(_e591) * _e591) * 1.6f)))) * _e602);
}
let _e605 = phi_2947_;
phi_2946_ = _e605;
} else {
let _e607 = rd[1u];
phi_2948_ = vec3<f32>(0f, 0f, 0f);
if ((_e607 < -0.02f) && (_e331 < 0.5f)) {
let _e612 = ro[1u];
let _e614 = rd[1u];
let _e618 = (vec3<f32>(0f, 0.1f, -3.9f) + (_e312 * ((-1.35f - _e612) / _e614))).xz;
let _e619 = dot(_e618, _e618);
let _e622 = given.uKind[0i];
let _e624 = given.uDrone;
let _e629 = given.uKind[1i];
let _e631 = given.uPad;
let _e637 = given.uKind[2i];
let _e639 = given.uTexture;
let _e645 = given.uKind[4i];
let _e646 = kick_f();
let _e650 = given.uLevel;
let _e664 = given.uVar;
let _e669 = given.uHits;
let _e674 = (sqrt(_e619) - (3.2f * (1f - clamp((_e669 * 1.3f), 0f, 1f))));
let _e675 = kick_f();
let _e679 = (-(_e674) * _e674);
let _e681 = exp((_e679 * 14f));
let _e684 = exp((_e619 * -0.12f));
let _e687 = max(_e315, 0f);
let _e690 = length(((_e618 - vec2<f32>(0.55f, 0.45f)) * vec2<f32>(0.8f, 1f)));
pressIn = (((_e687 * 0.62f) * smoothstep(1.5f, 0.2f, _e690)) * (0.8f + (0.2f * _e650)));
let _e701 = kick_f();
let _e707 = pressIn;
let _e709 = kick_f();
pressIn = max(_e707, ((((_e687 * 0.8f) * _e709) * exp((_e679 * 20f))) * _e684));
phi_2948_ = mix((((((((((_e622 * (0.3f + _e624)) + ((_e629 * _e631) * 0.7f)) + ((_e637 * _e639) * 0.6f)) + (_e645 * _e646)) * (0.25f + (0.6f * _e650))) * exp((_e619 * -0.42f))) * (1f - (0.75f * exp((_e619 * -1.6f))))) * mix(0.5f, 0.3f, _e664)) + ((((_e645 * _e675) * 0.5f) * _e681) * _e684)), ((_e622 * (0.12f + (0.2f * clamp(_e690, 0f, 1f)))) + ((_e645 * _e701) * _e681)), vec3(_e687));
}
let _e717 = phi_2948_;
phi_2946_ = _e717;
}
let _e719 = phi_2946_;
let _e721 = pressIn;
phi_2953_ = _e719;
if ((_e317 > 0f) && (_e721 < 0.5f)) {
let _e724 = (*p_4);
let _e725 = (_e724 - vec2<f32>(0f, 0.03f));
dp = _e725;
let _e726 = length(_e725);
let _e727 = smoothstep(0.425f, 0.405f, _e726);
let _e728 = (_e317 * _e727);
let _e733 = given.uKind[2i];
let _e736 = given.uKind[1i];
let _e738 = dp[1u];
let _e744 = given.uLevel;
let _e748 = dp[1u];
let _e755 = dp[0u];
let _e758 = dp[1u];
param_25 = vec2<f32>(((_e755 * 1.15f) + 0.5f), (0.5f - (_e758 * 1.1f)));
let _e762 = piece_f((&param_25));
m_1 = _e762;
let _e766 = m_1[3u];
let _e771 = m_1[3u];
phi_2953_ = (mix(((_e719 * (1f - _e728)) + (((mix(_e733, _e736, vec3(smoothstep(0.3f, -0.4f, _e738))) * _e728) * (0.5f + (0.6f * _e744))) * (1f - (0.45f * smoothstep(0.1f, -0.42f, _e748))))), ((_e762.xyz * 1.5f) / vec3(max(_e766, 0.02f))), vec3(((_e728 * 0.6f) * clamp(_e771, 0f, 1f)))) + ((((mix(_e733, _e736, vec3<f32>(0.5f, 0.5f, 0.5f)) * (_e317 * (1f - _e727))) * 0.16f) * exp((-7f * max((_e726 - 0.41f), 0f)))) * (0.5f + _e744)));
}
let _e790 = phi_2953_;
return _e790;
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
let _e292 = (*p_5);
param_26 = _e292;
let _e293 = hash21_f((&param_26));
let _e294 = (*p_5);
param_27 = ((_e294 + vec2(_e293)) + vec2<f32>(17.3f, 17.3f));
let _e298 = hash21_f((&param_27));
return vec2<f32>(_e293, _e298);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e290 = (*a_1);
let _e291 = cos(_e290);
let _e292 = (*a_1);
let _e293 = sin(_e292);
return mat2x2<f32>(vec2<f32>(_e291, -(_e293)), vec2<f32>(_e293, _e291));
}
fn cellOf_f(p_6: ptr<function, vec2<f32>>, rows: ptr<function, f32>, ang: ptr<function, f32>, f_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_28: f32;
var param_29: f32;
var g: vec2<f32>;
var id: vec2<f32>;
var j: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var phi_2954_: vec2<f32>;
let _e300 = (*ang);
param_28 = _e300;
let _e301 = rot_f((&param_28));
let _e304 = given.uOwn[7i];
let _e305 = max(_e304, 0f);
let _e306 = (2.1f * _e305);
let _e307 = (_e306 > 0f);
if _e307 {
let _e308 = (*p_6);
param_29 = (_e306 * length(_e308));
let _e311 = rot_f((&param_29));
let _e312 = (*p_6);
(*p_6) = (_e311 * _e312);
}
let _e314 = (*p_6);
let _e316 = (*rows);
let _e317 = ((_e301 * _e314) * _e316);
g = _e317;
let _e319 = (floor(_e317) + vec2<f32>(0.5f, 0.5f));
id = _e319;
(*f_3) = (_e317 - _e319);
let _e322 = id[0u];
let _e324 = g[0u];
let _e327 = given.uOwn[1i];
let _e328 = max(_e327, 0f);
id[0u] = mix(_e322, _e324, _e328);
if (_e304 < 0f) {
let _e331 = id;
param_30 = (_e331 + vec2<f32>(31f, 31f));
let _e333 = hash22_f((&param_30));
let _e334 = (_e333 - vec2<f32>(0.5f, 0.5f));
j = _e334;
let _e340 = (*f_3);
(*f_3) = (_e340 + ((_e334 * (0.55f * _e304)) * vec2<f32>((1f - _e328), 1f)));
let _e343 = j[0u];
dotVary = fract(((_e343 * 91.7f) + 7f));
}
let _e347 = id;
let _e348 = (*rows);
let _e351 = ((_e347 / vec2(_e348)) * _e301);
if _e307 {
param_31 = ((_e305 * -2.1f) * length(_e351));
let _e355 = rot_f((&param_31));
phi_2954_ = (_e355 * _e351);
} else {
phi_2954_ = _e351;
}
let _e358 = phi_2954_;
return _e358;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: vec2<f32>;
var s_1: vec3<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var s_2: vec3<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: f32;
var phi_2989_: vec3<f32>;
var phi_2963_: vec3<f32>;
var phi_2962_: vec3<f32>;
var phi_2961_: i32;
var phi_2964_: f32;
var phi_2965_: f32;
var phi_2968_: vec3<f32>;
var phi_2970_: vec3<f32>;
var phi_2980_: vec3<f32>;
var phi_2992_: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e318 = given.uTravel;
param_32 = (_e318 * 0.15f);
let _e321 = rot_f((&param_32));
turnA = _e321;
param_33 = (0.35f * sin((_e318 * 0.120000005f)));
let _e325 = rot_f((&param_33));
turnB = _e325;
let _e327 = given.uVar;
let _e331 = given.uOwn[0i];
let _e336 = (mix(56f, 48f, _e327) * exp2((_e331 * select(1.35f, 0.85f, (_e331 > 0f)))));
dotVary = 0.5f;
let _e339 = given.uOwn[2i];
let _e340 = max(_e339, 0f);
let _e343 = given.uRes[1u];
let _e345 = ((_e336 / _e343) * 1.1f);
if (_e327 < 0.5f) {
let _e347 = (*p_7);
param_34 = _e347;
param_35 = _e336;
param_36 = 0.42f;
let _e348 = cellOf_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e349 = param_37;
param_38 = _e348;
let _e350 = scene_f((&param_38));
s_1 = _e350;
let _e352 = s_1[0u];
let _e354 = s_1[1u];
let _e356 = s_1[2u];
let _e358 = max(_e352, max(_e354, _e356));
let _e361 = (_e350 / vec3(max(_e358, 0.001f)));
param_39 = _e358;
param_40 = _e349;
param_41 = _e345;
let _e363 = dotOf_f((&param_39), (&param_40), (&param_41));
let _e364 = (pow(_e361, vec3<f32>(0.75f, 0.75f, 0.75f)) * _e363);
phi_2989_ = _e364;
if (_e340 > 0f) {
let _e366 = pressIn;
param_42 = (_e366 * (0.06f + (0.94f * exp((-1.35f * dot(_e350, vec3<f32>(0.35f, 0.45f, 0.2f)))))));
param_43 = _e349;
param_44 = _e345;
let _e373 = dotPaper_f((&param_42), (&param_43), (&param_44));
let _e375 = (*p_7);
param_45 = (_e375 * 190f);
let _e377 = noise_f((&param_45));
phi_2989_ = mix(_e364, mix((vec3<f32>(0.93f, 0.91f, 0.87f) * (0.97f + (0.05f * _e377))), (pow(max(_e361, vec3<f32>(0f, 0f, 0f)), vec3<f32>(1.5f, 1.5f, 1.5f)) * (0.15f + (0.5f * clamp(_e358, 0f, 1f)))), vec3(clamp(_e373, 0f, 1f))), vec3(_e340));
}
let _e392 = phi_2989_;
return _e392;
}
let _e393 = kick_f();
let _e397 = given.uLow;
let _e405 = given.uOwn[3i];
let _e410 = given.uOwn[4i];
let _e415 = given.uOwn[5i];
let _e420 = given.uOwn[6i];
phi_2963_ = vec3<f32>(0.94f, 0.92f, 0.88f);
phi_2962_ = vec3<f32>(0f, 0f, 0f);
phi_2961_ = 0i;
loop {
let _e425 = phi_2963_;
let _e427 = phi_2962_;
let _e429 = phi_2961_;
local_1 = _e427;
local_2 = _e425;
if (_e429 < 3i) {
let _e431 = f32(_e429);
let _e436 = (((_e431 * 2.094f) + 0.5f) + (_e318 * 0.3f));
let _e441 = (*p_7);
param_46 = (_e441 - (vec2<f32>(cos(_e436), sin(_e436)) * ((0.005f + (0.02f * _e393)) + (0.004f * _e397))));
param_47 = _e336;
param_48 = (0.26f + (_e431 * 1.047f));
let _e443 = cellOf_f((&param_46), (&param_47), (&param_48), (&param_49));
let _e444 = param_49;
param_50 = _e443;
let _e445 = scene_f((&param_50));
s_2 = _e445;
let _e446 = (_e429 == 0i);
if _e446 {
let _e448 = s_2[0u];
phi_2965_ = _e448;
} else {
if (_e429 == 1i) {
let _e451 = s_2[1u];
phi_2964_ = _e451;
} else {
let _e453 = s_2[2u];
phi_2964_ = _e453;
}
let _e455 = phi_2964_;
phi_2965_ = _e455;
}
let _e457 = phi_2965_;
if _e446 {
phi_2968_ = vec3<f32>(1f, 0.12f, 0.2f);
} else {
phi_2968_ = select(vec3<f32>(0.14f, 0.2f, 1f), vec3<f32>(0.08f, 0.95f, 0.3f), vec3((_e429 == 1i)));
}
let _e462 = phi_2968_;
if _e446 {
phi_2970_ = vec3<f32>(0.86f, 0.22f, 0.16f);
} else {
phi_2970_ = select(vec3<f32>(0.18f, 0.28f, 0.82f), vec3<f32>(0.16f, 0.72f, 0.28f), vec3((_e429 == 1i)));
}
let _e467 = phi_2970_;
param_51 = _e457;
param_52 = _e444;
param_53 = _e345;
let _e470 = dotOf_f((&param_51), (&param_52), (&param_53));
local_4 = (_e427 + (mix(_e462, _e467, vec3(clamp((((((abs(_e331) + abs(_e339)) + abs(_e405)) + abs(_e410)) + abs(_e415)) + abs(_e420)), 0f, 1f))) * _e470));
phi_2992_ = _e425;
if (_e340 > 0f) {
let _e474 = pressIn;
if _e446 {
phi_2980_ = vec3<f32>(0.95f, 0.34f, 0.16f);
} else {
phi_2980_ = select(vec3<f32>(0.06f, 0.24f, 0.92f), vec3<f32>(0.22f, 0.9f, 0.42f), vec3((_e429 == 1i)));
}
let _e484 = phi_2980_;
param_54 = (_e474 * (0.05f + (0.95f * exp((-1.9f * _e457)))));
param_55 = _e444;
param_56 = _e345;
let _e486 = dotPaper_f((&param_54), (&param_55), (&param_56));
phi_2992_ = (_e425 * (vec3<f32>(1f, 1f, 1f) - ((_e484 * 0.86f) * clamp(_e486, 0f, 1f))));
}
let _e492 = phi_2992_;
local_3 = _e492;
continue;
} else {
break;
}
continuing {
let _e504 = local_3;
phi_2963_ = _e504;
let _e507 = local_4;
phi_2962_ = _e507;
phi_2961_ = (_e429 + 1i);
}
}
let _e495 = local_1;
let _e499 = local_2;
return mix(min(_e495, vec3<f32>(1f, 1f, 1f)), _e499, vec3(_e340));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_57: f32;
var phi_2993_: f32;
let _e293 = given.uStand[0u];
param_57 = _e293;
let _e294 = rot_f((&param_57));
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
phi_2993_ = atan2(_e306, _e308);
} else {
phi_2993_ = 0f;
}
let _e311 = phi_2993_;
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
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec3<f32>;
var param_61: vec2<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: vec2<f32>;
var phi_2931_: vec2<f32>;
var phi_2932_: vec3<f32>;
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
phi_2931_ = _e321;
if _e324 {
param_58 = _e321;
let _e325 = worldStand_f((&param_58));
phi_2931_ = _e325;
}
let _e327 = phi_2931_;
param_59 = _e327;
let _e328 = render_f((&param_59));
let _e329 = max(_e328, vec3<f32>(0f, 0f, 0f));
phi_2932_ = _e329;
if _e324 {
param_60 = _e329;
param_61 = _e316;
let _e330 = worldColour_f((&param_60), (&param_61));
phi_2932_ = _e330;
}
let _e332 = phi_2932_;
param_62 = _e332;
let _e334 = given.uHue;
param_63 = _e334;
let _e335 = hueShift_f((&param_62), (&param_63));
param_64 = _e335;
let _e336 = grade_f((&param_64));
let _e338 = given.uTime;
param_65 = (_e310 + vec2((fract(_e338) * 91.7f)));
let _e343 = hash21_f((&param_65));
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
