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
var<private> lnFine: f32;
var<private> lnSun: vec3<f32>;
var<private> lnBall: f32;
var<private> lnPull: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e284 = (*p);
(*p) = fract((_e284 * vec2<f32>(105.354f, 406.228f)));
let _e287 = (*p);
let _e288 = (*p);
let _e291 = (*p);
(*p) = (_e291 + vec2(dot(_e287, (_e288 + vec2<f32>(47.04f, 47.04f)))));
let _e295 = (*p)[0u];
let _e297 = (*p)[1u];
return fract((_e295 * _e297));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e284 = (*c);
let _e292 = (*c)[2u];
let _e296 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e284.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e296)) * _e292);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e286 = (*c_1);
let _e291 = (*c_1);
let _e297 = (*c_1)[2u];
let _e299 = (*c_1)[1u];
let _e302 = mix(vec4<f32>(_e286.z, _e286.y, -1f, 0.6666667f), vec4<f32>(_e291.y, _e291.z, 0f, -0.33333334f), vec4(step(_e297, _e299)));
q = _e302;
let _e305 = (*c_1)[0u];
let _e310 = (*c_1)[0u];
let _e315 = q[0u];
let _e316 = (*c_1)[0u];
r = mix(vec4<f32>(_e302.x, _e302.y, _e302.w, _e305), vec4<f32>(_e310, _e302.y, _e302.z, _e302.x), vec4(step(_e315, _e316)));
let _e321 = r[0u];
let _e323 = r[3u];
let _e325 = r[1u];
let _e327 = (_e321 - min(_e323, _e325));
let _e329 = r[2u];
let _e330 = r[3u];
let _e331 = r[1u];
let _e338 = r[0u];
let _e341 = r[0u];
return vec3<f32>(abs((_e329 + ((_e330 - _e331) / ((6f * _e327) + 0.000001f)))), (_e327 / (_e338 + 0.000001f)), _e341);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3991_: bool;
let _e288 = given.uCalm;
let _e289 = (_e288 <= 0f);
phi_3991_ = _e289;
if _e289 {
let _e291 = given.uPull;
phi_3991_ = (_e291 <= 0f);
}
let _e294 = phi_3991_;
if _e294 {
let _e295 = (*c_2);
return _e295;
}
let _e296 = (*c_2);
param = _e296;
let _e297 = gradeToHsv_f((&param));
h = _e297;
let _e299 = given.uArcMid;
let _e301 = given.uArcWide;
let _e303 = h[0u];
let _e311 = h[1u];
let _e314 = h[2u];
param_1 = vec3<f32>(fract((_e299 + (_e301 * sin((6.2831855f * (_e303 - 0.32f)))))), (_e311 * 0.9f), _e314);
let _e316 = gradeToRgb_f((&param_1));
let _e317 = (*c_2);
let _e319 = given.uPull;
(*c_2) = mix(_e317, _e316, vec3(_e319));
let _e322 = (*c_2);
let _e324 = (*c_2);
(*c_2) = mix(_e324, vec3(dot(_e322, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e288));
let _e328 = min(_e288, 0.5f);
let _e329 = (*c_2);
return ((_e329 * (1f - (0.2f * _e328))) + vec3((0.024f * _e328)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e285 = (*turn);
let _e286 = (_e285 * 6.2831855f);
let _e287 = cos(_e286);
let _e288 = (*c_3);
let _e290 = (*c_3);
let _e295 = (*c_3);
return (((_e288 * _e287) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e290) * sin(_e286))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e295)) * (1f - _e287)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e284 = (*c_4);
return dot(_e284, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4353_: f32;
var phi_4354_: vec3<f32>;
var phi_4355_: f32;
let _e288 = (*c_5);
let _e292 = given.uTouch[0u];
(*c_5) = (min(_e288, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e292)));
let _e296 = (*c_5);
let _e299 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e296, vec3((1f + (select(1.1f, 0.7f, (_e299 < 0f)) * _e299)))), vec3<f32>(0f, 0f, 0f));
let _e307 = (*c_5);
param_2 = _e307;
let _e308 = worldLight_f((&param_2));
let _e311 = given.uTouch[3u];
phi_4353_ = _e308;
if (_e311 > 0f) {
let _e313 = (*c_5);
(*c_5) = max((_e313 + vec3((_e311 * (1f - (2f * min(_e308, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e321 = (*c_5);
param_3 = _e321;
let _e322 = worldLight_f((&param_3));
phi_4353_ = _e322;
}
let _e324 = phi_4353_;
let _e326 = given.uToned;
if (_e326 > 0f) {
let _e328 = clamp(_e324, 0f, 1f);
if (_e328 < 0.5f) {
let _e332 = given.uTones[0i];
let _e335 = given.uTones[1i];
phi_4354_ = mix(_e332, _e335, vec3(smoothstep(0f, 0.5f, _e328)));
} else {
let _e341 = given.uTones[1i];
let _e344 = given.uTones[2i];
phi_4354_ = mix(_e341, _e344, vec3(smoothstep(0.5f, 1f, _e328)));
}
let _e349 = phi_4354_;
let _e350 = (*c_5);
(*c_5) = mix(_e350, _e349, vec3(_e326));
}
let _e353 = (*c_5);
param_4 = _e353;
let _e354 = worldLight_f((&param_4));
let _e356 = (*c_5);
let _e359 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e354), _e356, vec3((1f + (select(1.2f, 1f, (_e359 < 0f)) * _e359)))), vec3<f32>(0f, 0f, 0f));
let _e369 = given.uMist[3u];
if (_e369 > 0f) {
let _e372 = (*p_1)[1u];
let _e374 = clamp((0.5f + _e372), 0f, 1f);
let _e376 = given.uMistFrom;
if (_e376 < 0f) {
phi_4355_ = mix(1f, (1f - _e374), -(_e376));
} else {
phi_4355_ = mix(1f, _e374, _e376);
}
let _e383 = phi_4355_;
let _e384 = (*c_5);
let _e386 = given.uMist;
(*c_5) = mix(_e384, _e386.xyz, vec3(clamp((_e369 * mix(1f, (1.4f * _e383), abs(_e376))), 0f, 1f)));
}
let _e395 = (*c_5);
let _e397 = given.uEdge;
let _e398 = (*p_1);
return (_e395 * (1f - (_e397 * smoothstep(0.3f, 1.05f, length((_e398 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e284 = (*light);
(*light) = max(_e284, vec3<f32>(0f, 0f, 0f));
let _e286 = (*light);
let _e287 = (*light);
let _e291 = (*light);
(*light) = ((_e286 * (vec3<f32>(1f, 1f, 1f) + (_e287 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e291));
let _e294 = (*light);
return pow(_e294, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e289 = (*p_2);
let _e290 = floor(_e289);
let _e291 = (*p_2);
let _e292 = fract(_e291);
f = ((_e292 * _e292) * (vec2<f32>(3f, 3f) - (_e292 * 2f)));
param_5 = _e290;
let _e297 = hash21_f((&param_5));
param_6 = (_e290 + vec2<f32>(1f, 0f));
let _e299 = hash21_f((&param_6));
let _e301 = f[0u];
param_7 = (_e290 + vec2<f32>(0f, 1f));
let _e304 = hash21_f((&param_7));
param_8 = (_e290 + vec2<f32>(1f, 1f));
let _e306 = hash21_f((&param_8));
let _e307 = f[0u];
let _e310 = f[1u];
return mix(mix(_e297, _e299, _e301), mix(_e304, _e306, _e307), _e310);
}
fn lnJet_f(p_3: ptr<function, vec2<f32>>, under: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
let _e287 = (*p_3)[1u];
let _e288 = abs(_e287);
let _e290 = (*p_3)[0u];
let _e296 = given.uTravel;
let _e299 = (*p_3)[1u];
let _e306 = (_e290 / ((0.006f + (0.085f * _e288)) + ((0.02f * _e288) * sin((((_e288 * 22f) - (_e296 * 1.1f)) + select(2f, 0f, (_e299 > 0f)))))));
let _e310 = (*p_3)[1u];
param_9 = vec2<f32>(((_e288 * 13f) - (_e296 * 0.9f)), select(9f, 2f, (_e310 > 0f)));
let _e314 = noise_f((&param_9));
let _e318 = (-(_e306) * _e306);
let _e328 = (*p_3)[1u];
let _e330 = (*under);
let _e335 = given.uOwn[5i];
let _e339 = given.uKind[1i];
let _e349 = given.uPad;
let _e353 = given.uHits;
return ((((((_e339 * _e339) * 2.2f) + (vec3<f32>(0.25f, 0.2375f, 0.225f) * exp((_e318 * 3f)))) * -(_e335)) * (((((exp(_e318) * smoothstep(0.02f, 0.12f, _e288)) * exp((_e288 * -1.5f))) * (0.45f + (0.9f * _e314))) * 1.3f) * select(_e330, 1f, (_e328 > 0f)))) * ((0.6f + (1.6f * _e349)) + (1.5f * _e353)));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e284 = (*k);
(*k) = clamp(_e284, 0f, 4f);
let _e286 = (*k);
let _e288 = i32(floor(_e286));
let _e291 = given.uKind[_e288];
let _e296 = given.uKind[min((_e288 + 1i), 4i)];
let _e297 = (*k);
return mix(_e291, _e296, vec3(fract(_e297)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e284 = (*n);
return fract((sin((_e284 * 127.1f)) * 43758.547f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_407_: bool;
var phi_414_: bool;
var phi_421_: bool;
let _e285 = (*uv)[0u];
let _e286 = (_e285 < 0f);
phi_407_ = _e286;
if !(_e286) {
let _e288 = (*uv)[0u];
phi_407_ = (_e288 > 1f);
}
let _e291 = phi_407_;
phi_414_ = _e291;
if !(_e291) {
let _e294 = (*uv)[1u];
phi_414_ = (_e294 < 0f);
}
let _e297 = phi_414_;
phi_421_ = _e297;
if !(_e297) {
let _e300 = (*uv)[1u];
phi_421_ = (_e300 > 1f);
}
let _e303 = phi_421_;
if _e303 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e304 = (*uv);
let _e305 = textureSample(uMapT, uMapS, _e304);
return _e305;
}
fn lnFar_f(d: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var pc: vec4<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e295 = (*d)[0u];
let _e297 = (*d)[2u];
let _e300 = (*d)[1u];
let _e303 = vec2<f32>(atan2(_e295, _e297), asin(clamp(_e300, -1f, 1f)));
q_1 = _e303;
let _e305 = q_1[0u];
let _e309 = q_1[1u];
param_10 = ((clamp(vec2<f32>((0.5f + (0.55f * _e305)), (0.5f - (0.8f * _e309))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f)) * 0.98f) + vec2<f32>(0.01f, 0.01f));
let _e316 = piece_f((&param_10));
pc = _e316;
let _e319 = pc[3u];
let _e322 = (_e316.xyz / vec3(max(_e319, 0.02f)));
let _e325 = given.uOwn[0i];
if (_e325 > 0f) {
let _e327 = (_e303 * 26f);
param_11 = floor(_e327);
let _e331 = hash21_f((&param_11));
let _e332 = pc[3u];
let _e336 = ((0.1f + (0.2f * _e332)) + (0.05f * _e331));
let _e342 = given.uKind[i32(floor((_e331 * 2.99f)))];
let _e343 = pc[3u];
let _e347 = mix(_e342, _e322, vec3(clamp((_e343 * 3f), 0f, 1f)));
let _e352 = lnFine;
let _e356 = given.uHits;
let _e368 = given.uTime;
let _e377 = pc[3u];
let _e380 = ((_e325 * mix(0.05f, smoothstep((_e336 + 0.07f), (_e336 - 0.07f), length((fract(_e327) - vec2<f32>(0.5f, 0.5f)))), _e352)) * (((((1.5f * _e356) * exp(-(pow((((length(_e303) - 1f) + _e356) * 4f), 2f)))) + 0.4f) + (0.15f * sin(((_e368 * (0.3f + (0.4f * _e331))) + (_e331 * 40f))))) + (1.5f * _e377)));
let _e383 = (*ink);
(*ink) = (_e383 + ((vec3<f32>(1f, 1f, 1f) - _e347) * _e380));
let _e390 = given.uOwn[3i];
return ((((_e347 * _e347) * _e380) * 1.6f) * (1f - max(_e390, 0f)));
}
let _e394 = q_1[1u];
let _e396 = q_1[0u];
let _e399 = given.uTime;
let _e404 = ((_e394 * 8f) + (0.25f * sin(((_e396 * 2f) + (0.1f * _e399)))));
let _e405 = floor(_e404);
param_12 = (_e405 + 11f);
let _e408 = hash11_f((&param_12));
param_13 = (4f * fract((_e408 * 5f)));
let _e412 = kindColour_f((&param_13));
let _e413 = (_e405 + 12f);
param_14 = _e413;
let _e414 = hash11_f((&param_14));
param_15 = (4f * fract((_e414 * 5f)));
let _e418 = kindColour_f((&param_15));
param_16 = _e413;
let _e423 = hash11_f((&param_16));
let _e427 = smoothstep(0.86f, 1f, fract(_e404));
let _e430 = pc[3u];
let _e434 = given.uLevel;
let _e437 = ((-(_e325) * mix((0.08f + ((1.1f * _e408) * _e408)), (0.08f + (1.1f * pow(_e423, 2f))), _e427)) * ((0.6f + (0.9f * _e430)) + (0.4f * _e434)));
let _e440 = pc[3u];
let _e445 = mix(mix(_e412, _e418, vec3(_e427)), _e322, vec3((0.6f * clamp((_e440 * 2f), 0f, 1f))));
let _e448 = (*ink);
(*ink) = (_e448 + ((vec3<f32>(1f, 1f, 1f) - _e445) * _e437));
let _e454 = given.uOwn[3i];
return (((_e445 * _e445) * _e437) * (1f - max(_e454, 0f)));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e284 = (*p_4);
(*p_4) = fract((_e284 * 0.1031f));
let _e287 = (*p_4);
let _e288 = (*p_4);
let _e292 = (*p_4);
(*p_4) = (_e292 + vec3(dot(_e287, (_e288.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e296 = (*p_4)[0u];
let _e298 = (*p_4)[1u];
let _e301 = (*p_4)[2u];
return fract(((_e296 + _e298) * _e301));
}
fn noise_ff(p_5: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
let _e293 = (*p_5);
let _e294 = floor(_e293);
let _e295 = (*p_5);
let _e296 = fract(_e295);
f_1 = ((_e296 * _e296) * (vec3<f32>(3f, 3f, 3f) - (_e296 * 2f)));
param_17 = _e294;
let _e301 = hash31_f((&param_17));
param_18 = (_e294 + vec3<f32>(1f, 0f, 0f));
let _e303 = hash31_f((&param_18));
let _e305 = f_1[0u];
param_19 = (_e294 + vec3<f32>(0f, 1f, 0f));
let _e308 = hash31_f((&param_19));
param_20 = (_e294 + vec3<f32>(1f, 1f, 0f));
let _e310 = hash31_f((&param_20));
let _e311 = f_1[0u];
let _e314 = f_1[1u];
param_21 = (_e294 + vec3<f32>(0f, 0f, 1f));
let _e317 = hash31_f((&param_21));
param_22 = (_e294 + vec3<f32>(1f, 0f, 1f));
let _e319 = hash31_f((&param_22));
let _e320 = f_1[0u];
param_23 = (_e294 + vec3<f32>(0f, 1f, 1f));
let _e323 = hash31_f((&param_23));
param_24 = (_e294 + vec3<f32>(1f, 1f, 1f));
let _e325 = hash31_f((&param_24));
let _e326 = f_1[0u];
let _e328 = f_1[1u];
let _e331 = f_1[2u];
return mix(mix(mix(_e301, _e303, _e305), mix(_e308, _e310, _e311), _e314), mix(mix(_e317, _e319, _e320), mix(_e323, _e325, _e326), _e328), _e331);
}
fn fbm_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var param_25: vec3<f32>;
var phi_4167_: f32;
var phi_4166_: f32;
var phi_4165_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4167_ = 0.5f;
phi_4166_ = 0f;
phi_4165_ = 0i;
loop {
let _e286 = phi_4167_;
let _e288 = phi_4166_;
let _e290 = phi_4165_;
local = _e288;
if (_e290 < 4i) {
let _e292 = (*p_6);
param_25 = _e292;
let _e293 = noise_ff((&param_25));
let _e296 = (*p_6);
(*p_6) = ((_e296 * 2.03f) + vec3<f32>(3.7f, 3.7f, 3.7f));
local_1 = (_e286 * 0.5f);
local_2 = (_e288 + (_e286 * _e293));
continue;
} else {
break;
}
continuing {
let _e305 = local_1;
phi_4167_ = _e305;
let _e308 = local_2;
phi_4166_ = _e308;
phi_4165_ = (_e290 + 1i);
}
}
let _e302 = local;
return _e302;
}
fn lnStars_f(d_1: ptr<function, vec3<f32>>, n_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_26: vec3<f32>;
var param_27: vec3<f32>;
let _e288 = (*d_1);
let _e289 = (*n_1);
let _e290 = (_e288 * _e289);
let _e291 = floor(_e290);
let _e294 = (*seed);
param_26 = (_e291 + vec3(_e294));
let _e297 = hash31_f((&param_26));
let _e298 = (*seed);
param_27 = ((_e291 + vec3(_e298)) + vec3<f32>(17f, 17f, 17f));
let _e302 = hash31_f((&param_27));
let _e317 = given.uTime;
return (((pow(_e297, 9f) * smoothstep(0.11f, 0f, length(((fract(_e290) - vec3<f32>(0.5f, 0.5f, 0.5f)) - ((vec3<f32>(_e302, fract((_e302 * 13.7f)), fract((_e302 * 91.3f))) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.6f))))) * 5f) * (0.75f + (0.25f * sin(((_e317 * (0.6f + (2f * _e302))) + (_e302 * 30f))))));
}
fn lnBehind_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_28: vec3<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var phi_642_: bool;
var phi_4170_: vec3<f32>;
var phi_701_: bool;
var phi_4171_: vec3<f32>;
var phi_4172_: vec3<f32>;
var phi_4173_: vec3<f32>;
let _e299 = (*d_2);
param_28 = _e299;
param_29 = 26f;
param_30 = 1f;
let _e300 = lnStars_f((&param_28), (&param_29), (&param_30));
let _e301 = (*d_2);
param_31 = _e301.zxy;
param_32 = 55f;
param_33 = 4f;
let _e303 = lnStars_f((&param_31), (&param_32), (&param_33));
let _e306 = (*d_2);
let _e312 = (*d_2);
param_34 = ((_e312 * 3.5f) + vec3<f32>(2f, 2f, 2f));
let _e315 = noise_ff((&param_34));
let _e317 = (*d_2);
param_35 = (_e317 * 9f);
let _e319 = noise_ff((&param_35));
let _e322 = (exp(-(pow((dot(_e306, vec3<f32>(0.28221625f, 0.94072086f, 0.18814418f)) * 3.2f), 2f))) * ((0.65f * _e315) + (0.35f * _e319)));
let _e327 = ((vec3<f32>(0.85f, 0.9f, 1f) * (_e300 + (0.6f * _e303))) + (((vec3<f32>(0.25f, 0.3f, 0.6f) * _e322) * _e322) * 0.06f));
let _e330 = given.uOwn[6i];
let _e331 = (_e330 < 0f);
phi_642_ = _e331;
if _e331 {
let _e333 = given.uVar;
phi_642_ = (_e333 > 0.5f);
}
let _e336 = phi_642_;
phi_4170_ = _e327;
if _e336 {
let _e337 = (*d_2);
param_36 = ((_e337 * 7f) + vec3<f32>(3f, 3f, 3f));
let _e340 = fbm_f((&param_36));
let _e341 = (*d_2);
let _e350 = given.uKind[1i];
let _e354 = given.uKind[2i];
let _e364 = given.uLevel;
phi_4170_ = (_e327 - (((mix((_e350 * _e350), _e354, vec3(_e340)) * (_e330 * exp(-(pow((dot(_e341, vec3<f32>(0.28221625f, 0.94072086f, 0.18814418f)) * 2.4f), 2f))))) * (((1.5f * _e340) * _e340) + (0.2f * _e322))) * (0.5f + (0.8f * _e364))));
}
let _e370 = phi_4170_;
let _e371 = (_e330 > 0f);
phi_701_ = _e371;
if _e371 {
let _e373 = given.uVar;
phi_701_ = (_e373 > 0.5f);
}
let _e376 = phi_701_;
phi_4171_ = _e370;
if _e376 {
let _e378 = normalize(cross(vec3<f32>(0f, 1f, 0f), vec3<f32>(0.37321907f, 0.26658505f, 0.88861686f)));
let _e380 = (*d_2);
let _e384 = (acos(clamp(dot(_e380, vec3<f32>(0.37321907f, 0.26658505f, 0.88861686f)), -1f, 1f)) * 70f);
param_37 = ((floor(_e384) * 1.7f) + 3f);
let _e388 = hash11_f((&param_37));
let _e390 = floor((_e388 * 4.99f));
let _e391 = (*d_2);
let _e393 = (*d_2);
let _e395 = atan2(dot(_e391, cross(vec3<f32>(0.37321907f, 0.26658505f, 0.88861686f), _e378)), dot(_e393, _e378));
let _e401 = given.uTime;
let _e406 = fract((((_e395 * 0.4774648f) + (_e388 * 7f)) + ((_e401 * 0.006f) * (1f + _e388))));
let _e408 = (0.7f * _e388);
let _e413 = fract(_e384);
let _e415 = lnFine;
let _e430 = given.uKind[i32(_e390)];
param_38 = vec2<f32>(_e406, (0.1f + (0.2f * _e390)));
let _e437 = piece_f((&param_38));
let _e442 = given.uLevel;
phi_4171_ = (_e370 + ((mix(vec3<f32>(0.9f, 0.9f, 0.9f), (_e430 * 1.6f), vec3<f32>(0.7f, 0.7f, 0.7f)) * ((((_e330 * _e415) * (smoothstep(0f, 0.25f, _e406) * smoothstep((0.25f + _e408), (0.2f + _e408), _e406))) * exp((((0.5f - _e413) * (_e413 - 0.5f)) * 60f))) * step(0.35f, fract((_e388 * 37f))))) * ((0.35f + (1.1f * _e437.w)) + (0.3f * _e442))));
}
let _e448 = phi_4171_;
let _e451 = given.uOwn[3i];
phi_4172_ = _e448;
if (_e451 < 0f) {
let _e453 = (*d_2);
let _e456 = given.uTime;
param_39 = ((_e453 * 2.9f) + vec3<f32>(0f, (_e456 * 0.01f), 0f));
let _e460 = fbm_f((&param_39));
let _e461 = (*d_2);
param_40 = (((_e461.zxy * 6f) - vec3<f32>(4f, 4f, 4f)) + vec3((1.8f * _e460)));
let _e468 = fbm_f((&param_40));
let _e471 = given.uKind[0i];
let _e474 = given.uDrone;
let _e480 = given.uKind[1i];
let _e483 = given.uPad;
let _e492 = given.uKind[2i];
let _e495 = given.uTexture;
let _e499 = (*d_2);
param_41 = ((_e499 * 3.1f) + vec3<f32>(9f, 9f, 9f));
let _e502 = noise_ff((&param_41));
let _e508 = given.uKind[4i];
let _e510 = given.uHits;
let _e513 = (*d_2);
let _e526 = given.uKind[3i];
let _e529 = given.uPhrase;
let _e544 = given.uLevel;
phi_4172_ = (_e448 - ((((mix(mix(((_e471 * _e471) * (0.7f + (0.6f * _e474))), ((_e480 * _e480) * (0.7f + (0.6f * _e483))), vec3(smoothstep(0.3f, 0.6f, _e468))), ((_e492 * _e492) * (0.8f + (0.8f * _e495))), vec3(smoothstep(0.45f, 0.7f, _e502))) + ((((_e508 * _e510) * 0.4f) * exp(-(pow((((length(_e513.xy) - 0.9f) + (0.9f * _e510)) * 4f), 2f)))) + ((((_e526 * _e526) * _e529) * 0.5f) * smoothstep(0.6f, 0.8f, _e460)))) * _e451) * smoothstep(0.28f, 0.72f, (0.5f * (_e460 + _e468)))) * (1.1f + _e544)));
}
let _e549 = phi_4172_;
phi_4173_ = _e549;
if (_e451 > 0f) {
let _e552 = (*d_2)[1u];
let _e555 = (*d_2);
param_42 = (_e555 * 2f);
let _e557 = noise_ff((&param_42));
phi_4173_ = mix(_e549, (vec3<f32>(2.5f, 2.3f, 2f) * ((0.72f + (0.5f * _e552)) + (0.1f * _e557))), vec3(_e451));
}
let _e564 = phi_4173_;
return _e564;
}
fn lnStone_f(h_1: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>, rin: ptr<function, f32>, rout: ptr<function, f32>) -> vec3<f32> {
var n_2: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var phi_1052_: bool;
var phi_4178_: vec3<f32>;
var phi_1196_: bool;
var phi_4175_: f32;
let _e295 = (*h_1);
let _e296 = normalize(_e295);
n_2 = _e296;
let _e299 = given.uOwn[7i];
if (_e299 < 0f) {
let _e301 = (*v);
let _e305 = (1f - clamp(-(dot(_e296, _e301)), 0f, 1f));
let _e306 = (*v);
let _e308 = lnSun;
let _e312 = (*v);
let _e313 = (_e296 * 1.3f);
let _e315 = (*v);
let _e319 = normalize(((_e312 - _e313) - (_e313 * dot(_e315, _e296))));
param_43 = _e319;
let _e320 = lnBehind_f((&param_43));
let _e322 = given.uVar;
let _e323 = (_e322 > 0.5f);
phi_1052_ = _e323;
if _e323 {
let _e326 = given.uOwn[0i];
phi_1052_ = (_e326 != 0f);
}
let _e329 = phi_1052_;
phi_4178_ = _e320;
if _e329 {
lnFine = 1f;
param_44 = _e319;
param_45 = vec3<f32>(0f, 0f, 0f);
let _e330 = lnFar_f((&param_44), (&param_45));
let _e331 = param_45;
let _e337 = given.uOwn[3i];
phi_4178_ = ((_e320 + _e330) * exp(((-(_e331) * 2f) * max(_e337, 0f))));
}
let _e343 = phi_4178_;
let _e349 = (*v);
param_46 = reflect(_e349, _e296);
let _e351 = lnBehind_f((&param_46));
let _e360 = given.uKind[1i];
let _e365 = given.uPad;
return ((((((_e343 * vec3<f32>(0.8f, 0.9f, 0.95f)) * (1f - (_e305 * _e305))) + (_e351 * (0.1f + (((0.9f * _e305) * _e305) * _e305)))) + ((((_e360 * _e305) * _e305) * _e305) * (0.25f + (1.2f * _e365)))) + ((vec3<f32>(1f, 0.96f, 0.9f) * pow(clamp(dot(reflect(_e306, _e296), _e308), 0f, 1f), 60f)) * 1.5f)) * -(_e299));
}
let _e375 = n_2[1u];
param_47 = (_e296 * 4f);
let _e377 = fbm_f((&param_47));
let _e380 = (_e375 + (0.06f * (_e377 - 0.5f)));
param_48 = vec2<f32>((_e380 * 9f), 2f);
let _e383 = noise_f((&param_48));
param_49 = vec2<f32>(((_e380 * 26f) + 5f), 7f);
let _e388 = noise_f((&param_49));
let _e393 = given.uKind[1i];
let _e396 = given.uKind[2i];
let _e402 = given.uKind[0i];
let _e403 = n_2[1u];
let _e408 = mix(mix(_e393, _e396, vec3(smoothstep(0.3f, 0.7f, ((_e383 * 0.65f) + (_e388 * 0.35f))))), _e402, vec3((0.5f * smoothstep(0.2f, 0.9f, abs(_e403)))));
let _e409 = lnSun;
let _e413 = clamp(((dot(_e296, _e409) * 1.05f) + 0.02f), 0f, 1f);
let _e414 = (*v);
let _e421 = given.uVar;
let _e422 = (_e421 < 0.5f);
phi_1196_ = _e422;
if _e422 {
let _e424 = lnSun[1u];
let _e426 = (*h_1)[1u];
phi_1196_ = ((_e424 * _e426) < 0f);
}
let _e430 = phi_1196_;
phi_4175_ = _e413;
if _e430 {
let _e431 = (*h_1);
let _e432 = lnSun;
let _e434 = (*h_1)[1u];
let _e437 = lnSun[1u];
let _e441 = length((_e431 - ((_e432 * _e434) / vec3(_e437))));
let _e442 = (*rin);
let _e443 = (*rin);
let _e447 = (*rout);
let _e448 = (*rout);
phi_4175_ = (_e413 * (1f - ((0.75f * smoothstep(_e442, (_e443 + 0.2f), _e441)) * smoothstep(_e447, (_e448 - 0.4f), _e441))));
}
let _e455 = phi_4175_;
let _e460 = given.uLevel;
let _e471 = given.uKind[4i];
let _e473 = given.uHits;
return (((((_e408 * _e408) * (((_e455 * 1.9f) + 0.012f) + ((0.1f * _e460) * _e455))) + (((_e393 * pow((1f - clamp(-(dot(_e296, _e414)), 0f, 1f)), 3f)) * _e455) * 0.5f)) + (((_e471 * _e473) * 0.4f) * _e455)) * _e299);
}
fn lnSecond_f(pos: ptr<function, vec3<f32>>, vel: ptr<function, vec3<f32>>, h_2: ptr<function, vec3<f32>>, weight: ptr<function, f32>, dt: ptr<function, f32>, caught: ptr<function, f32>) {
let _e289 = (*pos);
let _e290 = (*h_2);
let _e291 = (_e289 - _e290);
let _e292 = (*vel);
let _e293 = cross(_e291, _e292);
let _e294 = dot(_e291, _e291);
let _e295 = sqrt(_e294);
let _e296 = (*weight);
let _e297 = (0.6f * _e296);
if (_e295 < _e297) {
(*caught) = 1f;
return;
}
let _e299 = (*dt);
let _e304 = (*weight);
(*dt) = min(_e299, ((0.03f + (0.16f * max((_e295 - _e297), 0f))) + (2f * (1f - _e304))));
let _e317 = (*dt);
let _e319 = (*vel);
(*vel) = (_e319 + (((_e291 * ((-1.5f * dot(_e293, _e293)) * _e297)) / vec3(((_e294 * _e294) * _e295))) * _e317));
return;
}
fn lnBend_f(pos_1: ptr<function, vec3<f32>>, vel_1: ptr<function, vec3<f32>>, pull: ptr<function, f32>, hit: ptr<function, vec3<f32>>, way: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var phi_2618_: bool;
var phi_4308_: f32;
var phi_4303_: i32;
var phi_2704_: bool;
var phi_4305_: f32;
var phi_4304_: f32;
var phi_4316_: f32;
var phi_4311_: f32;
var local_3: f32;
let _e294 = (*pos_1);
let _e295 = (*vel_1);
let _e296 = cross(_e294, _e295);
let _e298 = (*pull);
let _e302 = given.uOwn[5i];
let _e303 = max(_e302, 0f);
let _e305 = given.uTime;
let _e306 = (_e305 * 0.05f);
(*hit) = vec3<f32>(0f, 0f, 0f);
let _e312 = (*vel_1);
(*way) = _e312;
let _e315 = given.uOwn[4i];
let _e316 = (_e315 == -1f);
phi_2618_ = _e316;
if _e316 {
phi_2618_ = (_e302 <= 0f);
}
let _e319 = phi_2618_;
if _e319 {
let _e320 = (*pos_1);
let _e321 = (*vel_1);
let _e322 = dot(_e320, _e321);
let _e323 = (*vel_1);
let _e324 = (*vel_1);
let _e325 = dot(_e323, _e324);
let _e327 = (*pos_1);
let _e328 = (*pos_1);
let _e330 = lnBall;
let _e331 = lnBall;
let _e335 = ((_e322 * _e322) - (_e325 * (dot(_e327, _e328) - (_e330 * _e331))));
if (_e335 <= 0f) {
let _e337 = (*vel_1);
return normalize(_e337);
}
let _e339 = (*pos_1);
let _e340 = (*vel_1);
(*hit) = (_e339 + (_e340 * (((-(_e322) - sqrt(_e335)) / _e325) + 0.004f)));
return vec3<f32>(0f, 0f, 0f);
}
phi_4308_ = 0f;
phi_4303_ = 0i;
loop {
let _e349 = phi_4308_;
let _e351 = phi_4303_;
if (_e351 < 70i) {
if ((_e351 >= 40i) && (_e303 <= 0f)) {
break;
}
let _e356 = (*pos_1);
let _e357 = (*pos_1);
let _e358 = dot(_e356, _e357);
let _e359 = sqrt(_e358);
let _e360 = lnBall;
if (_e359 < _e360) {
let _e362 = (*pos_1);
(*hit) = _e362;
let _e363 = (*vel_1);
(*way) = _e363;
return vec3<f32>(0f, 0f, 0f);
}
let _e364 = (_e359 > 15f);
phi_2704_ = _e364;
if _e364 {
let _e365 = (*pos_1);
let _e366 = (*vel_1);
phi_2704_ = (dot(_e365, _e366) > 0f);
}
let _e370 = phi_2704_;
if _e370 {
break;
}
let _e373 = (0.05f + (0.2f * (_e359 - 1f)));
let _e374 = lnBall;
phi_4304_ = _e373;
if (_e374 > 1f) {
let _e376 = (*pos_1);
let _e377 = (*vel_1);
let _e378 = dot(_e376, _e377);
let _e379 = (*vel_1);
let _e380 = (*vel_1);
let _e381 = dot(_e379, _e380);
let _e383 = lnBall;
let _e384 = lnBall;
let _e388 = ((_e378 * _e378) - (_e381 * (_e358 - (_e383 * _e384))));
phi_4305_ = _e373;
if ((_e388 > 0f) && (_e378 < 0f)) {
phi_4305_ = min(_e373, (max(((-(_e378) - sqrt(_e388)) / _e381), 0f) + 0.004f));
}
let _e400 = phi_4305_;
phi_4304_ = _e400;
}
let _e402 = phi_4304_;
let _e404 = (*pos_1);
let _e411 = (*vel_1);
(*vel_1) = (_e411 + (((_e404 * (-1.5f * (dot(_e296, _e296) * _e298))) / vec3(((_e358 * _e358) * _e359))) * _e402));
phi_4316_ = _e349;
phi_4311_ = _e402;
if (_e303 > 0f) {
let _e414 = (*pos_1);
param_50 = _e414;
let _e415 = (*vel_1);
param_51 = _e415;
param_52 = vec3<f32>((4.6f * cos(_e306)), (2.4f * sin(_e306)), 0f);
param_53 = _e303;
param_54 = _e402;
param_55 = _e349;
lnSecond_f((&param_50), (&param_51), (&param_52), (&param_53), (&param_54), (&param_55));
let _e416 = param_51;
(*vel_1) = _e416;
let _e417 = param_54;
let _e418 = param_55;
if (_e418 > 0.5f) {
return vec3<f32>(0f, 0f, 0f);
}
phi_4316_ = _e418;
phi_4311_ = _e417;
}
let _e421 = phi_4316_;
let _e423 = phi_4311_;
let _e424 = (*vel_1);
let _e426 = (*pos_1);
(*pos_1) = (_e426 + (_e424 * _e423));
local_3 = _e421;
continue;
} else {
break;
}
continuing {
let _e434 = local_3;
phi_4308_ = _e434;
phi_4303_ = (_e351 + 1i);
}
}
let _e429 = (*vel_1);
return normalize(_e429);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e284 = (*a);
let _e285 = cos(_e284);
let _e286 = (*a);
let _e287 = sin(_e286);
return mat2x2<f32>(vec2<f32>(_e285, -(_e287)), vec2<f32>(_e287, _e285));
}
fn lnRing_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_56: f32;
var lv: array<f32, 5>;
var col: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: f32;
var light_1: vec3<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var phi_4317_: i32;
var phi_4318_: f32;
var phi_3201_: bool;
var phi_3227_: bool;
var phi_4321_: vec3<f32>;
var phi_4320_: vec3<f32>;
var phi_4319_: i32;
var phi_4327_: vec3<f32>;
var phi_4328_: vec3<f32>;
var phi_4329_: f32;
var phi_4334_: f32;
var phi_4345_: vec3<f32>;
var phi_4339_: vec3<f32>;
var local_4: vec3<f32>;
var phi_3516_: bool;
var local_5: vec3<f32>;
let _e306 = (*p_7);
let _e308 = given.uTime;
param_56 = (0.05f * sin((_e308 * 0.03f)));
let _e312 = rot_f((&param_56));
let _e313 = (_e306 * _e312);
let _e317 = normalize(vec3<f32>(_e313.x, _e313.y, 1f));
let _e319 = given.uDrone;
let _e321 = given.uPad;
let _e323 = given.uTexture;
let _e325 = given.uPhrase;
let _e327 = given.uHits;
lv = array<f32, 5>(_e319, _e321, _e323, _e325, _e327);
col = vec3<f32>(0f, 0f, 0f);
lnSun = vec3<f32>(-0.7444375f, 0.49629167f, -0.4466625f);
let _e331 = given.uOwn[1i];
let _e336 = given.uOwn[2i];
let _e337 = max(_e336, 0f);
let _e339 = max(-(_e336), 0f);
let _e342 = given.uOwn[3i];
let _e343 = max(_e342, 0f);
let _e347 = given.uOwn[0i];
let _e351 = given.uOwn[4i];
let _e356 = given.uOwn[6i];
let _e359 = max(max(_e343, _e339), max(max(abs(_e347), -(_e351)), max(_e356, 0f)));
phi_4317_ = 0i;
loop {
let _e361 = phi_4317_;
if (_e361 < 3i) {
if ((_e351 != 0f) || (_e359 > 0f)) {
let _e366 = lnPull;
let _e370 = lnPull;
phi_4318_ = (_e366 + (((0.03f * (1f - (0.8f * _e359))) * min(_e370, 1f)) * f32((_e361 - 1i))));
} else {
phi_4318_ = (1f + (0.03f * f32((_e361 - 1i))));
}
let _e382 = phi_4318_;
param_57 = vec3<f32>(0f, 0f, -14f);
param_58 = _e317;
param_59 = _e382;
let _e383 = lnBend_f((&param_57), (&param_58), (&param_59), (&param_60), (&param_61));
let _e384 = param_60;
let _e385 = param_61;
if (dot(_e383, _e383) < 0.5f) {
let _e388 = (_e351 == -1f);
phi_3201_ = _e388;
if _e388 {
let _e391 = given.uOwn[5i];
phi_3201_ = (_e391 <= 0f);
}
let _e394 = phi_3201_;
if _e394 {
let _e397 = given.uOwn[7i];
if (_e397 != 0f) {
param_62 = _e384;
param_63 = normalize(_e385);
param_64 = 9f;
param_65 = 9f;
let _e400 = lnStone_f((&param_62), (&param_63), (&param_64), (&param_65));
col = _e400;
}
break;
}
let _e403 = given.uOwn[7i];
let _e404 = (_e403 != 0f);
phi_3227_ = _e404;
if _e404 {
phi_3227_ = (dot(_e384, _e384) > 0.1f);
}
let _e408 = phi_3227_;
if _e408 {
param_66 = _e384;
param_67 = normalize(_e385);
param_68 = 9f;
param_69 = 9f;
let _e410 = lnStone_f((&param_66), (&param_67), (&param_68), (&param_69));
col[_e361] = select(select(_e410[0i], _e410[1i], (1i == _e361)), _e410[2i], (2i == _e361));
}
continue;
}
lnFine = smoothstep(0.82f, 0.97f, (dot(_e383, _e317) * inverseSqrt(dot(_e317, _e317))));
param_70 = _e383;
let _e427 = lnBehind_f((&param_70));
light_1 = _e427;
phi_4321_ = vec3<f32>(0f, 0f, 0f);
if (_e347 != 0f) {
param_71 = _e383;
param_72 = vec3<f32>(0f, 0f, 0f);
let _e429 = lnFar_f((&param_71), (&param_72));
let _e430 = param_72;
let _e431 = light_1;
light_1 = (_e431 + _e429);
phi_4321_ = _e430;
}
let _e434 = phi_4321_;
phi_4320_ = _e434;
phi_4319_ = 0i;
loop {
let _e436 = phi_4320_;
let _e438 = phi_4319_;
local_4 = _e436;
if (_e438 < 5i) {
let _e440 = f32(_e438);
let _e442 = given.uTravel;
let _e452 = (((_e442 * (0.1f + (0.017f * _e440))) + (_e440 * 1.2566f)) + (0.6f * sin(((_e308 * 0.05f) + _e440))));
let _e460 = (0.2f * sin((((_e308 * 0.043f) * (1f + (0.3f * _e440))) + (_e440 * 2f))));
let _e461 = cos(_e452);
let _e463 = sin(_e452);
let _e466 = normalize(vec3<f32>((_e460 * _e461), (_e460 * _e463), 1f));
phi_4327_ = _e466;
if (_e337 > 0f) {
let _e471 = (_e452 + (1.3f * _e440));
phi_4327_ = normalize(mix(_e466, vec3<f32>(((0.24f + (0.1f * _e440)) * cos(_e471)), ((0.16f + (0.05f * _e440)) * sin(_e471)), 1f), vec3(_e337)));
}
let _e483 = phi_4327_;
let _e484 = (_e339 > 0f);
phi_4328_ = _e483;
if _e484 {
phi_4328_ = normalize(mix(_e483, vec3<f32>((0.03f * _e461), (0.03f * _e463), 1f), vec3(_e339)));
}
let _e492 = phi_4328_;
let _e494 = (1f - dot(_e383, _e492));
phi_4329_ = _e494;
if _e484 {
let _e501 = (sqrt(max((2f * _e494), 0f)) - ((_e339 * 0.1f) * (_e440 + 0.6f)));
phi_4329_ = mix(_e494, (((0.5f * _e501) * _e501) * 1.6f), _e339);
}
let _e507 = phi_4329_;
phi_4334_ = _e507;
if (_e331 != 0f) {
phi_4334_ = (_e507 * exp2((-2.2f * _e331)));
}
let _e511 = phi_4334_;
let _e514 = given.uKind[_e438];
let _e520 = lv[_e438];
let _e524 = given.uCue;
let _e528 = -(_e511);
let _e529 = lv[_e438];
let _e535 = exp((_e511 * -500f));
let _e538 = (((((_e514 * _e514) * 2.4f) + (_e514 * 0.1f)) * ((0.03f + (3f * _e520)) + (0.6f * _e524))) * (exp((_e528 * (5000f - (3000f * _e529)))) + (0.03f * _e535)));
phi_4345_ = _e436;
phi_4339_ = _e538;
if (_e343 > 0f) {
let _e541 = lv[_e438];
let _e547 = lv[_e438];
phi_4345_ = (_e436 + (((vec3<f32>(1f, 1f, 1f) - _e514) * ((0.25f + (1.5f * _e541)) + (0.5f * _e524))) * (exp((_e528 * (5000f - (3000f * _e547)))) + (0.12f * _e535))));
phi_4339_ = (_e538 * (1f - _e343));
}
let _e559 = phi_4345_;
let _e561 = phi_4339_;
let _e562 = light_1;
light_1 = (_e562 + _e561);
local_5 = _e559;
continue;
} else {
break;
}
continuing {
let _e602 = local_5;
phi_4320_ = _e602;
phi_4319_ = (_e438 + 1i);
}
}
if (_e343 > 0f) {
let _e567 = local_4;
let _e572 = light_1;
light_1 = (_e572 * exp(((-(_e567) * 2f) * _e343)));
}
let _e574 = (_e351 == -1f);
phi_3516_ = _e574;
if _e574 {
let _e577 = given.uOwn[5i];
phi_3516_ = (_e577 <= 0f);
}
let _e580 = phi_3516_;
if _e580 {
let _e581 = light_1;
col = _e581;
break;
}
let _e583 = light_1[_e361];
col[_e361] = _e583;
continue;
} else {
break;
}
continuing {
phi_4317_ = (_e361 + 1i);
}
}
let _e588 = given.uOwn[5i];
if (_e588 < 0f) {
let _e590 = (*p_7);
param_73 = _e590;
param_74 = 0.7f;
let _e591 = lnJet_f((&param_73), (&param_74));
let _e592 = col;
col = (_e592 + _e591);
}
let _e594 = col;
return _e594;
}
fn lnDisc_f(c_6: ptr<function, vec3<f32>>, v_1: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var q_2: vec2<f32>;
var pc_1: vec4<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var phi_4181_: f32;
var phi_4179_: f32;
var phi_4182_: f32;
var phi_4187_: f32;
var phi_4186_: f32;
var phi_4197_: f32;
var phi_4194_: f32;
var phi_4188_: f32;
var phi_4190_: f32;
var phi_4198_: f32;
var phi_4204_: f32;
var phi_4201_: vec3<f32>;
let _e299 = given.uOwn[1i];
let _e301 = max(-(_e299), 0f);
let _e303 = (2.6f + (3.6f * _e301));
let _e308 = ((9.5f + (3.5f * max(_e299, 0f))) - (2.3f * _e301));
let _e309 = (*c_6);
let _e311 = length(_e309.xz);
if ((_e311 < _e303) || (_e311 > _e308)) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e316 = (*c_6)[0u];
let _e318 = (*c_6)[2u];
let _e320 = atan2(_e316, -(_e318));
let _e321 = (_e311 - _e303);
let _e323 = (_e321 / (_e308 - _e303));
let _e325 = given.uTravel;
let _e328 = (_e320 + (_e325 * 0.242f));
let _e330 = (_e320 + (_e325 * 0.14299999f));
param_75 = vec3<f32>((cos(_e328) * 2.2f), (sin(_e328) * 2.2f), (_e311 * 3.4f));
let _e337 = noise_ff((&param_75));
param_76 = vec3<f32>((cos(_e330) * 4.5f), (sin(_e330) * 4.5f), ((_e311 * 8f) + 3f));
let _e346 = noise_ff((&param_76));
let _e348 = ((_e337 * 0.6f) + (0.4f * _e346));
let _e350 = ((1.5f * _e348) * _e348);
let _e351 = (0.25f + _e350);
let _e354 = given.uOwn[0i];
let _e356 = max(-(_e354), 0f);
let _e359 = given.uOwn[6i];
phi_4181_ = 1f;
phi_4179_ = _e351;
if (_e359 > 0f) {
let _e373 = (0.5f + (0.5f * cos((((2f * (_e320 + (_e325 * 0.077f))) + (7f * log((_e311 * 0.5f)))) + (0.8f * (_e350 + -0.35000002f))))));
phi_4181_ = mix(1f, (0.1f + (0.9f * smoothstep(0.05f, 0.6f, _e373))), _e359);
phi_4179_ = (_e351 * mix(1f, (0.12f + (((1.5f * _e373) * _e373) * _e373)), _e359));
}
let _e385 = phi_4181_;
let _e387 = phi_4179_;
phi_4182_ = _e387;
if (_e359 < 0f) {
phi_4182_ = mix(_e387, (0.78f + (0.3f * sin(((_e311 * 2.3f) - (_e325 * 0.11f))))), -(_e359));
}
let _e397 = phi_4182_;
phi_4187_ = _e397;
phi_4186_ = _e385;
if (_e354 > 0f) {
param_77 = vec2<f32>((_e311 * 4.2f), 3f);
let _e401 = noise_f((&param_77));
param_78 = vec2<f32>((_e311 * 13f), 8f);
let _e405 = noise_f((&param_78));
param_79 = vec2<f32>((_e311 * 9f), 1f);
let _e415 = noise_f((&param_79));
phi_4187_ = (_e397 * mix(1f, (0.55f + (0.9f * _e415)), _e354));
phi_4186_ = (_e385 * mix(1f, (0.03f + (0.97f * smoothstep(0.36f, 0.56f, ((0.6f * _e401) + (0.4f * _e405))))), _e354));
}
let _e421 = phi_4187_;
let _e423 = phi_4186_;
phi_4197_ = _e423;
phi_4194_ = _e421;
phi_4188_ = _e320;
if (_e356 > 0f) {
let _e425 = (_e311 * 1.3333334f);
let _e426 = floor(_e425);
let _e427 = (_e426 + 0.5f);
let _e431 = floor((_e427 * 5.8904862f));
let _e438 = ((((_e320 + ((_e325 * 0.99f) / (_e427 * 0.75f))) * 0.15915494f) * _e431) + (0.37f * _e426));
let _e439 = floor(_e438);
param_80 = vec2<f32>((_e439 - (floor((_e439 / _e431)) * _e431)), _e426);
let _e445 = hash21_f((&param_80));
let _e446 = fract(_e438);
let _e447 = (_e446 - 0.5f);
let _e462 = ((vec2<f32>((_e447 * 1.0666667f), ((_e425 - _e426) - 0.5f)) * 2f) + (vec2<f32>((fract((_e445 * 37f)) - 0.5f), (fract((_e445 * 91f)) - 0.5f)) * 0.8f));
q_2 = _e462;
let _e466 = (dot(_e462, _e462) / mix(0.05f, 0.42f, (_e445 * _e445)));
let _e467 = smoothstep(1f, 0.7f, _e466);
let _e476 = q_2[1u];
phi_4197_ = (_e423 * mix(1f, _e467, _e356));
phi_4194_ = mix(_e421, (((0.7f + (1.1f * _e445)) * (1.15f - (0.7f * _e466))) * (0.8f + (0.4f * _e476))), (_e356 * _e467));
phi_4188_ = mix(_e320, (_e320 + (((0.5f - _e446) / _e431) * 6.2831855f)), (_e356 * 0.999f));
}
let _e489 = phi_4197_;
let _e491 = phi_4194_;
let _e493 = phi_4188_;
let _e496 = (smoothstep(0f, 0.05f, _e323) * smoothstep(1f, 0.75f, _e323));
let _e498 = given.uLoop;
let _e501 = fract((_e498 + (_e493 * 0.15915494f)));
let _e503 = (0.04f + (0.94f * _e323));
param_81 = vec2<f32>(_e501, _e503);
let _e505 = piece_f((&param_81));
pc_1 = _e505;
let _e508 = max(smoothstep(0.035f, 0f, _e501), smoothstep(0.965f, 1f, _e501));
if (_e508 > 0f) {
let _e510 = pc_1;
param_82 = vec2<f32>(0.01f, _e503);
let _e512 = piece_f((&param_82));
param_83 = vec2<f32>(0.99f, _e503);
let _e514 = piece_f((&param_83));
pc_1 = mix(_e510, ((_e512 + _e514) * 0.5f), vec4(_e508));
}
let _e519 = pc_1;
let _e522 = pc_1[3u];
let _e525 = (_e519.xyz / vec3(max(_e522, 0.02f)));
let _e528 = pc_1[3u];
let _e530 = pc_1[3u];
let _e535 = pow((_e303 / _e311), 3.2f);
let _e541 = given.uLevel;
let _e545 = given.uHits;
let _e561 = given.uCue;
let _e565 = (_e493 - (2.4f - (4.2f * (1f - _e561))));
let _e568 = atan2(sin(_e565), cos(_e565));
if (_e568 > 0f) {
phi_4190_ = exp((_e568 * -1.3f));
} else {
phi_4190_ = exp((_e568 * 9f));
}
let _e576 = phi_4190_;
let _e585 = (((((((_e525 * _e525) * 2.6f) * _e528) * (0.25f + (1.6f * _e530))) + ((mix(vec3<f32>(1f, 0.42f, 0.12f), vec3<f32>(1f, 0.9f, 0.75f), vec3((_e535 * _e535))) * _e535) * ((0.05f + (1.3f * _e541)) + (1.5f * _e545)))) + ((vec3<f32>(1.6f, 1.28f, 0.96f) * _e545) * exp(-(pow(((_e321 - (5.5f * (1f - _e545))) * 1.6f), 2f))))) + (((vec3<f32>(5f, 4.25f, 3.5f) * _e561) * _e576) * exp(-(pow(((_e323 - 0.3f) * 4.5f), 2f)))));
let _e586 = (*c_6)[2u];
let _e588 = (*c_6)[0u];
let _e591 = (*v_1);
let _e600 = pow((1f + ((0.55f * dot(normalize(vec3<f32>(-(_e586), 0f, _e588)), -(normalize(_e591)))) * inverseSqrt((_e311 * 0.5f)))), 3f);
let _e602 = pc_1[3u];
let _e612 = given.uOwn[7i];
phi_4204_ = _e600;
phi_4201_ = _e585;
if (_e612 > 0f) {
let _e614 = (*c_6);
let _e615 = lnSun;
let _e616 = dot(_e614, _e615);
let _e617 = (*c_6);
let _e618 = lnSun;
if (_e616 < 0f) {
let _e623 = lnBall;
let _e625 = lnBall;
phi_4198_ = smoothstep((_e623 * 0.93f), (_e625 * 1.07f), length((_e617 - (_e618 * _e616))));
} else {
phi_4198_ = 1f;
}
let _e629 = phi_4198_;
let _e632 = given.uKind[0i];
let _e635 = given.uKind[2i];
param_84 = vec2<f32>((_e311 * 1.3f), 4f);
let _e638 = noise_f((&param_84));
let _e641 = pc_1[3u];
let _e645 = mix(mix(_e632, _e635, vec3(_e638)), _e525, vec3(clamp((_e641 * 1.5f), 0f, 1f)));
let _e647 = pc_1[3u];
phi_4204_ = mix(_e600, 1f, _e612);
phi_4201_ = mix(_e585, ((((_e645 * _e645) * ((0.5f + (1.5f * _e647)) + (0.5f * _e541))) * mix(0.05f, 1f, _e629)) + (_e585 * 0.25f)), vec3(_e612));
}
let _e661 = phi_4204_;
let _e663 = phi_4201_;
let _e666 = (((_e663 * (_e491 * _e489)) * _e661) * _e496);
return vec4<f32>(_e666.x, _e666.y, _e666.z, ((_e496 * clamp((0.86f + ((0.5f * _e491) * (0.4f + _e602))), 0f, 1f)) * _e489));
}
fn lnHole_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var param_85: f32;
var pos_2: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var next: vec3<f32>;
var cs: array<vec3<f32>, 3>;
var vs: array<vec3<f32>, 3>;
var param_92: f32;
var c_7: vec3<f32>;
var v_2: vec3<f32>;
var d_3: vec4<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: f32;
var phi_4209_: f32;
var phi_4205_: f32;
var phi_4206_: f32;
var phi_4225_: i32;
var phi_4217_: f32;
var phi_4211_: vec3<f32>;
var phi_4210_: i32;
var phi_2276_: bool;
var phi_4213_: vec3<f32>;
var phi_4220_: f32;
var phi_4219_: vec3<f32>;
var phi_4218_: f32;
var phi_4302_: i32;
var phi_4301_: i32;
var phi_4285_: vec3<f32>;
var phi_4270_: vec3<f32>;
var phi_4267_: f32;
var phi_4254_: vec3<f32>;
var phi_4253_: f32;
var phi_4242_: f32;
var phi_4239_: i32;
var local_6: i32;
var local_7: f32;
var local_8: vec3<f32>;
var phi_2549_: bool;
var local_9: f32;
var local_10: vec3<f32>;
var phi_4292_: vec3<f32>;
var phi_4291_: vec3<f32>;
var local_11: f32;
var phi_4293_: vec3<f32>;
var local_12: i32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
let _e310 = given.uTime;
let _e312 = ((_e310 * 0.035f) + 1f);
let _e314 = sin((_e310 * 0.05f));
let _e316 = (0.13f + (0.05f * _e314));
let _e319 = given.uOwn[2i];
phi_4209_ = _e316;
if (_e319 != 0f) {
phi_4209_ = mix(_e316, select(0.012f, 1.3f, (_e319 > 0f)), abs(_e319));
}
let _e326 = phi_4209_;
let _e329 = given.uOwn[1i];
let _e331 = max(-(_e329), 0f);
let _e333 = (2.6f + (3.6f * _e331));
let _e338 = ((9.5f + (3.5f * max(_e329, 0f))) - (2.3f * _e331));
if (_e329 < 0f) {
phi_4205_ = (_e333 * _e333);
} else {
phi_4205_ = 6.76f;
}
let _e342 = phi_4205_;
if (_e329 != 0f) {
phi_4206_ = (_e338 * _e338);
} else {
phi_4206_ = 90.25f;
}
let _e346 = phi_4206_;
let _e348 = cos(_e326);
let _e355 = (vec3<f32>((sin(_e312) * _e348), sin(_e326), (-(cos(_e312)) * _e348)) * 15f);
ro = _e355;
let _e357 = normalize(-(_e355));
let _e359 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e357));
let _e360 = cross(_e357, _e359);
param_85 = 0.3f;
let _e361 = rot_f((&param_85));
let _e362 = (*p_8);
(*p_8) = (_e361 * (_e362 - vec2<f32>(0f, 0.02f)));
lnSun = normalize((((_e359 * -0.8f) + (_e360 * 0.42f)) - (_e357 * 0.42f)));
let _e371 = (_e310 * 0.06f);
let _e379 = given.uOwn[5i];
let _e380 = max(_e379, 0f);
let _e383 = (*p_8)[0u];
let _e387 = (*p_8)[1u];
let _e390 = normalize((((_e357 * 1.25f) + (_e359 * _e383)) + (_e360 * _e387)));
pos_2 = _e355;
let _e391 = cross(_e355, _e390);
let _e392 = dot(_e391, _e391);
let _e394 = ro[0u];
let _e396 = ro[2u];
phi_4225_ = 0i;
phi_4217_ = 0f;
phi_4211_ = _e390;
phi_4210_ = 0i;
loop {
let _e400 = phi_4225_;
let _e402 = phi_4217_;
let _e404 = phi_4211_;
let _e406 = phi_4210_;
local_6 = _e400;
phi_4285_ = _e404;
phi_4270_ = vec3<f32>(0f, 0f, 0f);
phi_4267_ = _e402;
if (_e406 < 100i) {
if ((_e406 >= 60i) && (_e380 <= 0f)) {
phi_4285_ = _e404;
phi_4270_ = vec3<f32>(0f, 0f, 0f);
phi_4267_ = _e402;
break;
}
let _e411 = pos_2;
let _e412 = dot(_e411, _e411);
let _e413 = sqrt(_e412);
let _e414 = lnBall;
if (_e413 < _e414) {
let _e416 = pos_2;
phi_4285_ = _e404;
phi_4270_ = _e416;
phi_4267_ = 1f;
break;
}
let _e417 = (_e413 > 16f);
phi_2276_ = _e417;
if _e417 {
let _e418 = pos_2;
phi_2276_ = (dot(_e418, _e404) > 0f);
}
let _e422 = phi_2276_;
if _e422 {
phi_4285_ = _e404;
phi_4270_ = vec3<f32>(0f, 0f, 0f);
phi_4267_ = _e402;
break;
}
let _e425 = (0.03f + (0.13f * (_e413 - 1f)));
let _e426 = lnPull;
if (_e426 != 1f) {
let _e429 = pos_2;
let _e436 = lnPull;
phi_4213_ = (_e404 + ((((_e429 * (-1.5f * _e392)) / vec3(((_e412 * _e412) * _e413))) * _e425) * _e436));
} else {
let _e440 = pos_2;
phi_4213_ = (_e404 + (((_e440 * (-1.5f * _e392)) / vec3(((_e412 * _e412) * _e413))) * _e425));
}
let _e449 = phi_4213_;
phi_4220_ = _e425;
phi_4219_ = _e449;
phi_4218_ = _e402;
if (_e380 > 0f) {
let _e451 = pos_2;
param_86 = _e451;
param_87 = _e449;
param_88 = (vec3<f32>(cos(_e371), (0.14f * _e314), sin(_e371)) * 5.4f);
param_89 = _e380;
param_90 = _e425;
param_91 = _e402;
lnSecond_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
let _e452 = param_87;
let _e453 = param_90;
let _e454 = param_91;
phi_4220_ = _e453;
phi_4219_ = _e452;
phi_4218_ = _e454;
}
let _e456 = phi_4220_;
let _e458 = phi_4219_;
let _e460 = phi_4218_;
local_13 = _e460;
local_14 = _e458;
if (_e460 > 0.5f) {
phi_4285_ = _e458;
phi_4270_ = vec3<f32>(0f, 0f, 0f);
phi_4267_ = _e460;
break;
}
let _e462 = pos_2;
next = (_e462 + (_e458 * _e456));
let _e465 = lnBall;
if (_e465 > 1f) {
let _e467 = pos_2;
let _e468 = dot(_e467, _e458);
let _e469 = dot(_e458, _e458);
let _e471 = lnBall;
let _e472 = lnBall;
let _e476 = ((_e468 * _e468) - (_e469 * (_e412 - (_e471 * _e472))));
if ((_e476 > 0f) && (_e468 < 0f)) {
let _e483 = ((-(_e468) - sqrt(_e476)) / _e469);
if (_e483 < _e456) {
let _e485 = pos_2;
next = (_e485 + (_e458 * (max(_e483, 0f) + 0.004f)));
}
}
}
let _e491 = pos_2[1u];
let _e493 = next[1u];
phi_4301_ = _e400;
if (((_e491 * _e493) < 0f) && (_e400 < 3i)) {
let _e498 = pos_2;
let _e499 = next;
let _e500 = pos_2[1u];
let _e501 = pos_2[1u];
let _e502 = next[1u];
let _e506 = mix(_e498, _e499, vec3((_e500 / (_e501 - _e502))));
let _e507 = _e506.xz;
let _e508 = dot(_e507, _e507);
phi_4302_ = _e400;
if ((_e508 > _e342) && (_e508 < _e346)) {
cs[_e400] = _e506;
vs[_e400] = _e458;
phi_4302_ = (_e400 + 1i);
}
let _e516 = phi_4302_;
phi_4301_ = _e516;
}
let _e518 = phi_4301_;
let _e519 = next;
pos_2 = _e519;
local_12 = _e518;
continue;
} else {
break;
}
continuing {
let _e612 = local_12;
phi_4225_ = _e612;
let _e615 = local_13;
phi_4217_ = _e615;
let _e618 = local_14;
phi_4211_ = _e618;
phi_4210_ = (_e406 + 1i);
}
}
let _e522 = phi_4285_;
let _e524 = phi_4270_;
let _e526 = phi_4267_;
param_92 = -(atan2(_e394, -(_e396)));
let _e528 = rot_f((&param_92));
phi_4254_ = vec3<f32>(0f, 0f, 0f);
phi_4253_ = 1f;
phi_4242_ = 1f;
phi_4239_ = 0i;
loop {
let _e530 = phi_4254_;
let _e532 = phi_4253_;
let _e534 = phi_4242_;
let _e536 = phi_4239_;
local_7 = _e534;
local_8 = _e530;
local_9 = _e534;
local_10 = _e530;
local_18 = _e530;
local_11 = _e534;
if (_e536 < 3i) {
let _e539 = local_6;
if (_e536 >= _e539) {
break;
}
let _e542 = cs[_e536];
c_7 = _e542;
let _e544 = vs[_e536];
v_2 = _e544;
let _e546 = (_e528 * _e542.xz);
c_7[0u] = _e546.x;
c_7[2u] = _e546.y;
let _e552 = (_e528 * _e544.xz);
v_2[0u] = _e552.x;
v_2[2u] = _e552.y;
let _e557 = c_7;
param_93 = _e557;
let _e558 = v_2;
param_94 = _e558;
let _e559 = lnDisc_f((&param_93), (&param_94));
d_3 = _e559;
let _e565 = d_3[3u];
local_15 = (_e530 + ((_e559.xyz * _e534) * _e532));
local_16 = (_e532 * 0.75f);
local_17 = (_e534 * (1f - _e565));
continue;
} else {
break;
}
continuing {
let _e632 = local_15;
phi_4254_ = _e632;
let _e635 = local_16;
phi_4253_ = _e635;
let _e638 = local_17;
phi_4242_ = _e638;
phi_4239_ = (_e536 + 1i);
}
}
if (_e526 < 0.5f) {
param_95 = normalize(_e522);
let _e572 = lnBehind_f((&param_95));
let _e574 = local_7;
let _e577 = local_8;
phi_4291_ = (_e577 + (_e572 * _e574));
} else {
let _e581 = given.uOwn[7i];
let _e582 = (_e581 != 0f);
phi_2549_ = _e582;
if _e582 {
phi_2549_ = (dot(_e524, _e524) > 0.1f);
}
let _e586 = phi_2549_;
let _e648 = local_18;
phi_4292_ = _e648;
if _e586 {
param_96 = _e524;
param_97 = normalize(_e522);
param_98 = _e333;
param_99 = _e338;
let _e588 = lnStone_f((&param_96), (&param_97), (&param_98), (&param_99));
let _e590 = local_9;
let _e593 = local_10;
phi_4292_ = (_e593 + (_e588 * _e590));
}
let _e596 = phi_4292_;
phi_4291_ = _e596;
}
let _e598 = phi_4291_;
phi_4293_ = _e598;
if (_e379 < 0f) {
let _e600 = (*p_8);
param_100 = _e600;
let _e602 = local_11;
param_101 = _e602;
let _e603 = lnJet_f((&param_100), (&param_101));
phi_4293_ = (_e598 + _e603);
}
let _e606 = phi_4293_;
return _e606;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var phi_4351_: vec3<f32>;
let _e289 = given.uOwn[4i];
lnPull = (1f + (select(1f, 1.6f, (_e289 > 0f)) * _e289));
lnBall = (1f + max(-(_e289), 0f));
let _e298 = given.uVar;
if (_e298 < 0.5f) {
let _e300 = (*p_9);
param_102 = _e300;
let _e301 = lnHole_f((&param_102));
phi_4351_ = _e301;
} else {
let _e302 = (*p_9);
param_103 = _e302;
let _e303 = lnRing_f((&param_103));
phi_4351_ = _e303;
}
let _e305 = phi_4351_;
param_104 = _e305;
let _e306 = screenOf_f((&param_104));
return _e306;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_105: f32;
var phi_4352_: f32;
let _e287 = given.uStand[0u];
param_105 = _e287;
let _e288 = rot_f((&param_105));
let _e289 = (*p_10);
(*p_10) = (_e288 * _e289);
let _e293 = given.uBend[0u];
if (_e293 > 1.5f) {
let _e295 = (6.2831855f / _e293);
let _e296 = (*p_10);
let _e297 = length(_e296);
if (_e297 > 0.00001f) {
let _e300 = (*p_10)[1u];
let _e302 = (*p_10)[0u];
phi_4352_ = atan2(_e300, _e302);
} else {
phi_4352_ = 0f;
}
let _e305 = phi_4352_;
let _e312 = abs(((_e305 - (floor((_e305 / _e295)) * _e295)) - (3.1415927f / _e293)));
(*p_10) = (vec2<f32>(cos(_e312), sin(_e312)) * _e297);
}
let _e319 = given.uBend[1u];
let _e321 = (*p_10);
let _e322 = (*p_10);
let _e327 = (*p_10);
(*p_10) = (_e327 * max(0.2f, (1f + ((0.55f * _e319) * dot(_e321, _e322)))));
let _e331 = given.uBend[2u];
let _e334 = (*p_10)[1u];
let _e337 = given.uTime;
let _e341 = (*p_10)[1u];
let _e349 = (*p_10)[0u];
let _e354 = (*p_10)[0u];
let _e363 = (*p_10);
(*p_10) = (_e363 + (vec2<f32>((sin(((_e334 * 9f) + (_e337 * 0.53f))) + (0.6f * sin(((_e341 * 21f) - (_e337 * 0.71f))))), (sin(((_e349 * 8f) - (_e337 * 0.47f))) + (0.6f * sin(((_e354 * 19f) + (_e337 * 0.67f)))))) * (0.02f * _e331)));
let _e365 = (*p_10);
let _e368 = given.uStand[3u];
let _e372 = given.uStand;
return ((_e365 / vec2(_e368)) + _e372.yz);
}
fn main_1() {
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec3<f32>;
var param_109: vec2<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var phi_4163_: vec2<f32>;
var phi_4164_: vec3<f32>;
let _e292 = gl_FragCoord_1[0u];
let _e295 = given.uRes[1u];
let _e297 = gl_FragCoord_1[1u];
let _e299 = gl_FragCoord_1;
let _e304 = vec4<f32>(_e292, (_e295 - _e297), _e299.z, _e299.w).xy;
let _e306 = given.uRes;
let _e310 = ((_e304 - (_e306 * 0.5f)) / vec2(_e295));
let _e312 = given.uSize;
let _e315 = (_e310 / vec2((0.5f + _e312)));
let _e317 = given.uWorld;
let _e318 = (_e317 > 0.5f);
phi_4163_ = _e315;
if _e318 {
param_106 = _e315;
let _e319 = worldStand_f((&param_106));
phi_4163_ = _e319;
}
let _e321 = phi_4163_;
param_107 = _e321;
let _e322 = render_f((&param_107));
let _e323 = max(_e322, vec3<f32>(0f, 0f, 0f));
phi_4164_ = _e323;
if _e318 {
param_108 = _e323;
param_109 = _e310;
let _e324 = worldColour_f((&param_108), (&param_109));
phi_4164_ = _e324;
}
let _e326 = phi_4164_;
param_110 = _e326;
let _e328 = given.uHue;
param_111 = _e328;
let _e329 = hueShift_f((&param_110), (&param_111));
param_112 = _e329;
let _e330 = grade_f((&param_112));
let _e332 = given.uTime;
param_113 = (_e304 + vec2((fract(_e332) * 91.7f)));
let _e337 = hash21_f((&param_113));
let _e342 = clamp((_e330 + vec3(((_e337 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e342.x, _e342.y, _e342.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
