struct Dot {
c: vec3<f32>,
r: f32,
hue: vec3<f32>,
loud: f32,
ring: f32,
reach: f32,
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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> gPush: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> gNx: f32;
var<private> gNy: f32;
var<private> gS: f32;
var<private> gSun: vec3<f32>;
var<private> gOther: bool;
var<private> gFold: f32;
var<private> gBase: f32;
var<private> gRod: f32;
var<private> gAxis: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e281 = (*p);
(*p) = fract((_e281 * vec2<f32>(105.354f, 406.228f)));
let _e284 = (*p);
let _e285 = (*p);
let _e288 = (*p);
(*p) = (_e288 + vec2(dot(_e284, (_e285 + vec2<f32>(47.04f, 47.04f)))));
let _e292 = (*p)[0u];
let _e294 = (*p)[1u];
return fract((_e292 * _e294));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e281 = (*c);
let _e289 = (*c)[2u];
let _e293 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e281.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e293)) * _e289);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e283 = (*c_1);
let _e288 = (*c_1);
let _e294 = (*c_1)[2u];
let _e296 = (*c_1)[1u];
let _e299 = mix(vec4<f32>(_e283.z, _e283.y, -1f, 0.6666667f), vec4<f32>(_e288.y, _e288.z, 0f, -0.33333334f), vec4(step(_e294, _e296)));
q = _e299;
let _e302 = (*c_1)[0u];
let _e307 = (*c_1)[0u];
let _e312 = q[0u];
let _e313 = (*c_1)[0u];
r = mix(vec4<f32>(_e299.x, _e299.y, _e299.w, _e302), vec4<f32>(_e307, _e299.y, _e299.z, _e299.x), vec4(step(_e312, _e313)));
let _e318 = r[0u];
let _e320 = r[3u];
let _e322 = r[1u];
let _e324 = (_e318 - min(_e320, _e322));
let _e326 = r[2u];
let _e327 = r[3u];
let _e328 = r[1u];
let _e335 = r[0u];
let _e338 = r[0u];
return vec3<f32>(abs((_e326 + ((_e327 - _e328) / ((6f * _e324) + 0.000001f)))), (_e324 / (_e335 + 0.000001f)), _e338);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3923_: bool;
let _e285 = given.uCalm;
let _e286 = (_e285 <= 0f);
phi_3923_ = _e286;
if _e286 {
let _e288 = given.uPull;
phi_3923_ = (_e288 <= 0f);
}
let _e291 = phi_3923_;
if _e291 {
let _e292 = (*c_2);
return _e292;
}
let _e293 = (*c_2);
param = _e293;
let _e294 = gradeToHsv_f((&param));
h = _e294;
let _e296 = given.uArcMid;
let _e298 = given.uArcWide;
let _e300 = h[0u];
let _e308 = h[1u];
let _e311 = h[2u];
param_1 = vec3<f32>(fract((_e296 + (_e298 * sin((6.2831855f * (_e300 - 0.32f)))))), (_e308 * 0.9f), _e311);
let _e313 = gradeToRgb_f((&param_1));
let _e314 = (*c_2);
let _e316 = given.uPull;
(*c_2) = mix(_e314, _e313, vec3(_e316));
let _e319 = (*c_2);
let _e321 = (*c_2);
(*c_2) = mix(_e321, vec3(dot(_e319, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e285));
let _e325 = min(_e285, 0.5f);
let _e326 = (*c_2);
return ((_e326 * (1f - (0.2f * _e325))) + vec3((0.024f * _e325)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e282 = (*turn);
let _e283 = (_e282 * 6.2831855f);
let _e284 = cos(_e283);
let _e285 = (*c_3);
let _e287 = (*c_3);
let _e292 = (*c_3);
return (((_e285 * _e284) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e287) * sin(_e283))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e292)) * (1f - _e284)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e281 = (*c_4);
return dot(_e281, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4258_: f32;
var phi_4259_: vec3<f32>;
var phi_4260_: f32;
let _e285 = (*c_5);
let _e289 = given.uTouch[0u];
(*c_5) = (min(_e285, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e289)));
let _e293 = (*c_5);
let _e296 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e293, vec3((1f + (select(1.1f, 0.7f, (_e296 < 0f)) * _e296)))), vec3<f32>(0f, 0f, 0f));
let _e304 = (*c_5);
param_2 = _e304;
let _e305 = worldLight_f((&param_2));
let _e308 = given.uTouch[3u];
phi_4258_ = _e305;
if (_e308 > 0f) {
let _e310 = (*c_5);
(*c_5) = max((_e310 + vec3((_e308 * (1f - (2f * min(_e305, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e318 = (*c_5);
param_3 = _e318;
let _e319 = worldLight_f((&param_3));
phi_4258_ = _e319;
}
let _e321 = phi_4258_;
let _e323 = given.uToned;
if (_e323 > 0f) {
let _e325 = clamp(_e321, 0f, 1f);
if (_e325 < 0.5f) {
let _e329 = given.uTones[0i];
let _e332 = given.uTones[1i];
phi_4259_ = mix(_e329, _e332, vec3(smoothstep(0f, 0.5f, _e325)));
} else {
let _e338 = given.uTones[1i];
let _e341 = given.uTones[2i];
phi_4259_ = mix(_e338, _e341, vec3(smoothstep(0.5f, 1f, _e325)));
}
let _e346 = phi_4259_;
let _e347 = (*c_5);
(*c_5) = mix(_e347, _e346, vec3(_e323));
}
let _e350 = (*c_5);
param_4 = _e350;
let _e351 = worldLight_f((&param_4));
let _e353 = (*c_5);
let _e356 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e351), _e353, vec3((1f + (select(1.2f, 1f, (_e356 < 0f)) * _e356)))), vec3<f32>(0f, 0f, 0f));
let _e366 = given.uMist[3u];
if (_e366 > 0f) {
let _e369 = (*p_1)[1u];
let _e371 = clamp((0.5f + _e369), 0f, 1f);
let _e373 = given.uMistFrom;
if (_e373 < 0f) {
phi_4260_ = mix(1f, (1f - _e371), -(_e373));
} else {
phi_4260_ = mix(1f, _e371, _e373);
}
let _e380 = phi_4260_;
let _e381 = (*c_5);
let _e383 = given.uMist;
(*c_5) = mix(_e381, _e383.xyz, vec3(clamp((_e366 * mix(1f, (1.4f * _e380), abs(_e373))), 0f, 1f)));
}
let _e392 = (*c_5);
let _e394 = given.uEdge;
let _e395 = (*p_1);
return (_e392 * (1f - (_e394 * smoothstep(0.3f, 1.05f, length((_e395 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e281 = (*c_6);
(*c_6) = max(_e281, vec3<f32>(0f, 0f, 0f));
let _e284 = (*c_6)[0u];
let _e286 = (*c_6)[1u];
let _e288 = (*c_6)[2u];
let _e290 = max(_e284, max(_e286, _e288));
let _e293 = (1f + _e290);
let _e295 = (*c_6);
(*c_6) = (_e295 * ((1f + (_e290 * 0.1f)) / _e293));
let _e297 = (*c_6);
(*c_6) = mix(_e297, vec3((_e290 / _e293)), vec3(clamp(((_e290 * 0.07f) - 0.1f), 0f, 1f)));
let _e305 = (*c_6);
return pow(_e305, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e286 = (*p_2);
let _e287 = floor(_e286);
let _e288 = (*p_2);
let _e289 = fract(_e288);
f = ((_e289 * _e289) * (vec2<f32>(3f, 3f) - (_e289 * 2f)));
param_5 = _e287;
let _e294 = hash21_f((&param_5));
param_6 = (_e287 + vec2<f32>(1f, 0f));
let _e296 = hash21_f((&param_6));
let _e298 = f[0u];
param_7 = (_e287 + vec2<f32>(0f, 1f));
let _e301 = hash21_f((&param_7));
param_8 = (_e287 + vec2<f32>(1f, 1f));
let _e303 = hash21_f((&param_8));
let _e304 = f[0u];
let _e307 = f[1u];
return mix(mix(_e294, _e296, _e298), mix(_e301, _e303, _e304), _e307);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_238_: bool;
var phi_245_: bool;
var phi_252_: bool;
let _e282 = (*uv)[0u];
let _e283 = (_e282 < 0f);
phi_238_ = _e283;
if !(_e283) {
let _e285 = (*uv)[0u];
phi_238_ = (_e285 > 1f);
}
let _e288 = phi_238_;
phi_245_ = _e288;
if !(_e288) {
let _e291 = (*uv)[1u];
phi_245_ = (_e291 < 0f);
}
let _e294 = phi_245_;
phi_252_ = _e294;
if !(_e294) {
let _e297 = (*uv)[1u];
phi_252_ = (_e297 > 1f);
}
let _e300 = phi_252_;
if _e300 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e301 = (*uv);
let _e302 = textureSample(uMapT, uMapS, _e301);
return _e302;
}
fn air_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_4098_: f32;
var phi_4099_: vec3<f32>;
let _e283 = given.uOwn[4i];
let _e286 = max(-(_e283), 0f);
let _e289 = given.uOwn[6i];
if (_e289 > 0f) {
let _e292 = (*rd)[1u];
let _e294 = (*rd)[2u];
phi_4098_ = mix(_e292, -(_e294), _e289);
} else {
let _e298 = (*rd)[1u];
phi_4098_ = _e298;
}
let _e300 = phi_4098_;
let _e303 = given.uKind[1i];
let _e312 = given.uLevel;
let _e315 = ((mix(vec3<f32>(1.15f, 1.12f, 1.07f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e303 * 0.2f)), vec3((0.75f * smoothstep(-0.05f, 0.5f, _e300)))) * max(_e283, 0f)) * (1f + (0.08f * _e312)));
phi_4099_ = _e315;
if (_e286 > 0f) {
let _e317 = abs(_e300);
let _e322 = abs((_e300 + 0.02f));
let _e328 = max(_e300, 0f);
let _e335 = given.uKind[3i];
phi_4099_ = (_e315 + ((((((_e303 * _e303) * 0.22f) * exp((_e328 * -1.6f))) + ((mix(_e335, _e303, vec3<f32>(0.35f, 0.35f, 0.35f)) * exp((_e317 * -5.5f))) * (0.5f + (0.2f * _e312)))) + ((((_e335 * 0.6f) + vec3<f32>(0.35f, 0.35f, 0.35f)) * exp((_e322 * -14f))) * 0.5f)) * _e286));
}
let _e350 = phi_4099_;
return _e350;
}
fn haze_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, amount: ptr<function, f32>) -> vec3<f32> {
var q_1: vec3<f32>;
var o: vec2<f32>;
var m: vec4<f32>;
var param_9: vec2<f32>;
var phi_4221_: vec3<f32>;
var phi_4219_: i32;
var phi_4222_: f32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e288 = (*ro)[2u];
let _e291 = (*rd_1)[2u];
let _e292 = ((-1f - _e288) / _e291);
if (_e292 < 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e294 = (*ro);
let _e295 = (*rd_1);
q_1 = (_e294 + (_e295 * _e292));
let _e299 = q_1[1u];
let _e300 = gNy;
let _e302 = (1f - (_e299 / _e300));
phi_4221_ = vec3<f32>(0f, 0f, 0f);
phi_4219_ = 0i;
loop {
let _e304 = phi_4221_;
let _e306 = phi_4219_;
local = _e304;
if (_e306 < 4i) {
o = vec2<f32>((f32((_e306 - (i32(floor((f32(_e306) / f32(2i)))) * 2i))) - 0.5f), (f32((_e306 / 2i)) - 0.5f));
let _e322 = q_1[0u];
let _e324 = o[0u];
let _e327 = gNx;
let _e331 = o[1u];
param_9 = vec2<f32>(fract(((_e322 + (_e324 * 3f)) / _e327)), clamp((_e302 + (_e331 * 0.12f)), 0f, 1f));
let _e336 = piece_f((&param_9));
m = _e336;
let _e339 = m[3u];
local_1 = (_e304 + (_e336.xyz * _e339));
continue;
} else {
break;
}
continuing {
let _e364 = local_1;
phi_4221_ = _e364;
phi_4219_ = (_e306 + 1i);
}
}
let _e345 = (smoothstep(-0.2f, 0.15f, _e302) * smoothstep(1.25f, 0.9f, _e302));
let _e346 = gOther;
phi_4222_ = _e345;
if _e346 {
let _e349 = given.uOwn[4i];
phi_4222_ = (_e345 * (1f - (0.9f * max(_e349, 0f))));
}
let _e355 = phi_4222_;
let _e357 = local;
let _e359 = (*amount);
return (((_e357 * 0.25f) * _e359) * _e355);
}
fn plaster_f(q_2: ptr<function, vec2<f32>>, n: ptr<function, vec3<f32>>, near: ptr<function, f32>) -> vec3<f32> {
var uv_1: vec2<f32>;
var m_1: vec4<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e288 = (*q_2)[0u];
let _e289 = gNx;
let _e293 = (*q_2)[1u];
let _e294 = gNy;
uv_1 = vec2<f32>(fract((_e288 / _e289)), (_e293 / _e294));
let _e298 = uv_1[0u];
let _e300 = uv_1[1u];
param_10 = vec2<f32>(_e298, (1f - _e300));
let _e303 = piece_f((&param_10));
m_1 = _e303;
let _e306 = given.uKind[4i];
let _e310 = given.uOwn[6i];
let _e317 = m_1[3u];
let _e321 = m_1[3u];
let _e328 = given.uKind[1i];
let _e333 = uv_1[0u];
let _e335 = given.uLoop;
let _e340 = gNx;
let _e342 = gS;
let _e344 = (*q_2)[1u];
let _e345 = gS;
let _e349 = length(vec2<f32>((((fract(((_e333 - _e335) + 0.5f)) - 0.5f) * _e340) / _e342), ((_e344 / _e345) - 8.8f)));
let _e351 = given.uHits;
let _e354 = (_e349 - ((1f - _e351) * 20f));
let _e357 = given.uCue;
let _e360 = (_e349 - ((1f - _e357) * 34f));
let _e377 = (*n);
let _e378 = gSun;
let _e384 = (*near);
let _e388 = (*q_2)[0u];
let _e389 = gNx;
let _e394 = (*q_2)[1u];
param_11 = (vec2<f32>((_e388 - (floor((_e388 / _e389)) * _e389)), _e394) * 4f);
let _e397 = noise_f((&param_11));
return (((mix((mix(mix(vec3<f32>(0.78f, 0.76f, 0.72f), (_e306 * 0.6f), vec3((0.75f * max(_e310, 0f)))), (_e303.xyz / vec3(max(_e317, 0.001f))), vec3((0.4f * clamp(_e321, 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e328 * 0.6f)), vec3<f32>(0.3f, 0.3f, 0.3f))), (_e306 * 0.8f), vec3((0.75f * clamp(((_e351 * exp(((_e354 * -0.3f) * (_e354 * 0.3f)))) + ((0.7f * _e357) * exp(((_e360 * -0.25f) * (_e360 * 0.25f))))), 0f, 1f)))) * (0.55f + (0.6f * clamp(dot(_e377, _e378), 0f, 1f)))) * (1f - (0.75f * _e384))) * (0.95f + (0.1f * _e397)));
}
fn stands_f(uv_2: ptr<function, vec2<f32>>) -> f32 {
let _e282 = (*uv_2)[0u];
let _e285 = (*uv_2)[1u];
let _e306 = (*uv_2)[1u];
let _e313 = given.uOwn[1i];
return mix(1f, smoothstep(-0.12f, 0.1f, ((((0.5f * sin(((_e282 * 18.849556f) + (_e285 * 9.900001f)))) + (0.4f * sin((((_e282 * 43.9823f) - (_e285 * 15.3f)) + 1f)))) + (0.3f * sin((((_e282 * 81.68141f) + (_e285 * 23.4f)) + 2f)))) + (0.5f * (_e306 - 0.4f)))), max(-(_e313), 0f));
}
fn made_f(was: ptr<function, vec3<f32>>, d: ptr<function, Dot>, n_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, bare: ptr<function, f32>) -> vec3<f32> {
let _e287 = given.uOwn[4i];
let _e288 = max(_e287, 0f);
let _e291 = given.uOwn[5i];
let _e294 = max(-(_e291), 0f);
let _e295 = (*n_1);
let _e296 = (*rd_2);
let _e299 = clamp(-(dot(_e295, _e296)), 0f, 1f);
let _e300 = (1f - _e299);
let _e301 = (*n_1);
let _e302 = gSun;
let _e303 = (*rd_2);
let _e308 = pow(clamp(dot(_e301, normalize((_e302 - _e303))), 0f, 1f), 70f);
let _e309 = (*n_1);
let _e310 = gSun;
let _e314 = clamp(((dot(_e309, _e310) * 0.8f) + 0.2f), 0f, 1f);
let _e316 = (*d).hue;
let _e317 = (*d).hue;
let _e320 = (_e316 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e317 * 0.55f)));
let _e321 = (*d).hue;
let _e323 = (*n_1);
let _e324 = gSun;
let _e332 = (*d).loud;
let _e345 = (*d).hue;
let _e348 = given.uKind[4i];
let _e352 = (*d).ring;
let _e363 = (*d).loud;
let _e367 = (*d).loud;
let _e371 = (*d).hue;
let _e373 = (*d).ring;
let _e377 = (*d).hue;
let _e381 = (*d).loud;
let _e385 = (*d).loud;
let _e387 = (*d).loud;
let _e394 = (*n_1);
let _e402 = (*d).hue;
let _e403 = (*d).ring;
let _e410 = (*d).loud;
let _e412 = (*d).loud;
(*bare) = mix(1f, clamp((((0.1f + ((0.9f * _e300) * _e300)) + ((0.25f * _e410) * _e412)) + _e308), 0f, 1f), _e294);
let _e418 = (*was);
return mix(mix(mix(_e418, mix(((((_e320 * _e321) * ((0.3f + (0.9f * clamp((0.5f + (0.5f * dot(_e323, _e324))), 0f, 1f))) + (((0.5f * _e332) * _e299) * _e299))) + ((vec3<f32>(1f, 1f, 1f) * _e308) * 0.5f)) + (((_e320 * 0.12f) * _e300) * _e300)), (mix(_e345, _e348, vec3<f32>(0.7f, 0.7f, 0.7f)) * 1.4f), vec3(clamp(_e352, 0f, 1f))), vec3(_e288)), (((((vec3<f32>(0.05f, 0.05f, 0.05f) + _e320) * ((0.025f + (0.2f * _e288)) + ((1.7f * _e314) * _e314))) * (0.55f + (0.75f * _e363))) + ((_e320 * _e367) * 0.06f)) + ((mix(_e371, _e348, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e373) * 0.9f)), vec3(max(_e291, 0f))), (((_e377 * ((0.04f + ((((1.7f * _e300) * _e300) * _e300) * (0.35f + _e381))) + ((((0.3f * _e385) * _e387) * _e299) * _e299))) + (vec3<f32>(0.9f, 0.95f, 1f) * ((_e308 * 1.2f) + (0.4f * pow(clamp(dot(_e394, vec3<f32>(0.49629167f, -0.4466625f, -0.7444375f)), 0f, 1f), 24f))))) + ((_e402 * _e403) * 0.7f)), vec3(_e294));
}
fn shadeDot_f(d_1: ptr<function, Dot>, n_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e283 = (*n_2);
let _e284 = (*rd_3);
let _e287 = clamp(-(dot(_e283, _e284)), 0f, 1f);
let _e289 = (*d_1).hue;
let _e291 = (*d_1).loud;
let _e297 = (*d_1).hue;
let _e301 = (*d_1).loud;
let _e303 = (*d_1).loud;
let _e307 = (*d_1).hue;
let _e311 = (*d_1).loud;
let _e319 = (*rd_3);
let _e322 = (*n_2);
let _e329 = (*d_1).hue;
let _e332 = (*d_1).ring;
return (((((((_e289 * _e291) * (0.04f + (1.05f * pow(_e287, 3.4f)))) + ((((mix(_e297, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * pow(_e287, 12f)) * _e301) * _e303) * 0.9f)) + ((_e307 * pow((1f - _e287), 2.5f)) * (0.02f + (0.32f * _e311)))) + (vec3<f32>(0.012f, 0.016f, 0.022f) * (0.3f + _e287))) + ((vec3<f32>(0.6f, 0.75f, 1f) * pow(clamp(dot(_e322, normalize((vec3<f32>(-0.4506539f, 0.65094453f, -0.61088645f) - _e319))), 0f, 1f), 90f)) * 0.9f)) + (((mix(_e329, vec3<f32>(1f, 0.9f, 0.8f), vec3<f32>(0.22f, 0.22f, 0.22f)) * _e332) * (0.1f + (((0.9f * _e287) * _e287) * _e287))) * 0.9f));
}
fn pushMax_f() -> f32 {
let _e280 = gPush;
return _e280;
}
fn dotAt_f(id: ptr<function, vec2<f32>>) -> Dot {
var uv_3: vec2<f32>;
var m_2: vec4<f32>;
var param_12: vec2<f32>;
var d_2: Dot;
var cell: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var phi_4100_: f32;
var phi_4101_: vec2<f32>;
var phi_4105_: f32;
var phi_4104_: f32;
var phi_4115_: f32;
var phi_4107_: f32;
var phi_4114_: f32;
var phi_4108_: f32;
var phi_4109_: f32;
var phi_4110_: f32;
let _e292 = (*id)[0u];
let _e294 = gNx;
let _e298 = (*id)[1u];
let _e300 = gNy;
let _e303 = vec2<f32>(fract(((_e292 + 0.5f) / _e294)), (1f - ((_e298 + 0.5f) / _e300)));
uv_3 = _e303;
param_12 = _e303;
let _e304 = piece_f((&param_12));
m_2 = _e304;
let _e306 = m_2[3u];
let _e308 = given.uEnergy;
d_2.loud = clamp((_e306 * (0.6f + (0.6f * _e308))), 0f, 1f);
let _e315 = m_2[3u];
d_2.hue = (_e304.xyz / vec3(max(_e315, 0.001f)));
let _e320 = d_2.hue;
let _e323 = d_2.hue;
d_2.hue = max(mix(vec3(dot(_e320, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e323, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e327 = uv_3[0u];
let _e329 = given.uLoop;
let _e333 = (fract(((_e327 - _e329) + 0.5f)) - 0.5f);
let _e334 = (_e333 * 40f);
let _e339 = gOther;
if _e339 {
let _e340 = (*id)[1u];
let _e342 = gS;
phi_4100_ = ((_e340 + 0.5f) / _e342);
} else {
let _e344 = (*id)[1u];
phi_4100_ = (_e344 + 0.5f);
}
let _e347 = phi_4100_;
let _e350 = length(vec2<f32>(_e334, (_e347 - 8.8f)));
let _e352 = given.uHits;
let _e355 = (_e350 - ((1f - _e352) * 20f));
let _e357 = given.uCue;
let _e360 = (_e350 - ((1f - _e357) * 34f));
let _e362 = (-(_e355) * _e355);
let _e366 = (0.7f * _e357);
let _e368 = (-(_e360) * _e360);
d_2.ring = ((_e352 * exp((_e362 * 0.3f))) + (_e366 * exp((_e368 * 0.12f))));
let _e374 = gOther;
if _e374 {
let _e375 = d_2.ring;
d_2.ring = mix(_e375, ((_e352 * exp((_e362 * 0.09f))) + (_e366 * exp((_e368 * 0.06f)))), 0.8f);
}
let _e384 = d_2.loud;
let _e388 = d_2.ring;
d_2.r = min(0.45f, ((0.11f + (0.31f * sqrt(_e384))) + (0.2f * _e388)));
let _e393 = (*id);
let _e394 = (_e393 + vec2<f32>(0.5f, 0.5f));
let _e395 = pushMax_f();
let _e396 = d_2.loud;
let _e402 = d_2.ring;
d_2.c = vec3<f32>(_e394.x, _e394.y, -((((_e395 * pow(_e396, 1.5f)) * (0.42f + (0.58f * exp((((_e333 * -40f) * _e334) * 0.035f))))) + (1.6f * _e402))));
d_2.reach = 0.5f;
let _e411 = gOther;
if _e411 {
let _e412 = (*id)[0u];
let _e413 = gNx;
let _e418 = (*id)[1u];
let _e419 = vec2<f32>((_e412 - (floor((_e412 / _e413)) * _e413)), _e418);
cell = _e419;
param_13 = (_e419 + vec2<f32>(0.7f, 0.7f));
let _e421 = hash21_f((&param_13));
param_14 = (_e419 + vec2<f32>(33.1f, 33.1f));
let _e423 = hash21_f((&param_14));
let _e426 = given.uOwn[2i];
let _e427 = (_e426 != 0f);
phi_4105_ = _e423;
phi_4104_ = _e421;
if _e427 {
if (_e426 > 0f) {
let _e430 = cell[1u];
phi_4101_ = vec2<f32>(5.5f, _e430);
} else {
let _e433 = cell[0u];
phi_4101_ = vec2<f32>(_e433, 5.5f);
}
let _e436 = phi_4101_;
param_15 = _e436;
let _e437 = hash21_f((&param_15));
let _e438 = abs(_e426);
param_16 = (_e436 + vec2<f32>(31f, 31f));
let _e441 = hash21_f((&param_16));
phi_4105_ = mix(_e423, _e441, _e438);
phi_4104_ = mix(_e421, _e437, _e438);
}
let _e444 = phi_4105_;
let _e446 = phi_4104_;
let _e449 = given.uOwn[1i];
let _e451 = abs(_e426);
let _e455 = given.uOwn[3i];
let _e456 = abs(_e455);
let _e459 = given.uOwn[4i];
let _e465 = given.uOwn[5i];
let _e469 = given.uOwn[6i];
let _e472 = max(max(max(abs(_e449), _e451), max(_e456, abs(_e459))), max(abs(_e465), abs(_e469)));
let _e473 = d_2.hue;
let _e476 = given.uKind[1i];
let _e479 = given.uKind[0i];
let _e481 = uv_3[1u];
let _e490 = m_2[3u];
d_2.hue = mix(_e473, mix(_e476, _e479, vec3(clamp((((_e481 * 1.2f) - 0.2f) + (0.4f * (_e446 - 0.5f))), 0f, 1f))), vec3(smoothstep(0.12f, 0f, _e490)));
let _e494 = d_2.r;
d_2.r = max(_e494, (_e472 * (0.16f + (0.12f * _e444))));
let _e499 = d_2.loud;
d_2.loud = max(_e499, (0.2f * _e472));
let _e504 = d_2.c[2u];
let _e505 = gS;
let _e508 = gS;
let _e512 = d_2.ring;
let _e514 = ((_e504 * min(_e505, 1f)) - ((0.5f * (1f - min(_e508, 1f))) * _e512));
phi_4115_ = 1f;
phi_4107_ = _e514;
if (_e449 > 0f) {
let _e524 = (vec2<f32>((fract((_e446 * 57.31f)) - 0.5f), (fract((_e444 * 91.7f)) - 0.5f)) * (_e449 * 0.42f));
let _e527 = d_2.r;
let _e535 = length(_e524);
d_2.r = min((_e527 * mix(1f, ((0.5f + ((0.9f * _e444) * _e444)) + (0.35f * _e446)), _e449)), (0.48f - _e535));
let _e538 = d_2.c;
let _e540 = (_e538.xy + _e524);
d_2.c[0u] = _e540.x;
d_2.c[1u] = _e540.y;
let _e547 = d_2.reach;
d_2.reach = (_e547 - _e535);
phi_4115_ = mix(1f, smoothstep(0.22f, 0.34f, _e446), _e449);
phi_4107_ = (_e514 - ((_e449 * 0.9f) * fract((_e446 * 17.3f))));
}
let _e555 = phi_4115_;
let _e557 = phi_4107_;
phi_4114_ = _e555;
if (_e449 < 0f) {
let _e559 = uv_3[0u];
let _e560 = uv_3[1u];
param_17 = vec2<f32>(_e559, (1f - _e560));
let _e563 = stands_f((&param_17));
phi_4114_ = _e563;
}
let _e565 = phi_4114_;
phi_4108_ = _e557;
if (_e455 > 0f) {
let _e567 = gFold;
let _e568 = uv_3[0u];
let _e570 = uv_3[1u];
let _e573 = given.uTime;
phi_4108_ = (_e557 - (_e567 * (0.5f + (0.5f * sin((((31.415926f * _e568) + (0.9f * sin(((_e570 * 5f) + (_e573 * 0.11f))))) + (0.3f * sin((_e573 * 0.17f)))))))));
}
let _e589 = phi_4108_;
phi_4109_ = _e589;
if (_e455 < 0f) {
let _e591 = gFold;
let _e592 = uv_3[1u];
let _e594 = uv_3[0u];
let _e600 = given.uTime;
phi_4109_ = (_e589 - (_e591 * (0.5f + (0.5f * sin((((_e592 * 8f) + (0.9f * sin((12.566371f * _e594)))) + (_e600 * 0.22f)))))));
}
let _e609 = phi_4109_;
phi_4110_ = _e609;
if _e427 {
let _e616 = d_2.r;
let _e617 = d_2.r;
d_2.r = mix(_e616, (0.17f + (0.5f * _e617)), _e451);
phi_4110_ = (_e609 * (1f - ((0.8f * _e451) * (1f - min(_e456, 1f)))));
}
let _e622 = phi_4110_;
let _e623 = gPush;
let _e625 = gFold;
let _e626 = ((1.35f * _e623) + _e625);
d_2.c[2u] = max(_e622, (-1.6f - _e626));
let _e630 = d_2.r;
d_2.r = max((_e630 * _e565), 0.006f);
let _e633 = d_2.loud;
d_2.loud = (_e633 * _e565);
let _e635 = d_2.ring;
d_2.ring = (_e635 * _e565);
let _e637 = d_2.reach;
let _e638 = d_2.r;
d_2.reach = max(_e637, (_e638 + 0.02f));
}
let _e641 = d_2;
return _e641;
}
fn wall_f(ro_1: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>, soft: ptr<function, f32>, focus: ptr<function, f32>) -> vec4<f32> {
var param_18: vec3<f32>;
var inv: vec3<f32>;
var id_1: vec2<f32>;
var stp: vec2<f32>;
var tMax: vec2<f32>;
var tDel: vec2<f32>;
var d_3: Dot;
var param_19: vec2<f32>;
var param_20: Dot;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: Dot;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: Dot;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: f32;
var q_3: vec3<f32>;
var d_4: Dot;
var param_31: vec2<f32>;
var lv: vec3<f32>;
var m_3: vec4<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var e: Dot;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var phi_4128_: f32;
var phi_4118_: vec3<f32>;
var phi_4153_: vec3<f32>;
var phi_4142_: f32;
var phi_4119_: i32;
var phi_1733_: bool;
var phi_4120_: i32;
var phi_4121_: i32;
var phi_1753_: bool;
var phi_4134_: f32;
var phi_1892_: bool;
var phi_4130_: f32;
var phi_4145_: vec3<f32>;
var phi_4144_: f32;
var phi_4159_: vec3<f32>;
var phi_4156_: f32;
var phi_4157_: f32;
var phi_4160_: f32;
var phi_4183_: vec3<f32>;
var phi_4176_: f32;
var phi_4181_: vec3<f32>;
var phi_4174_: f32;
var phi_2127_: bool;
var phi_2134_: bool;
var phi_4196_: f32;
var phi_4202_: f32;
var phi_4197_: i32;
var phi_4201_: f32;
var phi_4203_: vec3<f32>;
var phi_4185_: f32;
var phi_4184_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
let _e316 = given.uVar;
let _e317 = (0.05f * _e316);
let _e318 = gOther;
phi_4128_ = _e317;
if _e318 {
let _e321 = given.uOwn[4i];
let _e322 = abs(_e321);
let _e325 = given.uOwn[6i];
let _e334 = gS;
phi_4128_ = (max((_e317 * (1f - (0.65f * max(_e322, max(_e325, 0f))))), (0.011f * max(_e322, _e325))) / max(_e334, 0.6f));
}
let _e338 = phi_4128_;
let _e339 = (*rd_4);
let _e343 = (*rd_4);
(*rd_4) = (_e343 + (step(abs(_e339), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e345 = pushMax_f();
let _e346 = gOther;
let _e349 = gFold;
let _e350 = ((_e345 * select(1f, 1.35f, _e346)) + _e349);
let _e354 = gOther;
if _e354 {
let _e355 = (*rd_4);
param_18 = _e355;
let _e356 = air_f((&param_18));
phi_4118_ = _e356;
} else {
phi_4118_ = vec3<f32>(0f, 0f, 0f);
}
let _e358 = phi_4118_;
let _e359 = (*rd_4);
let _e360 = (vec3<f32>(1f, 1f, 1f) / _e359);
inv = _e360;
let _e362 = (*ro_1)[2u];
let _e365 = inv[2u];
let _e366 = (((-2.1f - _e350) - _e362) * _e365);
let _e367 = (*ro_1)[2u];
let _e369 = inv[2u];
let _e370 = ((0.55f - _e367) * _e369);
let _e371 = gBase;
let _e373 = (*ro_1)[1u];
let _e376 = inv[1u];
let _e377 = ((_e371 - _e373) * _e376);
let _e378 = gNy;
let _e379 = (*ro_1)[1u];
let _e381 = inv[1u];
let _e382 = ((_e378 - _e379) * _e381);
let _e386 = max(max(min(_e366, _e370), min(_e377, _e382)), 0f);
let _e389 = min(max(_e366, _e370), max(_e377, _e382));
if (_e389 <= _e386) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e391 = (*ro_1);
let _e392 = (*rd_4);
let _e397 = floor((_e391 + (_e392 * (_e386 + 0.001f))).xy);
id_1 = _e397;
let _e398 = (*rd_4);
let _e400 = sign(_e398.xy);
stp = _e400;
let _e403 = (*ro_1);
let _e406 = _e360.xy;
tMax = (((_e397 + max(_e400, vec2<f32>(0f, 0f))) - _e403.xy) * _e406);
tDel = abs(_e406);
phi_4153_ = vec3<f32>(0f, 0f, 0f);
phi_4142_ = 0f;
phi_4119_ = 0i;
loop {
let _e410 = phi_4153_;
let _e412 = phi_4142_;
let _e414 = phi_4119_;
phi_4181_ = _e410;
phi_4174_ = _e412;
if (_e414 < 60i) {
let _e416 = gOther;
if _e416 {
let _e417 = (*soft);
if (_e417 > 2f) {
phi_4120_ = 28i;
} else {
let _e419 = (_e316 < 0.5f);
phi_1733_ = _e419;
if _e419 {
let _e422 = given.uOwn[6i];
phi_1733_ = (_e422 < 0.5f);
}
let _e425 = phi_1733_;
phi_4120_ = select(46i, 60i, _e425);
}
let _e428 = phi_4120_;
phi_4121_ = _e428;
} else {
phi_4121_ = 44i;
}
let _e430 = phi_4121_;
if (_e414 >= _e430) {
phi_4181_ = _e410;
phi_4174_ = _e412;
break;
}
let _e433 = id_1[1u];
let _e434 = (_e433 >= 0f);
phi_1753_ = _e434;
if _e434 {
let _e435 = id_1[1u];
let _e436 = gNy;
phi_1753_ = (_e435 < _e436);
}
let _e439 = phi_1753_;
phi_4183_ = _e410;
phi_4176_ = _e412;
if _e439 {
let _e440 = id_1;
param_19 = _e440;
let _e441 = dotAt_f((&param_19));
d_3 = _e441;
let _e442 = gRod;
phi_4134_ = 1f;
if (_e442 > 0f) {
let _e444 = (*ro_1);
let _e446 = d_3.c;
let _e447 = (_e444 - _e446);
let _e448 = (*rd_4);
let _e449 = gAxis;
let _e450 = dot(_e448, _e449);
let _e453 = gAxis;
let _e455 = (*rd_4);
let _e460 = ((dot(_e453, _e447) - (_e450 * dot(_e455, _e447))) / max((1f - (_e450 * _e450)), 0.02f));
let _e463 = given.uOwn[2i];
let _e467 = gRod;
let _e472 = gAxis;
let _e473 = gRod;
let _e475 = gRod;
let _e478 = d_3.c;
d_3.c = (_e478 + (_e472 * clamp(_e460, -(_e473), _e475)));
phi_4134_ = (1f - (smoothstep(0.75f, 1f, abs(_e463)) * smoothstep(0.04f, 0.14f, (abs(_e460) - _e467))));
}
let _e481 = phi_4134_;
let _e483 = d_3.c;
let _e484 = (*ro_1);
let _e485 = (_e483 - _e484);
let _e486 = (*rd_4);
let _e487 = dot(_e485, _e486);
let _e490 = (dot(_e485, _e485) - (_e487 * _e487));
let _e492 = sqrt(max(_e490, 0f));
let _e493 = (*soft);
let _e494 = gS;
let _e496 = (*focus);
let _e505 = given.uRes[1u];
let _e509 = d_3.r;
let _e512 = max(min(((_e493 * (0.01f + ((0.0035f / _e494) * abs((_e487 - _e496))))) + ((_e487 * 1.1f) / _e505)), (0.49f - _e509)), 0.004f);
let _e513 = d_3.r;
let _e515 = d_3.r;
let _e518 = step(0f, _e487);
let _e522 = exp((-(_e487) * _e338));
let _e523 = gOther;
phi_1892_ = _e523;
if _e523 {
let _e524 = d_3.r;
phi_1892_ = (_e524 < 0.007f);
}
let _e527 = phi_1892_;
phi_4130_ = (smoothstep((_e513 + _e512), (_e515 - _e512), _e492) * _e518);
if _e527 {
phi_4130_ = 0f;
}
let _e529 = phi_4130_;
phi_4159_ = _e410;
phi_4156_ = _e412;
if (_e529 > 0f) {
let _e531 = d_3.r;
let _e532 = d_3.r;
let _e537 = (*ro_1);
let _e538 = (*rd_4);
let _e542 = d_3.c;
let _e544 = normalize(((_e537 + (_e538 * (_e487 - sqrt(max(((_e531 * _e532) - _e490), 0f))))) - _e542));
let _e545 = d_3;
param_20 = _e545;
param_21 = _e544;
let _e546 = (*rd_4);
param_22 = _e546;
let _e547 = shadeDot_f((&param_20), (&param_21), (&param_22));
let _e549 = gOther;
phi_4145_ = (_e547 * _e522);
phi_4144_ = _e529;
if _e549 {
let _e550 = d_3;
param_23 = _e550;
param_24 = _e544;
let _e551 = (*rd_4);
param_25 = _e551;
let _e552 = shadeDot_f((&param_23), (&param_24), (&param_25));
param_26 = _e552;
let _e553 = d_3;
param_27 = _e553;
param_28 = _e544;
let _e554 = (*rd_4);
param_29 = _e554;
let _e555 = made_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e556 = param_30;
phi_4145_ = ((_e555 * _e522) + (_e358 * (1f - _e522)));
phi_4144_ = (_e529 * (_e556 * _e481));
}
let _e564 = phi_4145_;
let _e566 = phi_4144_;
let _e568 = ((1f - _e412) * _e566);
phi_4159_ = (_e410 + (_e564 * _e568));
phi_4156_ = (_e412 + _e568);
}
let _e573 = phi_4159_;
let _e575 = phi_4156_;
let _e577 = d_3.reach;
let _e579 = d_3.reach;
let _e580 = d_3.r;
let _e583 = clamp(((_e577 - _e492) / (_e579 - _e580)), 0f, 1f);
let _e584 = gOther;
phi_4157_ = _e583;
if _e584 {
let _e587 = given.uOwn[4i];
let _e590 = given.uOwn[5i];
let _e597 = given.uOwn[2i];
phi_4157_ = (_e583 * sqrt(max(((1f - (0.85f * max(max(_e587, _e590), 0f))) * (1f - (0.85f * abs(_e597)))), 0f)));
}
let _e606 = phi_4157_;
let _e609 = d_3.hue;
let _e612 = d_3.loud;
let _e613 = d_3.loud;
let _e614 = (_e612 * _e613);
let _e617 = d_3.ring;
let _e626 = (_e573 + ((((((_e609 * (1f - _e575)) * (0.4f * (_e614 + _e617))) * _e606) * _e606) * _e522) * _e518));
let _e627 = gOther;
if _e627 {
let _e628 = (*soft);
phi_4160_ = select(0.93f, 0.8f, (_e628 > 2f));
} else {
phi_4160_ = 0.985f;
}
let _e632 = phi_4160_;
if (_e575 > _e632) {
phi_4181_ = _e626;
phi_4174_ = _e575;
break;
}
phi_4183_ = _e626;
phi_4176_ = _e575;
}
let _e635 = phi_4183_;
let _e637 = phi_4176_;
let _e639 = tMax[0u];
let _e641 = tMax[1u];
local_2 = _e635;
local_3 = _e637;
if (min(_e639, _e641) > _e389) {
phi_4181_ = _e635;
phi_4174_ = _e637;
break;
}
let _e644 = tMax[0u];
let _e645 = tMax[1u];
if (_e644 < _e645) {
let _e648 = tDel[0u];
let _e649 = tMax[0u];
tMax[0u] = (_e649 + _e648);
let _e652 = stp[0u];
let _e654 = id_1[0u];
id_1[0u] = (_e654 + _e652);
} else {
let _e657 = tDel[1u];
let _e658 = tMax[1u];
tMax[1u] = (_e658 + _e657);
let _e661 = stp[1u];
let _e662 = id_1[1u];
id_1[1u] = (_e662 + _e661);
}
continue;
} else {
break;
}
continuing {
let _e915 = local_2;
phi_4153_ = _e915;
let _e918 = local_3;
phi_4142_ = _e918;
phi_4119_ = (_e414 + 1i);
}
}
let _e666 = phi_4181_;
let _e668 = phi_4174_;
let _e669 = (*ro_1)[2u];
let _e671 = inv[2u];
let _e672 = ((0.55f - _e669) * _e671);
let _e673 = (*ro_1);
let _e674 = (*rd_4);
let _e676 = (_e673 + (_e674 * _e672));
q_3 = _e676;
let _e677 = gOther;
let _e681 = ((_e668 < select(0.985f, 0.93f, _e677)) && (_e672 > 0f));
phi_2127_ = _e681;
if _e681 {
let _e683 = q_3[1u];
let _e684 = gBase;
phi_2127_ = (_e683 > _e684);
}
let _e687 = phi_2127_;
phi_2134_ = _e687;
if _e687 {
let _e689 = q_3[1u];
let _e690 = gNy;
phi_2134_ = (_e689 < _e690);
}
let _e693 = phi_2134_;
phi_4185_ = _e668;
phi_4184_ = _e666;
if _e693 {
let _e694 = _e676.xy;
param_31 = floor(_e694);
let _e696 = dotAt_f((&param_31));
d_4 = _e696;
let _e698 = d_4.c;
let _e699 = (_e698 - _e676);
lv = _e699;
let _e700 = dot(_e699, _e699);
let _e705 = d_4.loud;
let _e707 = d_4.r;
let _e709 = d_4.r;
let _e713 = lv[2u];
let _e724 = q_3[0u];
let _e725 = gNx;
let _e729 = q_3[1u];
let _e730 = gNy;
param_32 = vec2<f32>(fract((_e724 / _e725)), (1f - (_e729 / _e730)));
let _e734 = piece_f((&param_32));
m_3 = _e734;
let _e736 = d_4.hue;
let _e741 = m_3[3u];
let _e744 = (((_e736 * ((((((_e705 * _e707) * _e709) * 2.2f) * -(_e713)) / ((_e700 * sqrt(_e700)) + 0.02f)) * smoothstep(0.5f, 0.12f, length(abs((fract(_e694) - vec2<f32>(0.5f, 0.5f))))))) * 0.4f) + ((_e734.xyz * _e741) * 0.008f));
let _e745 = gOther;
if _e745 {
let _e748 = given.uOwn[4i];
let _e749 = max(_e748, 0f);
let _e755 = given.uOwn[1i];
if (_e755 < 0f) {
let _e757 = q_3[0u];
let _e758 = gNx;
let _e761 = q_3[1u];
let _e762 = gNy;
param_33 = vec2<f32>(fract((_e757 / _e758)), (_e761 / _e762));
let _e765 = stands_f((&param_33));
phi_4196_ = _e765;
} else {
phi_4196_ = 1f;
}
let _e767 = phi_4196_;
let _e770 = given.uOwn[5i];
let _e773 = max(_e749, (0.12f * max(_e770, 0f)));
let _e776 = given.uOwn[6i];
let _e778 = q_3[1u];
let _e779 = gNy;
let _e782 = q_3[1u];
let _e783 = gNy;
let _e788 = (_e773 > 0f);
let _e789 = (*soft);
phi_4201_ = 0f;
if (_e788 && (_e789 < 2f)) {
let _e792 = gSun;
let _e794 = (_e792.xy * 1.15f);
phi_4202_ = 0f;
phi_4197_ = 0i;
loop {
let _e800 = phi_4202_;
let _e802 = phi_4197_;
local_5 = _e800;
if (_e802 < 4i) {
param_34 = (floor(((_e694 + (_e794 * 0.4f)) - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e802 - (i32(floor((f32(_e802) / f32(2i)))) * 2i))), f32((_e802 / 2i))));
let _e816 = dotAt_f((&param_34));
e = _e816;
let _e818 = e.c;
let _e823 = e.c[2u];
let _e830 = given.uOwn[2i];
let _e838 = e.r;
let _e841 = e.r;
let _e845 = e.c[2u];
let _e849 = e.r;
local_4 = max(_e800, ((smoothstep(((_e838 * 1.15f) + 0.12f), (_e841 * 0.75f), length((((_e694 - _e818.xy) + (_e794 * clamp((0.55f - _e823), 0f, 0.6f))) * (vec2<f32>(1f, 1f) - vec2<f32>(max(_e830, 0f), max(-(_e830), 0f)))))) * exp((0.25f * _e845))) * step(0.007f, _e849)));
continue;
} else {
break;
}
continuing {
let _e942 = local_4;
phi_4202_ = _e942;
phi_4197_ = (_e802 + 1i);
}
}
let _e946 = local_5;
phi_4201_ = _e946;
}
let _e855 = phi_4201_;
let _e861 = given.uOwn[2i];
if _e788 {
param_35 = _e694;
param_36 = vec3<f32>(0f, 0f, -1f);
param_37 = _e855;
let _e866 = plaster_f((&param_35), (&param_36), (&param_37));
phi_4203_ = (_e866 * _e773);
} else {
phi_4203_ = vec3<f32>(0f, 0f, 0f);
}
let _e869 = phi_4203_;
let _e875 = given.uKind[1i];
let _e881 = (exp((-(_e672) * _e338)) * (1f - (max(_e776, 0f) * max(smoothstep(0.75f, 1f, (_e778 / _e779)), smoothstep(0.22f, 0f, (_e782 / _e783))))));
let _e883 = ((1f - _e668) * _e767);
let _e889 = (_e666 + (((((((_e744 * (1f - (0.8f * _e749))) * (1f - (0.8f * abs(_e861)))) + _e869) + (((_e875 * _e875) * max(-(_e748), 0f)) * 0.03f)) * _e881) + (_e358 * (1f - _e881))) * _e883));
return vec4<f32>(_e889.x, _e889.y, _e889.z, (_e668 + _e883));
}
phi_4185_ = 1f;
phi_4184_ = (_e666 + ((_e744 * (1f - _e668)) * exp(((_e672 * -0.05f) * _e316))));
}
let _e904 = phi_4185_;
let _e906 = phi_4184_;
return vec4<f32>(_e906.x, _e906.y, _e906.z, _e904);
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var ta: vec3<f32>;
var rd_5: vec3<f32>;
var w: vec4<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: vec3<f32>;
var f_1: vec3<f32>;
var rip: vec2<f32>;
var m_4: vec4<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var base: vec4<f32>;
var param_53: vec2<f32>;
var param_54: vec3<f32>;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var phi_2566_: bool;
var phi_2573_: bool;
var phi_2580_: bool;
var phi_2587_: bool;
var phi_2594_: bool;
var phi_2601_: bool;
var phi_2609_: bool;
var phi_4226_: f32;
var phi_4223_: f32;
var phi_4238_: f32;
var phi_4227_: vec3<f32>;
var phi_4228_: vec3<f32>;
var phi_4236_: vec3<f32>;
var phi_4234_: vec3<f32>;
var phi_4245_: f32;
var phi_4246_: vec3<f32>;
var phi_4247_: f32;
var phi_3087_: bool;
var phi_4254_: vec3<f32>;
var phi_4253_: vec3<f32>;
var phi_3491_: bool;
var phi_3492_: bool;
var phi_4256_: vec3<f32>;
let _e311 = given.uOwn[0i];
let _e312 = (_e311 != 0f);
phi_2566_ = _e312;
if !(_e312) {
let _e316 = given.uOwn[1i];
phi_2566_ = (_e316 != 0f);
}
let _e319 = phi_2566_;
phi_2573_ = _e319;
if !(_e319) {
let _e323 = given.uOwn[2i];
phi_2573_ = (_e323 != 0f);
}
let _e326 = phi_2573_;
phi_2580_ = _e326;
if !(_e326) {
let _e330 = given.uOwn[3i];
phi_2580_ = (_e330 != 0f);
}
let _e333 = phi_2580_;
phi_2587_ = _e333;
if !(_e333) {
let _e337 = given.uOwn[4i];
phi_2587_ = (_e337 != 0f);
}
let _e340 = phi_2587_;
phi_2594_ = _e340;
if !(_e340) {
let _e344 = given.uOwn[5i];
phi_2594_ = (_e344 != 0f);
}
let _e347 = phi_2594_;
phi_2601_ = _e347;
if !(_e347) {
let _e351 = given.uOwn[6i];
phi_2601_ = (_e351 != 0f);
}
let _e354 = phi_2601_;
phi_2609_ = _e354;
if !(_e354) {
let _e358 = given.uOwn[7i];
phi_2609_ = (_e358 != 0f);
}
let _e361 = phi_2609_;
gOther = _e361;
gS = 1f;
gNx = 40f;
gNy = 16f;
let _e363 = given.uVar;
gPush = mix(3.2f, 2.2f, _e363);
gFold = 0f;
gBase = 0f;
gRod = 0f;
gSun = vec3<f32>(-0.4506539f, 0.65094453f, -0.61088645f);
gAxis = vec3<f32>(1f, 0f, 0f);
let _e366 = given.uLoop;
let _e368 = gOther;
phi_4226_ = 0f;
phi_4223_ = (_e366 * 40f);
if _e368 {
if _e312 {
gNy = floor(((16f * exp2((_e311 * select(1.5f, 1f, (_e311 > 0f))))) + 0.5f));
let _e376 = gNy;
gS = (_e376 * 0.0625f);
let _e378 = gS;
gNx = floor(((40f * _e378) + 0.5f));
}
let _e382 = gS;
let _e384 = gPush;
gPush = (_e384 * min(_e382, 1f));
let _e388 = given.uOwn[3i];
let _e391 = gS;
gFold = ((abs(_e388) * 2.2f) * min(_e391, 1.3f));
let _e396 = given.uOwn[2i];
gRod = (0.5f * abs(_e396));
if (_e396 < 0f) {
gAxis = vec3<f32>(0f, 1f, 0f);
}
let _e400 = gSun;
let _e403 = given.uOwn[5i];
gSun = normalize(mix(_e400, vec3<f32>(-0.72f, 0.6f, -0.34f), vec3(max(_e403, 0f))));
let _e410 = given.uOwn[7i];
let _e413 = gNy;
let _e414 = ((max(_e410, 0f) * 0.3f) * _e413);
gBase = _e414;
let _e415 = gNx;
phi_4226_ = _e414;
phi_4223_ = (_e366 * _e415);
}
let _e418 = phi_4226_;
let _e420 = phi_4223_;
let _e421 = (_e363 < 0.5f);
if _e421 {
let _e424 = given.uTime;
let _e426 = sin((_e424 * 0.09f));
ro_2 = vec3<f32>(((_e420 + 3.5f) + (6.5f * _e426)), (6.6f + sin(((_e424 * 0.063f) + 1f))), (-15.5f + (1.5f * sin((_e424 * 0.05f)))));
ta = vec3<f32>(((_e420 + 1.5f) - (2.5f * _e426)), 7.1f, 0f);
phi_4238_ = 0.86f;
} else {
let _e444 = given.uTime;
ro_2 = vec3<f32>((_e420 - 9f), (2.2f + (0.6f * sin((_e444 * 0.07f)))), (-11f + sin((_e444 * 0.05f))));
ta = vec3<f32>((_e420 + 9f), 6.6f, 0f);
phi_4238_ = 0.75f;
}
let _e456 = phi_4238_;
let _e457 = gOther;
phi_4234_ = vec3<f32>(0f, 1f, 0f);
if _e457 {
let _e460 = given.uOwn[6i];
let _e461 = max(_e460, 0f);
let _e463 = max(-(_e460), 0f);
let _e464 = vec3<f32>(_e420, 0f, 0f);
let _e465 = ro_2;
let _e467 = gS;
ro_2 = (_e464 + ((_e465 - _e464) * _e467));
let _e470 = ta;
let _e472 = gS;
ta = (_e464 + ((_e470 - _e464) * _e472));
let _e478 = ro_2[1u];
ro_2[1u] = (_e478 + (_e418 * mix(0.55f, 0.9f, _e363)));
let _e482 = ta[1u];
ta[1u] = (_e482 + (_e418 * 0.5f));
let _e484 = gPush;
let _e486 = gFold;
let _e488 = gS;
let _e491 = (((_e484 * 1.35f) + _e486) + (2.2f * min(_e488, 1f)));
phi_4236_ = vec3<f32>(0f, 1f, 0f);
if (_e461 > 0f) {
if _e421 {
let _e493 = gS;
let _e496 = given.uTime;
let _e500 = gS;
let _e502 = gS;
phi_4227_ = (_e464 + vec3<f32>(((3f * _e493) * sin((_e496 * 0.07f))), (-1.6f * _e500), ((-6.5f * _e502) - (_e491 * 0.5f))));
} else {
let _e508 = gS;
let _e510 = gNy;
let _e512 = gS;
let _e514 = given.uTime;
let _e519 = gS;
phi_4227_ = (_e464 + vec3<f32>((-9f * _e508), ((0.42f * _e510) + (_e512 * sin((_e514 * 0.07f)))), ((-3.2f * _e519) - (_e491 * 0.6f))));
}
let _e526 = phi_4227_;
if _e421 {
let _e527 = gS;
let _e529 = given.uTime;
let _e533 = gNy;
phi_4228_ = (_e464 + vec3<f32>((_e527 * sin((_e529 * 0.09f))), (0.5f * _e533), -0.5f));
} else {
let _e537 = gS;
let _e539 = gNy;
phi_4228_ = (_e464 + vec3<f32>((6f * _e537), (0.5f * _e539), -1.2f));
}
let _e544 = phi_4228_;
let _e545 = ro_2;
let _e546 = vec3(_e461);
ro_2 = mix(_e545, _e526, _e546);
let _e548 = ta;
ta = mix(_e548, _e544, _e546);
phi_4236_ = mix(vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, -1f), _e546);
}
let _e552 = phi_4236_;
if (_e463 > 0f) {
let _e554 = ro_2;
let _e556 = given.uTime;
let _e561 = gNy;
let _e570 = gS;
let _e575 = vec3(_e463);
ro_2 = mix(_e554, (_e464 + vec3<f32>((0.5f + (2f * sin((_e556 * 0.06f)))), (((0.46f * _e561) + (1.2f * sin((_e556 * 0.05f)))) + (_e418 * 0.4f)), (-(_e491) - (2.6f * _e570)))), _e575);
let _e577 = ta;
let _e579 = gNy;
ta = mix(_e577, (_e464 + vec3<f32>(select(3.5f, 1f, _e421), ((0.5f * _e579) + (_e418 * 0.3f)), 0f)), _e575);
}
let _e587 = ro_2[2u];
ro_2[2u] = min(_e587, -(_e491));
phi_4234_ = _e552;
}
let _e591 = phi_4234_;
let _e592 = ta;
let _e593 = ro_2;
let _e594 = (_e592 - _e593);
let _e595 = normalize(_e594);
let _e597 = normalize(cross(_e591, _e595));
let _e601 = (*p_3)[0u];
let _e605 = (*p_3)[1u];
let _e608 = normalize((((_e595 * _e456) + (_e597 * _e601)) + (cross(_e595, _e597) * _e605)));
rd_5 = _e608;
param_38 = _e593;
param_39 = _e608;
param_40 = 1f;
param_41 = length(_e594);
let _e610 = wall_f((&param_38), (&param_39), (&param_40), (&param_41));
w = _e610;
let _e612 = mix(0.04f, 0.3f, _e363);
let _e614 = w[3u];
let _e617 = ro_2;
param_42 = _e617;
param_43 = _e608;
param_44 = _e612;
let _e618 = haze_f((&param_42), (&param_43), (&param_44));
let _e621 = ro_2[2u];
let _e624 = rd_5[2u];
let _e626 = max(((-1f - _e621) / _e624), 0f);
let _e632 = (_e610.xyz + ((_e618 * (1f - (0.6f * _e614))) * exp(((_e626 * -0.012f) * _e363))));
let _e633 = gOther;
if _e633 {
phi_4245_ = mix(-0.35f, _e418, (step(0.00001f, _e418) * clamp((_e418 * 4f), 0f, 1f)));
} else {
phi_4245_ = -0.35f;
}
let _e640 = phi_4245_;
let _e641 = gOther;
if _e641 {
param_45 = _e608;
let _e642 = air_f((&param_45));
phi_4246_ = _e642;
} else {
phi_4246_ = vec3<f32>(0f, 0f, 0f);
}
let _e644 = phi_4246_;
let _e645 = gOther;
if _e645 {
let _e648 = given.uOwn[6i];
phi_4247_ = max(_e648, 0f);
} else {
phi_4247_ = 0f;
}
let _e651 = phi_4247_;
let _e652 = w[3u];
let _e653 = (_e652 < 0.99f);
phi_3087_ = _e653;
if _e653 {
let _e655 = rd_5[1u];
phi_3087_ = (_e655 < 0f);
}
let _e658 = phi_3087_;
phi_4253_ = _e632;
if (_e658 && (_e651 < 0.999f)) {
let _e662 = ro_2[1u];
let _e665 = rd_5[1u];
let _e666 = ((_e640 - _e662) / _e665);
let _e667 = ro_2;
let _e669 = (_e667 + (_e608 * _e666));
f_1 = _e669;
let _e671 = f_1[2u];
phi_4254_ = _e632;
if (_e671 < 0.55f) {
let _e673 = gNx;
let _e674 = (6.2831855f / _e673);
let _e676 = f_1[0u];
let _e679 = f_1[2u];
let _e683 = f_1[0u];
let _e686 = f_1[2u];
let _e692 = f_1[2u];
let _e694 = f_1[0u];
let _e699 = f_1[2u];
let _e701 = f_1[0u];
rip = vec2<f32>((sin((((_e676 * _e674) * 9f) + (_e679 * 1.3f))) + sin(((((_e683 * _e674) * 23f) - (_e686 * 2.9f)) + 1f))), (sin(((_e692 * 2.1f) + ((_e694 * _e674) * 14f))) + sin(((_e699 * 5.3f) - ((_e701 * _e674) * 31f)))));
let _e709 = rip[1u];
let _e712 = rip[0u];
let _e724 = reflect(_e608, normalize(vec3<f32>(0f, 1f, ((((_e709 * 0.012f) + (_e712 * 0.006f)) / (1f + ((_e666 * _e666) * 0.012f))) * (1f - (0.6f * _e363))))));
param_46 = _e669;
param_47 = _e724;
param_48 = 3f;
param_49 = 0f;
let _e725 = wall_f((&param_46), (&param_47), (&param_48), (&param_49));
m_4 = _e725;
param_50 = _e669;
param_51 = _e724;
param_52 = _e612;
let _e727 = haze_f((&param_50), (&param_51), (&param_52));
let _e728 = (_e725.xyz + _e727);
let _e729 = rd_5[1u];
let _e735 = (0.1f + (0.75f * pow((1f - clamp(-(_e729), 0f, 1f)), 3f)));
let _e736 = f_1[2u];
let _e737 = (0.55f - _e736);
let _e738 = f_1[0u];
let _e739 = gNx;
param_53 = vec2<f32>(fract((_e738 / _e739)), 0.93f);
let _e743 = piece_f((&param_53));
base = _e743;
let _e746 = base[3u];
let _e748 = (_e737 * _e737);
let _e755 = rd_5[1u];
let _e766 = ((_e743.xyz * _e746) * ((0.5f / (1f + (_e748 * 0.6f))) + (((0.5f / (1f + (_e748 * 0.02f))) * pow((1f - clamp(-(_e755), 0f, 1f)), 6f)) * exp((_e666 * -0.03f)))));
let _e767 = gOther;
if _e767 {
let _e770 = given.uOwn[4i];
let _e771 = max(_e770, 0f);
let _e776 = given.uOwn[7i];
let _e778 = max(-(_e776), 0f);
let _e779 = max(_e776, 0f);
let _e780 = max(_e771, max(-(_e770), 0f));
let _e784 = gS;
let _e792 = m_4[3u];
param_54 = _e724;
let _e794 = air_f((&param_54));
let _e797 = rd_5[1u];
let _e804 = mix(_e735, (0.45f + (0.5f * pow((1f - clamp(-(_e797), 0f, 1f)), 2f))), _e779);
let _e807 = gS;
let _e812 = given.uKind[0i];
let _e818 = given.uKind[1i];
let _e824 = gSun[1u];
let _e833 = f_1[0u];
let _e834 = gNx;
let _e839 = f_1[2u];
param_55 = (vec2<f32>((_e833 - (floor((_e833 / _e834)) * _e834)), _e839) * 3f);
let _e842 = noise_f((&param_55));
let _e845 = (mix((vec3<f32>(0.02f, 0.02f, 0.02f) + ((_e812 * 0.1f) * _e812)), (((vec3<f32>(0.78f, 0.76f, 0.72f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e818 * 0.6f)), vec3<f32>(0.35f, 0.35f, 0.35f))) * (0.45f + (0.6f * _e824))) * (1f - (0.45f * exp((((_e736 - 0.55f) * 0.5f) / _e807))))), vec3(_e771)) * (0.9f + (0.2f * _e842)));
let _e848 = ((_e728 + (_e794 * (1f - _e792))) * _e804);
let _e873 = w[3u];
param_56 = ((_e632 + (mix(mix((mix(((_e845 * max(_e771, _e778)) + (_e848 * mix(1f, 0.4f, (_e771 * (1f - _e779))))), (_e845 + ((_e766 * 0.5f) * (1f - (0.7f * _e771)))), vec3(_e778)) + ((_e766 * 0.35f) * (1f - _e771))), (_e848 + (((_e845 * _e771) * 0.25f) * (1f - _e804))), vec3((_e779 * 0.8f))), _e644, vec3(max((1f - exp((((-(_e666) * (0.018f + (0.012f * _e780))) / _e784) * max(_e780, max(_e778, _e779))))), _e651))) * (1f - _e873))) * 1.25f);
let _e881 = tone_f((&param_56));
return _e881;
}
let _e882 = w[3u];
phi_4254_ = (_e632 + ((((_e728 * _e735) + (_e766 * 0.35f)) * (1f - _e882)) * exp(((_e666 * -0.012f) * _e363))));
}
let _e894 = phi_4254_;
phi_4253_ = _e894;
}
let _e896 = phi_4253_;
let _e897 = gOther;
phi_3492_ = _e897;
if _e897 {
let _e899 = rd_5[1u];
let _e902 = ((_e899 >= 0f) || (_e651 >= 0.999f));
phi_3491_ = _e902;
if !(_e902) {
let _e904 = ro_2[2u];
let _e905 = rd_5[2u];
let _e907 = ro_2[1u];
let _e910 = rd_5[1u];
phi_3491_ = ((_e904 + ((_e905 * (_e640 - _e907)) / min(_e910, -0.0001f))) >= 0.55f);
}
let _e916 = phi_3491_;
phi_3492_ = _e916;
}
let _e918 = phi_3492_;
phi_4256_ = _e896;
if _e918 {
let _e919 = w[3u];
phi_4256_ = (_e896 + (_e644 * (1f - _e919)));
}
let _e924 = phi_4256_;
param_57 = (_e924 * 1.25f);
let _e926 = tone_f((&param_57));
return _e926;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e281 = (*a);
let _e282 = cos(_e281);
let _e283 = (*a);
let _e284 = sin(_e283);
return mat2x2<f32>(vec2<f32>(_e282, -(_e284)), vec2<f32>(_e284, _e282));
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_58: f32;
var phi_4257_: f32;
let _e284 = given.uStand[0u];
param_58 = _e284;
let _e285 = rot_f((&param_58));
let _e286 = (*p_4);
(*p_4) = (_e285 * _e286);
let _e290 = given.uBend[0u];
if (_e290 > 1.5f) {
let _e292 = (6.2831855f / _e290);
let _e293 = (*p_4);
let _e294 = length(_e293);
if (_e294 > 0.00001f) {
let _e297 = (*p_4)[1u];
let _e299 = (*p_4)[0u];
phi_4257_ = atan2(_e297, _e299);
} else {
phi_4257_ = 0f;
}
let _e302 = phi_4257_;
let _e309 = abs(((_e302 - (floor((_e302 / _e292)) * _e292)) - (3.1415927f / _e290)));
(*p_4) = (vec2<f32>(cos(_e309), sin(_e309)) * _e294);
}
let _e316 = given.uBend[1u];
let _e318 = (*p_4);
let _e319 = (*p_4);
let _e324 = (*p_4);
(*p_4) = (_e324 * max(0.2f, (1f + ((0.55f * _e316) * dot(_e318, _e319)))));
let _e328 = given.uBend[2u];
let _e331 = (*p_4)[1u];
let _e334 = given.uTime;
let _e338 = (*p_4)[1u];
let _e346 = (*p_4)[0u];
let _e351 = (*p_4)[0u];
let _e360 = (*p_4);
(*p_4) = (_e360 + (vec2<f32>((sin(((_e331 * 9f) + (_e334 * 0.53f))) + (0.6f * sin(((_e338 * 21f) - (_e334 * 0.71f))))), (sin(((_e346 * 8f) - (_e334 * 0.47f))) + (0.6f * sin(((_e351 * 19f) + (_e334 * 0.67f)))))) * (0.02f * _e328)));
let _e362 = (*p_4);
let _e365 = given.uStand[3u];
let _e369 = given.uStand;
return ((_e362 / vec2(_e365)) + _e369.yz);
}
fn main_1() {
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec3<f32>;
var param_62: vec2<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec2<f32>;
var phi_4096_: vec2<f32>;
var phi_4097_: vec3<f32>;
let _e289 = gl_FragCoord_1[0u];
let _e292 = given.uRes[1u];
let _e294 = gl_FragCoord_1[1u];
let _e296 = gl_FragCoord_1;
let _e301 = vec4<f32>(_e289, (_e292 - _e294), _e296.z, _e296.w).xy;
let _e303 = given.uRes;
let _e307 = ((_e301 - (_e303 * 0.5f)) / vec2(_e292));
let _e309 = given.uSize;
let _e312 = (_e307 / vec2((0.5f + _e309)));
let _e314 = given.uWorld;
let _e315 = (_e314 > 0.5f);
phi_4096_ = _e312;
if _e315 {
param_59 = _e312;
let _e316 = worldStand_f((&param_59));
phi_4096_ = _e316;
}
let _e318 = phi_4096_;
param_60 = _e318;
let _e319 = render_f((&param_60));
let _e320 = max(_e319, vec3<f32>(0f, 0f, 0f));
phi_4097_ = _e320;
if _e315 {
param_61 = _e320;
param_62 = _e307;
let _e321 = worldColour_f((&param_61), (&param_62));
phi_4097_ = _e321;
}
let _e323 = phi_4097_;
param_63 = _e323;
let _e325 = given.uHue;
param_64 = _e325;
let _e326 = hueShift_f((&param_63), (&param_64));
param_65 = _e326;
let _e327 = grade_f((&param_65));
let _e329 = given.uTime;
param_66 = (_e301 + vec2((fract(_e329) * 91.7f)));
let _e334 = hash21_f((&param_66));
let _e339 = clamp((_e327 + vec3(((_e334 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e339.x, _e339.y, _e339.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
