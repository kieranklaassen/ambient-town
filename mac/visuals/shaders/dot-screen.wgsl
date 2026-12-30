struct Spot {
d: f32,
s: f32,
r: f32,
a: f32,
loud: f32,
h: f32,
v: vec2<f32>,
n: vec2<f32>,
hue: vec3<f32>,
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
@group(0) @binding(0)
var<storage> given: U;
var<private> dsDisc: f32;
var<private> dsLine: f32;
var<private> dsUp: f32;
var<private> dsAsp: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e256 = (*p);
(*p) = fract((_e256 * vec2<f32>(105.354f, 406.228f)));
let _e259 = (*p);
let _e260 = (*p);
let _e263 = (*p);
(*p) = (_e263 + vec2(dot(_e259, (_e260 + vec2<f32>(47.04f, 47.04f)))));
let _e267 = (*p)[0u];
let _e269 = (*p)[1u];
return fract((_e267 * _e269));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e256 = (*c);
let _e264 = (*c)[2u];
let _e268 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e256.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e268)) * _e264);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e258 = (*c_1);
let _e263 = (*c_1);
let _e269 = (*c_1)[2u];
let _e271 = (*c_1)[1u];
let _e274 = mix(vec4<f32>(_e258.z, _e258.y, -1f, 0.6666667f), vec4<f32>(_e263.y, _e263.z, 0f, -0.33333334f), vec4(step(_e269, _e271)));
q = _e274;
let _e277 = (*c_1)[0u];
let _e282 = (*c_1)[0u];
let _e287 = q[0u];
let _e288 = (*c_1)[0u];
r = mix(vec4<f32>(_e274.x, _e274.y, _e274.w, _e277), vec4<f32>(_e282, _e274.y, _e274.z, _e274.x), vec4(step(_e287, _e288)));
let _e293 = r[0u];
let _e295 = r[3u];
let _e297 = r[1u];
let _e299 = (_e293 - min(_e295, _e297));
let _e301 = r[2u];
let _e302 = r[3u];
let _e303 = r[1u];
let _e310 = r[0u];
let _e313 = r[0u];
return vec3<f32>(abs((_e301 + ((_e302 - _e303) / ((6f * _e299) + 0.000001f)))), (_e299 / (_e310 + 0.000001f)), _e313);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3107_: bool;
let _e260 = given.uCalm;
let _e261 = (_e260 <= 0f);
phi_3107_ = _e261;
if _e261 {
let _e263 = given.uPull;
phi_3107_ = (_e263 <= 0f);
}
let _e266 = phi_3107_;
if _e266 {
let _e267 = (*c_2);
return _e267;
}
let _e268 = (*c_2);
param = _e268;
let _e269 = gradeToHsv_f((&param));
h = _e269;
let _e271 = given.uArcMid;
let _e273 = given.uArcWide;
let _e275 = h[0u];
let _e283 = h[1u];
let _e286 = h[2u];
param_1 = vec3<f32>(fract((_e271 + (_e273 * sin((6.2831855f * (_e275 - 0.32f)))))), (_e283 * 0.9f), _e286);
let _e288 = gradeToRgb_f((&param_1));
let _e289 = (*c_2);
let _e291 = given.uPull;
(*c_2) = mix(_e289, _e288, vec3(_e291));
let _e294 = (*c_2);
let _e296 = (*c_2);
(*c_2) = mix(_e296, vec3(dot(_e294, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e260));
let _e300 = min(_e260, 0.5f);
let _e301 = (*c_2);
return ((_e301 * (1f - (0.2f * _e300))) + vec3((0.024f * _e300)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e257 = (*turn);
let _e258 = (_e257 * 6.2831855f);
let _e259 = cos(_e258);
let _e260 = (*c_3);
let _e262 = (*c_3);
let _e267 = (*c_3);
return (((_e260 * _e259) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e262) * sin(_e258))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e267)) * (1f - _e259)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e256 = (*c_4);
return dot(_e256, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_3458_: f32;
var phi_3459_: vec3<f32>;
var phi_3460_: f32;
let _e260 = (*c_5);
let _e264 = given.uTouch[0u];
(*c_5) = (min(_e260, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e264)));
let _e268 = (*c_5);
let _e271 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e268, vec3((1f + (select(1.1f, 0.7f, (_e271 < 0f)) * _e271)))), vec3<f32>(0f, 0f, 0f));
let _e279 = (*c_5);
param_2 = _e279;
let _e280 = worldLight_f((&param_2));
let _e283 = given.uTouch[3u];
phi_3458_ = _e280;
if (_e283 > 0f) {
let _e285 = (*c_5);
(*c_5) = max((_e285 + vec3((_e283 * (1f - (2f * min(_e280, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e293 = (*c_5);
param_3 = _e293;
let _e294 = worldLight_f((&param_3));
phi_3458_ = _e294;
}
let _e296 = phi_3458_;
let _e298 = given.uToned;
if (_e298 > 0f) {
let _e300 = clamp(_e296, 0f, 1f);
if (_e300 < 0.5f) {
let _e304 = given.uTones[0i];
let _e307 = given.uTones[1i];
phi_3459_ = mix(_e304, _e307, vec3(smoothstep(0f, 0.5f, _e300)));
} else {
let _e313 = given.uTones[1i];
let _e316 = given.uTones[2i];
phi_3459_ = mix(_e313, _e316, vec3(smoothstep(0.5f, 1f, _e300)));
}
let _e321 = phi_3459_;
let _e322 = (*c_5);
(*c_5) = mix(_e322, _e321, vec3(_e298));
}
let _e325 = (*c_5);
param_4 = _e325;
let _e326 = worldLight_f((&param_4));
let _e328 = (*c_5);
let _e331 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e326), _e328, vec3((1f + (select(1.2f, 1f, (_e331 < 0f)) * _e331)))), vec3<f32>(0f, 0f, 0f));
let _e341 = given.uMist[3u];
if (_e341 > 0f) {
let _e344 = (*p_1)[1u];
let _e346 = clamp((0.5f + _e344), 0f, 1f);
let _e348 = given.uMistFrom;
if (_e348 < 0f) {
phi_3460_ = mix(1f, (1f - _e346), -(_e348));
} else {
phi_3460_ = mix(1f, _e346, _e348);
}
let _e355 = phi_3460_;
let _e356 = (*c_5);
let _e358 = given.uMist;
(*c_5) = mix(_e356, _e358.xyz, vec3(clamp((_e341 * mix(1f, (1.4f * _e355), abs(_e348))), 0f, 1f)));
}
let _e367 = (*c_5);
let _e369 = given.uEdge;
let _e370 = (*p_1);
return (_e367 * (1f - (_e369 * smoothstep(0.3f, 1.05f, length((_e370 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_251_: bool;
var phi_258_: bool;
var phi_265_: bool;
let _e257 = (*uv)[0u];
let _e258 = (_e257 < 0f);
phi_251_ = _e258;
if !(_e258) {
let _e260 = (*uv)[0u];
phi_251_ = (_e260 > 1f);
}
let _e263 = phi_251_;
phi_258_ = _e263;
if !(_e263) {
let _e266 = (*uv)[1u];
phi_258_ = (_e266 < 0f);
}
let _e269 = phi_258_;
phi_265_ = _e269;
if !(_e269) {
let _e272 = (*uv)[1u];
phi_265_ = (_e272 > 1f);
}
let _e275 = phi_265_;
if _e275 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e276 = (*uv);
let _e277 = textureSample(uMapT, uMapS, _e276);
return _e277;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e256 = (*k);
(*k) = clamp(_e256, 0f, 4f);
let _e258 = (*k);
let _e260 = i32(floor(_e258));
let _e263 = given.uKind[_e260];
let _e268 = given.uKind[min((_e260 + 1i), 4i)];
let _e269 = (*k);
return mix(_e263, _e268, vec3(fract(_e269)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e256 = (*a);
let _e257 = cos(_e256);
let _e258 = (*a);
let _e259 = sin(_e258);
return mat2x2<f32>(vec2<f32>(_e257, -(_e259)), vec2<f32>(_e259, _e257));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e261 = (*p_2);
let _e262 = floor(_e261);
let _e263 = (*p_2);
let _e264 = fract(_e263);
f = ((_e264 * _e264) * (vec2<f32>(3f, 3f) - (_e264 * 2f)));
param_5 = _e262;
let _e269 = hash21_f((&param_5));
param_6 = (_e262 + vec2<f32>(1f, 0f));
let _e271 = hash21_f((&param_6));
let _e273 = f[0u];
param_7 = (_e262 + vec2<f32>(0f, 1f));
let _e276 = hash21_f((&param_7));
param_8 = (_e262 + vec2<f32>(1f, 1f));
let _e278 = hash21_f((&param_8));
let _e279 = f[0u];
let _e282 = f[1u];
return mix(mix(_e269, _e271, _e273), mix(_e276, _e278, _e279), _e282);
}
fn dsFar_f(w: ptr<function, vec2<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: f32;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var phi_3390_: vec3<f32>;
var phi_3389_: i32;
var phi_3391_: i32;
var phi_3396_: vec3<f32>;
var phi_3395_: vec3<f32>;
var phi_3393_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e263 = (*p_3)[1u];
let _e268 = given.uKind[0i];
let _e271 = given.uKind[1i];
let _e275 = given.uOwn[6i];
let _e280 = (*p_3);
let _e282 = (*p_3);
let _e284 = dot((_e280 - vec2<f32>(0.25f, -0.05f)), (_e282 - vec2<f32>(0.25f, -0.05f)));
let _e291 = (*w);
let _e294 = given.uTime;
param_9 = ((_e291 * 2.7f) + vec2<f32>((_e294 * 0.02f), 0f));
let _e298 = noise_f((&param_9));
phi_3390_ = ((mix(_e268, _e271, vec3(mix(smoothstep(0.1f, 0.9f, clamp((0.5f + _e263), 0f, 1f)), 1f, max(_e275, 0f)))) * (0.17f + (0.3f * exp((_e284 * -2.5f))))) * (0.75f + (0.5f * _e298)));
phi_3389_ = 0i;
loop {
let _e303 = phi_3390_;
let _e305 = phi_3389_;
local = _e303;
if (_e305 < 2i) {
let _e307 = f32(_e305);
param_10 = (0.4f + _e307);
let _e311 = rot_f((&param_10));
let _e312 = (*w);
let _e320 = ((_e311 * (_e312 + vec2<f32>(((_e294 * 0.006f) * (_e307 + 1f)), (0.004f * _e294)))) * (4.2f + (2.6f * _e307)));
phi_3391_ = 0i;
phi_3396_ = _e303;
loop {
let _e324 = phi_3391_;
let _e326 = phi_3396_;
local_1 = _e326;
if (_e324 <= 1i) {
phi_3395_ = _e326;
phi_3393_ = 0i;
loop {
let _e329 = phi_3395_;
let _e331 = phi_3393_;
local_2 = _e329;
if (_e331 <= 1i) {
let _e336 = (floor((_e320 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32(_e331), f32(_e324)));
param_11 = (_e336 + vec2((11f * _e307)));
let _e340 = hash21_f((&param_11));
param_12 = (_e336 + vec2<f32>(71f, 71f));
let _e342 = hash21_f((&param_12));
let _e352 = length((_e320 - ((_e336 + vec2<f32>(0.5f, 0.5f)) + (vec2<f32>((fract((_e340 * 31.3f)) - 0.5f), (_e342 - 0.5f)) * 0.5f))));
let _e353 = (0.45f * _e342);
let _e354 = (0.3f + _e353);
param_13 = (4f * fract(((_e340 * 7.7f) + _e342)));
let _e367 = kindColour_f((&param_13));
let _e372 = given.uOwn[5i];
let _e387 = given.uLevel;
local_3 = (_e329 + ((((((_e367 * (smoothstep(0.4f, 0.9f, _e340) * (0.65f + (0.35f * sin(((_e294 * 0.2f) + (_e340 * 50f))))))) * 0.24f) * (1f - (0.9f * max(_e372, 0f)))) * smoothstep(_e354, (_e353 + 0.21000001f), _e352)) * (0.65f + (((0.5f * _e352) * _e352) / (_e354 * _e354)))) * (0.7f + (0.7f * _e387))));
continue;
} else {
break;
}
continuing {
let _e407 = local_3;
phi_3395_ = _e407;
phi_3393_ = (_e331 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_3391_ = (_e324 + 1i);
let _e404 = local_2;
phi_3396_ = _e404;
}
}
continue;
} else {
break;
}
continuing {
let _e399 = local_1;
phi_3390_ = _e399;
phi_3389_ = (_e305 + 1i);
}
}
let _e396 = local;
return _e396;
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_14: vec2<f32>;
var param_15: f32;
var phi_3282_: f32;
var phi_3281_: f32;
var phi_3280_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_3282_ = 0.5f;
phi_3281_ = 0f;
phi_3280_ = 0i;
loop {
let _e259 = phi_3282_;
let _e261 = phi_3281_;
let _e263 = phi_3280_;
local_4 = _e261;
if (_e263 < 5i) {
let _e265 = (*p_4);
param_14 = _e265;
let _e266 = noise_f((&param_14));
param_15 = 0.5f;
let _e269 = rot_f((&param_15));
let _e270 = (*p_4);
(*p_4) = (((_e269 * _e270) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e259 * 0.5f);
local_6 = (_e261 + (_e259 * _e266));
continue;
} else {
break;
}
continuing {
let _e280 = local_5;
phi_3282_ = _e280;
let _e283 = local_6;
phi_3281_ = _e283;
phi_3280_ = (_e263 + 1i);
}
}
let _e277 = local_4;
return _e277;
}
fn dsPicture_f(w_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var at: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var phi_3287_: vec4<f32>;
var phi_3285_: f32;
var phi_3284_: vec3<f32>;
var phi_3283_: i32;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var phi_3286_: vec4<f32>;
var local_11: f32;
var local_12: vec3<f32>;
dsDisc = 0f;
let _e267 = given.uOwn[7i];
phi_3287_ = vec4<f32>(0f, 0f, 0f, 0f);
if (_e267 > 0f) {
at = vec2<f32>(0.24f, 0.1f);
let _e269 = (*w_1);
let _e271 = length((_e269 - vec2<f32>(0.24f, 0.1f)));
let _e272 = smoothstep(0.247f, 0.223f, _e271);
let _e274 = (*w_1)[1u];
let _e275 = smoothstep(-0.2f, -0.215f, _e274);
let _e277 = max((_e271 - 0.235f), 0f);
let _e283 = (*w_1);
let _e286 = given.uTime;
let _e288 = vec2<f32>((_e286 * 0.03f), 0f);
param_16 = ((_e283 * vec2<f32>(2.2f, 6f)) + _e288);
let _e290 = noise_f((&param_16));
let _e293 = (*w_1)[1u];
let _e298 = (*w_1)[0u];
let _e300 = at[0u];
let _e304 = (0.3f * clamp(((-0.2f - _e293) * 3.3333333f), 0f, 1f));
let _e307 = exp((-(abs((_e298 - _e300))) / (0.07f + _e304)));
let _e308 = (*w_1)[0u];
let _e310 = (*w_1)[1u];
param_17 = vec2<f32>((_e308 * 7f), ((_e310 * 34f) + (_e286 * 0.35f)));
let _e315 = noise_f((&param_17));
let _e319 = smoothstep(0.35f, 0.75f, ((_e315 * 0.7f) + (0.3f * _e307)));
let _e320 = (*w_1)[0u];
let _e322 = (*w_1)[1u];
let _e324 = (_e286 * 0.12f);
param_18 = vec2<f32>((_e320 * 3f), ((_e322 * 19f) - _e324));
let _e327 = noise_f((&param_18));
let _e335 = given.uKind[1i];
let _e338 = given.uKind[3i];
let _e345 = given.uLevel;
let _e350 = (*w_1)[1u];
let _e353 = (*w_1);
param_19 = ((_e353 * vec2<f32>(2.2f, 6f)) + _e288);
let _e356 = noise_f((&param_19));
let _e364 = (*w_1)[0u];
let _e366 = (*w_1)[1u];
param_20 = vec2<f32>((_e364 * 3f), ((_e366 * 19f) - _e324));
let _e370 = noise_f((&param_20));
let _e376 = given.uKind[4i];
dsDisc = (_e272 * _e267);
let _e382 = given.uKind[0i];
let _e388 = mix(mix(mix(_e335, _e338, vec3((exp((_e277 * -5f)) * 0.6f))), _e376, vec3(_e272)), mix(_e382, _e376, vec3(((_e307 * _e319) * 0.9f))), vec3(_e275));
let _e392 = given.uOwn[3i];
phi_3287_ = vec4<f32>(_e388.x, _e388.y, _e388.z, (mix(mix(mix(((0.1f + (0.34f * exp((_e277 * -4.5f)))) + (0.12f * _e290)), (0.72f + (0.1f * _e345)), _e272), ((0.2f + (0.1f * _e327)) + ((0.55f * _e319) * _e307)), _e275), max(mix(mix(((0.43f + (0.35f * _e350)) + (0.1f * _e356)), 0f, _e272), (((0.8f - ((0.8f * _e319) * _e307)) - _e304) + (0.2f * _e370)), _e275), 0f), clamp(_e392, 0f, 1f)) * _e267));
}
let _e401 = phi_3287_;
phi_3286_ = _e401;
if (_e267 < 0f) {
let _e405 = given.uKind[3i];
let _e408 = given.uKind[1i];
let _e411 = (*w_1)[1u];
phi_3285_ = (0.1f + (0.12f * clamp((0.5f - _e411), 0f, 1f)));
phi_3284_ = mix(_e405, _e408, vec3<f32>(0.2f, 0.2f, 0.2f));
phi_3283_ = 0i;
loop {
let _e417 = phi_3285_;
let _e419 = phi_3284_;
let _e421 = phi_3283_;
local_7 = _e417;
local_8 = _e419;
local_9 = _e419;
local_10 = _e419;
if (_e421 < 4i) {
let _e423 = f32(_e421);
let _e425 = (*w_1)[0u];
let _e432 = given.uTime;
let _e434 = (_e423 + 1f);
param_21 = vec2<f32>((((_e425 * (1.5f + (0.6f * _e423))) + (_e423 * 9.7f)) + ((_e432 * 0.008f) * _e434)), (_e423 * 3.1f));
let _e439 = noise_f((&param_21));
let _e440 = (*w_1)[0u];
param_22 = vec2<f32>((((_e440 * (5f + (2f * _e423))) + (_e423 * 5.3f)) + ((_e432 * 0.02f) * _e434)), (_e423 * 7.7f));
let _e451 = noise_f((&param_22));
let _e462 = (*w_1)[1u];
let _e463 = ((((0.24f - (0.2f * _e423)) + ((0.36f - (0.05f * _e423)) * (_e439 - 0.42f))) + (0.09f * (_e451 - 0.5f))) - _e462);
let _e464 = smoothstep(-0.008f, 0.008f, _e463);
param_23 = (2.4f - (_e423 * 0.8f));
let _e479 = kindColour_f((&param_23));
local_11 = mix(_e417, (((0.36f + (0.1f * _e423)) * (0.3f + (0.7f * exp((-(max(_e463, 0f)) * (6.5f - _e423)))))) + 0.05f), _e464);
local_12 = mix(_e419, _e479, vec3(_e464));
continue;
} else {
break;
}
continuing {
let _e502 = local_11;
phi_3285_ = _e502;
let _e505 = local_12;
phi_3284_ = _e505;
phi_3283_ = (_e421 + 1i);
}
}
let _e485 = local_7;
let _e488 = local_8;
let _e491 = local_9;
let _e494 = local_10;
phi_3286_ = vec4<f32>(_e488.x, _e491.y, _e494.z, (_e485 * -(_e267)));
}
let _e498 = phi_3286_;
return _e498;
}
fn dsSpot_f(g: ptr<function, vec2<f32>>, rows: ptr<function, f32>, rest: ptr<function, f32>) -> Spot {
var o: Spot;
var thin: vec2<f32>;
var id: vec2<f32>;
var c_6: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var pic: vec4<f32>;
var param_35: vec2<f32>;
var v: vec2<f32>;
var a_1: vec2<f32>;
var t: vec2<f32>;
var param_36: f32;
var phi_3288_: i32;
var phi_3289_: i32;
var phi_792_: bool;
var phi_3291_: f32;
var phi_3295_: f32;
var phi_3294_: f32;
var phi_3297_: f32;
var phi_3296_: f32;
var phi_946_: bool;
var phi_3310_: f32;
var phi_3308_: f32;
var phi_3304_: vec3<f32>;
var phi_3306_: f32;
var phi_3311_: f32;
var phi_3316_: f32;
var phi_3317_: f32;
var phi_3329_: f32;
var phi_3326_: f32;
var phi_3332_: f32;
var phi_1309_: bool;
var phi_3337_: bool;
var phi_3352_: f32;
o.d = 9f;
o.s = 9f;
o.r = 0.1f;
o.a = 0f;
o.loud = 0f;
o.h = 0f;
o.v = vec2<f32>(0f, 0f);
o.n = vec2<f32>(0f, 0f);
let _e291 = given.uKind[0i];
o.hue = _e291;
let _e295 = given.uOwn[1i];
let _e296 = max(_e295, 0f);
let _e299 = given.uOwn[6i];
let _e301 = max(-(_e299), 0f);
let _e302 = max(_e299, 0f);
let _e303 = dsLine;
let _e305 = dsUp;
let _e307 = vec2<f32>((1f - _e303), (1f - _e305));
thin = _e307;
phi_3288_ = 0i;
loop {
let _e309 = phi_3288_;
if (_e309 <= 1i) {
phi_3289_ = 0i;
loop {
let _e312 = phi_3289_;
if (_e312 <= 1i) {
let _e315 = (*g)[1u];
let _e319 = (floor((_e315 - 0.5f)) + f32(_e309));
let _e321 = given.uVar;
let _e322 = (_e321 > 0.5f);
phi_792_ = _e322;
if _e322 {
phi_792_ = ((_e319 - (floor((_e319 / 2f)) * 2f)) > 0.5f);
}
let _e329 = phi_792_;
if _e329 {
let _e330 = dsUp;
phi_3291_ = (0.5f * (1f - _e330));
} else {
phi_3291_ = 0f;
}
let _e334 = phi_3291_;
let _e336 = (*g)[0u];
let _e342 = vec2<f32>((floor(((_e336 + _e334) - 0.5f)) + f32(_e312)), _e319);
id = _e342;
c_6 = ((_e342 + vec2<f32>(0.5f, 0.5f)) - vec2<f32>(_e334, 0f));
param_24 = (_e342 + vec2<f32>(3.1f, 3.1f));
let _e347 = hash21_f((&param_24));
param_25 = (_e342 + vec2<f32>(47.7f, 47.7f));
let _e349 = hash21_f((&param_25));
let _e350 = dsLine;
phi_3295_ = _e349;
phi_3294_ = _e347;
if (_e350 > 0f) {
param_26 = vec2<f32>(0.5f, _e319);
let _e353 = hash21_f((&param_26));
let _e354 = dsLine;
param_27 = vec2<f32>(9.5f, _e319);
let _e357 = hash21_f((&param_27));
let _e358 = dsLine;
phi_3295_ = mix(_e349, _e357, _e358);
phi_3294_ = mix(_e347, _e353, _e354);
}
let _e361 = phi_3295_;
let _e363 = phi_3294_;
let _e364 = dsUp;
phi_3297_ = _e361;
phi_3296_ = _e363;
if (_e364 > 0f) {
let _e367 = id[0u];
param_28 = vec2<f32>(_e367, 0.5f);
let _e369 = hash21_f((&param_28));
let _e370 = dsUp;
let _e372 = id[0u];
param_29 = vec2<f32>(_e372, 9.5f);
let _e374 = hash21_f((&param_29));
let _e375 = dsUp;
phi_3297_ = mix(_e361, _e374, _e375);
phi_3296_ = mix(_e363, _e369, _e370);
}
let _e378 = phi_3297_;
let _e380 = phi_3296_;
let _e390 = given.uTime;
let _e407 = c_6;
c_6 = (_e407 + (((vec2<f32>((fract((_e380 * 57.31f)) - 0.5f), (fract((_e378 * 91.7f)) - 0.5f)) * 0.62f) + (vec2<f32>(sin(((_e390 * (0.2f + (0.2f * _e380))) + (_e380 * 40f))), cos(((_e390 * (0.17f + (0.2f * _e378))) + (_e378 * 40f)))) * 0.07f)) * _e296));
let _e410 = c_6[0u];
let _e411 = (*g)[0u];
let _e412 = dsLine;
let _e415 = c_6[1u];
let _e416 = (*g)[1u];
let _e417 = dsUp;
let _e420 = (*rows);
let _e421 = dsAsp;
let _e423 = (*rows);
uv_1 = (vec2<f32>(mix(_e410, _e411, _e412), mix(_e415, _e416, _e417)) / vec2<f32>((_e420 * _e421), _e423));
let _e426 = (_e295 < 0f);
phi_946_ = _e426;
if !(_e426) {
let _e430 = given.uOwn[5i];
phi_946_ = (_e430 < 0f);
}
let _e433 = phi_946_;
if _e433 {
let _e434 = uv_1;
uv_1 = clamp(_e434, vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
}
let _e436 = uv_1;
param_30 = _e436;
let _e437 = piece_f((&param_30));
m = _e437;
let _e440 = given.uOwn[7i];
let _e441 = (_e440 != 0f);
if _e441 {
let _e442 = uv_1;
param_31 = (_e442 + vec2<f32>(0.07f, 0.03f));
let _e444 = piece_f((&param_31));
let _e445 = uv_1;
param_32 = (_e445 + vec2<f32>(-0.07f, -0.03f));
let _e447 = piece_f((&param_32));
let _e449 = uv_1;
param_33 = (_e449 + vec2<f32>(0.03f, -0.1f));
let _e451 = piece_f((&param_33));
let _e453 = uv_1;
param_34 = (_e453 + vec2<f32>(-0.03f, 0.1f));
let _e455 = piece_f((&param_34));
let _e457 = m;
m = mix(_e457, ((_e457 * 0.1f) + ((((_e444 + _e447) + _e451) + _e455) * 0.2f)), vec4(abs(_e440)));
}
let _e465 = m[3u];
let _e467 = given.uEnergy;
let _e471 = clamp((_e465 * (0.6f + (0.6f * _e467))), 0f, 1f);
let _e472 = m;
let _e474 = m[3u];
let _e479 = (0.56f * sqrt(_e471));
let _e480 = (*rest);
let _e483 = (_e480 * (0.6f + (0.7f * _e378)));
let _e486 = given.uKind[1i];
let _e491 = mix(_e291, _e486, vec3(clamp(((_e380 * 1.4f) - 0.2f), 0f, 1f)));
phi_3310_ = _e483;
phi_3308_ = _e479;
phi_3304_ = _e491;
if _e441 {
let _e493 = uv_1[0u];
let _e495 = dsAsp;
let _e498 = uv_1[1u];
param_35 = vec2<f32>(((_e493 - 0.5f) * _e495), (0.5f - _e498));
let _e501 = dsPicture_f((&param_35));
pic = _e501;
let _e503 = abs(_e440);
let _e507 = pic[3u];
let _e510 = dsDisc;
let _e514 = given.uOwn[3i];
phi_3310_ = mix(_e483, (_e507 * 0.66f), _e503);
phi_3308_ = (_e479 * (1f - ((0.8f * _e510) * max(_e514, 0f))));
phi_3304_ = mix(_e491, _e501.xyz, vec3(_e503));
}
let _e520 = phi_3310_;
let _e522 = phi_3308_;
let _e524 = phi_3304_;
let _e525 = m[3u];
if (_e440 < 0f) {
phi_3306_ = 0.34f;
} else {
let _e528 = dsDisc;
phi_3306_ = (0.72f - (0.5f * _e528));
}
let _e532 = phi_3306_;
let _e533 = (_e522 * _e522);
let _e534 = (_e520 * _e520);
let _e539 = abs(_e440);
let _e545 = sqrt((_e533 + _e534));
let _e546 = (_e301 > 0f);
phi_3311_ = _e545;
if (_e441 && _e546) {
phi_3311_ = mix(_e545, (0.33f + (0.16f * sqrt(clamp((2f * _e545), 0f, 1f)))), (_e301 * _e539));
}
let _e556 = phi_3311_;
let _e559 = given.uOwn[4i];
let _e561 = (_e296 > 0f);
phi_3316_ = _e556;
if ((_e559 > 0f) && _e561) {
phi_3316_ = mix(_e556, ((0.48f * _e556) / (0.2f + _e556)), (_e559 * _e296));
}
let _e569 = phi_3316_;
let _e574 = (_e569 * mix(1f, (0.45f + ((0.85f * _e380) * _e380)), _e296));
phi_3317_ = _e574;
if _e561 {
phi_3317_ = mix(_e574, min(_e574, 0.56f), _e296);
}
let _e578 = phi_3317_;
let _e582 = dsLine;
let _e583 = dsUp;
let _e586 = mix(_e578, (0.1f + (0.26f * sqrt(_e578))), (max(_e582, _e583) * 0.4f));
let _e587 = (*g);
let _e588 = c_6;
let _e590 = ((_e587 - _e588) * _e307);
v = _e590;
a_1 = abs(_e590);
let _e592 = length(_e590);
let _e593 = (_e592 - _e586);
phi_3329_ = _e593;
if _e546 {
let _e595 = a_1[0u];
let _e597 = a_1[1u];
phi_3329_ = mix(_e593, (max(_e595, _e597) - min((_e586 * 0.92f), 0.46f)), _e301);
}
let _e604 = phi_3329_;
phi_3332_ = _e604;
if (_e302 > 0f) {
param_36 = ((_e380 * 6.2831855f) + (0.25f * sin(((_e390 * 0.2f) + (_e378 * 20f)))));
let _e613 = rot_f((&param_36));
t = (_e613 * _e590);
if (_e592 > 0.0001f) {
let _e617 = t[1u];
let _e619 = t[0u];
phi_3326_ = atan2(_e617, _e619);
} else {
phi_3326_ = 0f;
}
let _e622 = phi_3326_;
phi_3332_ = mix(_e604, (_e592 - (_e586 * (0.42f + (0.72f * sqrt((abs(cos(((_e622 * 0.5f) * floor((5f + (3f * fract((_e378 * 13.7f)))))))) + 0.001f)))))), _e302);
}
let _e640 = phi_3332_;
let _e642 = (_e561 && (_e640 < 0f));
phi_1309_ = _e642;
if _e642 {
let _e643 = o.d;
phi_1309_ = (_e643 < 0f);
}
let _e646 = phi_1309_;
if _e646 {
let _e647 = o.h;
phi_3337_ = (_e380 > _e647);
} else {
let _e649 = o.d;
phi_3337_ = (_e640 < _e649);
}
let _e652 = phi_3337_;
if _e652 {
o.d = _e640;
o.r = max(_e586, 0.02f);
let _e654 = m[3u];
o.a = _e654;
o.loud = _e471;
o.h = _e380;
o.v = _e590;
o.hue = mix(_e524, (_e472.xyz / vec3(max(_e474, 0.001f))), vec3((smoothstep(0f, 0.12f, _e525) * mix(1f, (_e532 * smoothstep(0f, 1.2f, (_e533 / (_e534 + 0.02f)))), _e539))));
}
let _e659 = (length((_e590 - ((vec2<f32>(0.3f, 0.34f) * _e586) * _e307))) - _e586);
phi_3352_ = _e659;
if _e546 {
let _e661 = v[0u];
let _e663 = thin[0u];
let _e668 = v[1u];
let _e670 = thin[1u];
phi_3352_ = mix(_e659, (max(abs((_e661 - (0.16f * _e663))), abs((_e668 - (0.18f * _e670)))) - min((_e586 * 0.92f), 0.46f)), _e301);
}
let _e680 = phi_3352_;
let _e681 = o.s;
o.s = min(_e681, _e680);
continue;
} else {
break;
}
continuing {
phi_3289_ = (_e312 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_3288_ = (_e309 + 1i);
}
}
let _e685 = o.v;
let _e686 = o.r;
o.n = (_e685 / vec2(_e686));
let _e689 = o;
return _e689;
}
fn dsOther_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var wide: vec2<f32>;
var o_1: Spot;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var n: vec3<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var phi_3425_: f32;
var phi_3402_: f32;
var phi_3450_: f32;
var phi_3437_: f32;
var phi_3407_: f32;
var phi_3398_: f32;
var phi_3403_: vec3<f32>;
var phi_3429_: vec3<f32>;
var phi_3412_: vec3<f32>;
var phi_3410_: vec2<f32>;
var phi_3417_: vec3<f32>;
var phi_3453_: vec3<f32>;
var phi_3456_: vec3<f32>;
var phi_3455_: vec3<f32>;
let _e271 = given.uRes[0u];
let _e274 = given.uRes[1u];
dsAsp = (_e271 / _e274);
let _e278 = given.uOwn[2i];
dsLine = max(_e278, 0f);
dsUp = max(-(_e278), 0f);
let _e282 = (*p_5);
q_1 = _e282;
let _e285 = given.uOwn[3i];
let _e286 = max(_e285, 0f);
let _e288 = max(-(_e285), 0f);
let _e291 = given.uOwn[4i];
let _e292 = max(_e291, 0f);
let _e294 = max(-(_e291), 0f);
let _e297 = given.uOwn[5i];
let _e298 = max(_e297, 0f);
let _e300 = max(-(_e297), 0f);
phi_3425_ = 0f;
phi_3402_ = 1f;
if (_e300 > 0f) {
let _e303 = (*p_5)[0u];
let _e306 = (*p_5)[1u];
let _e309 = given.uTime;
let _e315 = (*p_5)[0u];
let _e324 = ((((_e303 * 8f) + (0.5f * sin(((_e306 * 1.7f) + (_e309 * 0.17f))))) + (0.8f * sin(((_e315 * 2.3f) + 1f)))) + (0.35f * sin((_e309 * 0.11f))));
let _e329 = q_1[0u];
q_1[0u] = (_e329 + ((_e300 * 0.066f) * sin(_e324)));
let _e334 = (*p_5)[1u];
let _e338 = q_1[1u];
q_1[1u] = (_e338 + (((_e300 * 0.028f) * cos(_e324)) * (0.6f - _e334)));
let _e343 = (0.5f + (0.5f * sin((_e324 - 0.9f))));
phi_3425_ = (_e300 * pow(_e343, 9f));
phi_3402_ = mix(1f, (0.3f + (0.95f * _e343)), _e300);
}
let _e350 = phi_3425_;
let _e352 = phi_3402_;
let _e353 = (_e298 > 0f);
phi_3450_ = 1f;
phi_3437_ = 0f;
phi_3407_ = 0f;
if _e353 {
let _e354 = (1.25f * _e298);
let _e355 = sin(_e354);
let _e356 = cos(_e354);
let _e358 = (*p_5)[1u];
let _e360 = (_e356 - (_e358 * _e355));
let _e363 = max(_e360, 0.02f);
let _e364 = ((_e356 + (0.5f * _e355)) / _e363);
let _e366 = (*p_5)[0u];
let _e368 = (*p_5)[1u];
q_1 = ((mix(vec2<f32>(1f, 1f), vec2<f32>(0.62f, 0.62f), vec2(_e298)) * vec2<f32>((_e366 * _e364), ((((_e368 * _e364) + 0.5f) * _e356) + ((_e364 - 1f) * _e355)))) - vec2<f32>(0f, 0.5f));
phi_3450_ = (1f / _e363);
phi_3437_ = (smoothstep(2.2f, 8f, _e364) * _e298);
phi_3407_ = (smoothstep(0.06f, 0.02f, _e360) * _e298);
}
let _e386 = phi_3450_;
let _e388 = phi_3437_;
let _e390 = phi_3407_;
let _e393 = given.uOwn[1i];
if (_e393 < 0f) {
let _e397 = q_1[1u];
let _e400 = given.uTime;
let _e406 = q_1[0u];
let _e408 = q_1[1u];
let _e419 = q_1[0u];
let _e421 = q_1[1u];
let _e431 = q_1;
q_1 = (_e431 + (vec2<f32>((0.03f * sin(((_e397 * 7f) + (_e400 * 0.09f)))), ((0.075f * sin((((_e406 * 3.1f) + (0.8f * sin(((_e408 * 4f) + (_e400 * 0.07f))))) - (_e400 * 0.12f)))) + (0.035f * sin((((_e419 * 7.3f) + (_e421 * 5f)) + (_e400 * 0.1f)))))) * -(_e393)));
}
let _e434 = given.uVar;
let _e438 = given.uOwn[0i];
let _e443 = (mix(27f, 36f, _e434) * exp2((_e438 * select(1.7f, 1.55f, (_e438 > 0f)))));
let _e445 = q_1[0u];
let _e446 = dsAsp;
let _e450 = q_1[1u];
let _e453 = dsAsp;
let _e456 = (vec2<f32>(((_e445 / _e446) + 0.5f), (0.5f - _e450)) * vec2<f32>((_e443 * _e453), _e443));
let _e457 = fwidth(_e456);
wide = _e457;
let _e459 = wide[0u];
let _e460 = dsLine;
let _e464 = wide[1u];
let _e465 = dsUp;
let _e470 = clamp((0.6f * max((_e459 * (1f - _e460)), (_e464 * (1f - _e465)))), 0.01f, 0.6f);
let _e476 = given.uOwn[6i];
let _e477 = abs(_e476);
let _e481 = max(_e476, 0f);
param_37 = _e456;
param_38 = _e443;
param_39 = ((0.2f * max(max(max(abs(_e285), abs(_e291)), _e477), _e300)) * (1f + (1.1f * _e481)));
let _e485 = dsSpot_f((&param_37), (&param_38), (&param_39));
o_1 = _e485;
let _e487 = o_1.d;
phi_3398_ = _e487;
if (_e294 > 0f) {
let _e490 = o_1.r;
let _e492 = (0.022f + (0.045f * _e490));
let _e496 = o_1.r;
let _e502 = o_1.r;
let _e509 = o_1.v;
let _e511 = o_1.r;
let _e514 = o_1.r;
phi_3398_ = mix(_e487, min((abs((_e487 + _e492)) - _e492), min((abs((_e487 + (0.4f * _e496))) - (0.7f * _e492)), min((abs((_e487 + (0.7f * _e502))) - (0.5f * _e492)), ((length(_e509) - (0.09f * _e511)) + (0.4f * max((0.2f - _e514), 0f)))))), _e294);
}
let _e524 = phi_3398_;
let _e527 = (*p_5);
let _e529 = (*p_5);
phi_3403_ = vec3<f32>(0f, 0f, 0f);
if (_e286 > 0f) {
let _e537 = given.uKind[3i];
let _e542 = q_1;
param_40 = (_e542 * vec2<f32>(90f, 190f));
let _e544 = noise_f((&param_40));
let _e547 = q_1;
param_41 = (_e547 * 5f);
let _e549 = fbm_f((&param_41));
phi_3403_ = (((mix(vec3<f32>(0.95f, 0.925f, 0.87f), (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e537 * 0.2f)), vec3<f32>(0.3f, 0.3f, 0.3f)) * (1.04f - (0.34f * dot((_e527 - vec2<f32>(-0.35f, 0.25f)), (_e529 - vec2<f32>(-0.35f, 0.25f)))))) * ((0.95f + (0.05f * _e544)) + (0.05f * (_e549 - 0.5f)))) * mix(1f, _e352, 0.75f));
}
let _e557 = phi_3403_;
let _e558 = (_e557 * _e286);
let _e559 = (_e288 > 0f);
phi_3429_ = _e558;
if (_e559 && (_e390 < 0.999f)) {
let _e562 = q_1;
param_42 = _e562;
let _e563 = (*p_5);
param_43 = _e563;
let _e564 = dsFar_f((&param_42), (&param_43));
phi_3429_ = (_e558 + ((_e564 * _e288) * mix(1f, _e352, 0.8f)));
}
let _e570 = phi_3429_;
let _e572 = o_1.a;
let _e575 = given.uOwn[7i];
let _e576 = abs(_e575);
let _e578 = max(_e572, (_e576 * 0.5f));
let _e580 = o_1.hue;
let _e581 = o_1.a;
let _e595 = o_1.hue;
let _e597 = o_1.hue;
let _e598 = o_1.hue;
let _e603 = o_1.loud;
let _e609 = mix((_e580 * mix((0.4f + (0.75f * _e581)), ((0.42f + (0.75f * _e578)) + ((0.34f * _e481) * (1f - _e578))), max(max(_e288, _e292), max(_e576, _e477)))), mix((_e595 * 0.82f), (_e597 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e598 * 0.5f))), vec3((0.5f + (0.3f * _e603)))), vec3(_e286));
phi_3412_ = _e609;
if (_e476 > 0f) {
let _e612 = o_1.n;
let _e613 = length(_e612);
let _e620 = given.uKind[4i];
let _e623 = given.uKind[3i];
let _e625 = o_1.h;
phi_3412_ = mix((_e609 * mix(1f, (0.62f + (0.55f * _e613)), _e476)), (mix(_e620, _e623, vec3(_e625)) * (0.75f + (0.4f * (1f - _e286)))), vec3(((_e476 * smoothstep(0.3f, 0.2f, _e613)) * (1f - (0.8f * clamp((_e470 * 2.5f), 0f, 1f))))));
}
let _e642 = phi_3412_;
phi_3417_ = _e642;
if (_e292 > 0f) {
let _e645 = o_1.n;
let _e646 = clamp(_e645, vec2<f32>(-1f, -1f), vec2<f32>(1f, 1f));
phi_3410_ = _e646;
if (_e476 < 0f) {
phi_3410_ = mix(_e646, (((_e646 * _e646) * _e646) * 0.8f), vec2(-(_e476)));
}
let _e655 = phi_3410_;
let _e663 = vec3<f32>(_e655.x, _e655.y, (sqrt(max((1f - dot(_e655, _e655)), 0f)) + 0.05f));
let _e666 = (_e663 / vec3(length(_e663)));
n = _e666;
let _e670 = clamp(((dot(_e666, vec3<f32>(-0.53f, -0.6f, 0.6f)) * 0.72f) + 0.28f), 0f, 1f);
let _e674 = o_1.hue;
let _e683 = o_1.loud;
let _e687 = o_1.hue;
let _e688 = o_1.hue;
let _e690 = o_1.loud;
let _e695 = n[2u];
phi_3417_ = mix(_e642, ((((_e674 * ((0.1f + (0.24f * _e286)) + (((1.15f - (0.2f * _e286)) * _e670) * _e670))) * (0.72f + (0.6f * _e683))) + (((_e687 * _e688) * (0.22f + (0.5f * _e690))) * pow((1f - _e695), 2f))) + ((vec3<f32>(1f, 0.97f, 0.93f) * pow(clamp(dot(_e666, vec3<f32>(-0.29623735f, -0.33536303f, 0.8943014f)), 0f, 1f), 46f)) * 0.7f)), vec3(_e292));
}
let _e706 = phi_3417_;
let _e710 = o_1.hue;
let _e713 = ((_e706 * mix(1f, _e352, mix(0.85f, 0.6f, _e286))) + ((_e710 * _e350) * 0.16f));
let _e715 = o_1.s;
let _e721 = o_1.d;
let _e732 = o_1.hue;
let _e733 = o_1.loud;
let _e735 = o_1.loud;
let _e739 = (1f - _e286);
let _e741 = ((_e570 * (1f - (0.55f * (_e292 * smoothstep(0.16f, -0.16f, _e715))))) + (((((_e732 * _e733) * _e735) * 0.5f) * (exp((-(max(_e721, 0f)) * mix(9f, (4f + (9f * max(_e393, 0f))), _e434))) * max(_e434, 0f))) * _e739));
let _e749 = o_1.v;
let _e753 = o_1.a;
let _e757 = (mix(_e741, _e713, vec3((smoothstep(_e470, -(_e470), _e524) * mix(1f, 0.94f, _e286)))) + (((vec3<f32>(0.05f, 0.05f, 0.05f) * smoothstep((0.05f + _e470), (0.05f - _e470), length(_e749))) * step(_e753, 0.02f)) * _e739));
phi_3455_ = _e757;
if _e353 {
let _e762 = mix(_e757, mix(mix(_e741, _e713, vec3<f32>(0.3f, 0.3f, 0.3f)), _e741, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((_e388 * 0.8f)));
let _e765 = max(_e390, (smoothstep(5f, 14f, _e386) * _e298));
phi_3456_ = _e762;
if (_e765 > 0f) {
let _e769 = given.uKind[1i];
let _e775 = (*p_5)[1u];
let _e778 = ((mix(vec3<f32>(0.95f, 0.925f, 0.87f), (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e769 * 0.25f)), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e286) * (0.82f + (0.35f * _e775)));
phi_3453_ = _e778;
if _e559 {
let _e779 = (*p_5);
param_44 = _e779;
let _e780 = (*p_5);
param_45 = _e780;
let _e781 = dsFar_f((&param_44), (&param_45));
phi_3453_ = (_e778 + (_e781 * _e288));
}
let _e785 = phi_3453_;
let _e790 = given.uKind[0i];
let _e794 = (*p_5)[1u];
let _e796 = max((_e794 - 0.3f), 0f);
phi_3456_ = mix(_e762, (_e785 + (((mix(_e790, _e769, vec3<f32>(0.5f, 0.5f, 0.5f)) * (1f - max(_e286, _e288))) * 0.1f) * exp((_e796 * -9f)))), vec3(_e765));
}
let _e805 = phi_3456_;
phi_3455_ = _e805;
}
let _e807 = phi_3455_;
return _e807;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_46: vec2<f32>;
var g_1: vec2<f32>;
var id_1: vec2<f32>;
var m_1: vec4<f32>;
var param_47: vec2<f32>;
var phi_2487_: bool;
var phi_2494_: bool;
var phi_2501_: bool;
var phi_2508_: bool;
var phi_2515_: bool;
var phi_2522_: bool;
var phi_2529_: bool;
var phi_2575_: bool;
let _e263 = given.uOwn[0i];
let _e264 = (_e263 != 0f);
phi_2487_ = _e264;
if !(_e264) {
let _e268 = given.uOwn[1i];
phi_2487_ = (_e268 != 0f);
}
let _e271 = phi_2487_;
phi_2494_ = _e271;
if !(_e271) {
let _e275 = given.uOwn[2i];
phi_2494_ = (_e275 != 0f);
}
let _e278 = phi_2494_;
phi_2501_ = _e278;
if !(_e278) {
let _e282 = given.uOwn[3i];
phi_2501_ = (_e282 != 0f);
}
let _e285 = phi_2501_;
phi_2508_ = _e285;
if !(_e285) {
let _e289 = given.uOwn[4i];
phi_2508_ = (_e289 != 0f);
}
let _e292 = phi_2508_;
phi_2515_ = _e292;
if !(_e292) {
let _e296 = given.uOwn[5i];
phi_2515_ = (_e296 != 0f);
}
let _e299 = phi_2515_;
phi_2522_ = _e299;
if !(_e299) {
let _e303 = given.uOwn[6i];
phi_2522_ = (_e303 != 0f);
}
let _e306 = phi_2522_;
phi_2529_ = _e306;
if !(_e306) {
let _e310 = given.uOwn[7i];
phi_2529_ = (_e310 != 0f);
}
let _e313 = phi_2529_;
if _e313 {
let _e314 = (*p_6);
param_46 = _e314;
let _e315 = dsOther_f((&param_46));
return _e315;
}
let _e318 = given.uRes[0u];
let _e321 = given.uRes[1u];
let _e322 = (_e318 / _e321);
let _e324 = (*p_6)[0u];
let _e328 = (*p_6)[1u];
let _e332 = given.uVar;
let _e333 = mix(27f, 36f, _e332);
let _e334 = (_e333 * _e322);
g_1 = (vec2<f32>(((_e324 / _e322) + 0.5f), (0.5f - _e328)) * vec2<f32>(_e334, _e333));
let _e337 = (_e332 > 0.5f);
phi_2575_ = _e337;
if _e337 {
let _e339 = g_1[1u];
let _e340 = floor(_e339);
phi_2575_ = ((_e340 - (floor((_e340 / 2f)) * 2f)) > 0.5f);
}
let _e347 = phi_2575_;
let _e348 = select(0f, 0.5f, _e347);
let _e350 = g_1[0u];
g_1[0u] = (_e350 + _e348);
let _e352 = g_1;
id_1 = floor(_e352);
let _e357 = id_1[0u];
let _e362 = id_1[1u];
param_47 = vec2<f32>((((_e357 + 0.5f) - _e348) / _e334), ((_e362 + 0.5f) / _e333));
let _e366 = piece_f((&param_47));
m_1 = _e366;
let _e368 = m_1[3u];
let _e370 = given.uEnergy;
let _e374 = clamp((_e368 * (0.6f + (0.6f * _e370))), 0f, 1f);
let _e377 = length((fract(_e352) - vec2<f32>(0.5f, 0.5f)));
let _e378 = (_e377 - (0.56f * sqrt(_e374)));
let _e379 = (_e333 / _e321);
let _e380 = (_e379 * 1.2f);
let _e382 = m_1[3u];
let _e385 = (_e366.xyz / vec3(max(_e382, 0.001f)));
let _e386 = m_1[3u];
let _e408 = m_1[3u];
return ((((_e385 * (0.4f + (0.75f * _e386))) * smoothstep(_e380, (_e379 * -1.2f), _e378)) + (((((_e385 * _e374) * _e374) * 0.5f) * exp((-(max(_e378, 0f)) * mix(9f, 4f, _e332)))) * _e332)) + ((vec3<f32>(0.05f, 0.05f, 0.05f) * smoothstep((0.05f + _e380), (0.05f - _e380), _e377)) * step(_e408, 0.02f)));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_48: f32;
var phi_3457_: f32;
let _e259 = given.uStand[0u];
param_48 = _e259;
let _e260 = rot_f((&param_48));
let _e261 = (*p_7);
(*p_7) = (_e260 * _e261);
let _e265 = given.uBend[0u];
if (_e265 > 1.5f) {
let _e267 = (6.2831855f / _e265);
let _e268 = (*p_7);
let _e269 = length(_e268);
if (_e269 > 0.00001f) {
let _e272 = (*p_7)[1u];
let _e274 = (*p_7)[0u];
phi_3457_ = atan2(_e272, _e274);
} else {
phi_3457_ = 0f;
}
let _e277 = phi_3457_;
let _e284 = abs(((_e277 - (floor((_e277 / _e267)) * _e267)) - (3.1415927f / _e265)));
(*p_7) = (vec2<f32>(cos(_e284), sin(_e284)) * _e269);
}
let _e291 = given.uBend[1u];
let _e293 = (*p_7);
let _e294 = (*p_7);
let _e299 = (*p_7);
(*p_7) = (_e299 * max(0.2f, (1f + ((0.55f * _e291) * dot(_e293, _e294)))));
let _e303 = given.uBend[2u];
let _e306 = (*p_7)[1u];
let _e309 = given.uTime;
let _e313 = (*p_7)[1u];
let _e321 = (*p_7)[0u];
let _e326 = (*p_7)[0u];
let _e335 = (*p_7);
(*p_7) = (_e335 + (vec2<f32>((sin(((_e306 * 9f) + (_e309 * 0.53f))) + (0.6f * sin(((_e313 * 21f) - (_e309 * 0.71f))))), (sin(((_e321 * 8f) - (_e309 * 0.47f))) + (0.6f * sin(((_e326 * 19f) + (_e309 * 0.67f)))))) * (0.02f * _e303)));
let _e337 = (*p_7);
let _e340 = given.uStand[3u];
let _e344 = given.uStand;
return ((_e337 / vec2(_e340)) + _e344.yz);
}
fn main_1() {
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: vec2<f32>;
var phi_3278_: vec2<f32>;
var phi_3279_: vec3<f32>;
let _e264 = gl_FragCoord_1[0u];
let _e267 = given.uRes[1u];
let _e269 = gl_FragCoord_1[1u];
let _e271 = gl_FragCoord_1;
let _e276 = vec4<f32>(_e264, (_e267 - _e269), _e271.z, _e271.w).xy;
let _e278 = given.uRes;
let _e282 = ((_e276 - (_e278 * 0.5f)) / vec2(_e267));
let _e284 = given.uSize;
let _e287 = (_e282 / vec2((0.5f + _e284)));
let _e289 = given.uWorld;
let _e290 = (_e289 > 0.5f);
phi_3278_ = _e287;
if _e290 {
param_49 = _e287;
let _e291 = worldStand_f((&param_49));
phi_3278_ = _e291;
}
let _e293 = phi_3278_;
param_50 = _e293;
let _e294 = render_f((&param_50));
let _e295 = max(_e294, vec3<f32>(0f, 0f, 0f));
phi_3279_ = _e295;
if _e290 {
param_51 = _e295;
param_52 = _e282;
let _e296 = worldColour_f((&param_51), (&param_52));
phi_3279_ = _e296;
}
let _e298 = phi_3279_;
param_53 = _e298;
let _e300 = given.uHue;
param_54 = _e300;
let _e301 = hueShift_f((&param_53), (&param_54));
param_55 = _e301;
let _e302 = grade_f((&param_55));
let _e304 = given.uTime;
param_56 = (_e276 + vec2((fract(_e304) * 91.7f)));
let _e309 = hash21_f((&param_56));
let _e314 = clamp((_e302 + vec3(((_e309 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e314.x, _e314.y, _e314.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
