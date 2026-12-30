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
let _e267 = (*p);
(*p) = fract((_e267 * vec2<f32>(105.354f, 406.228f)));
let _e270 = (*p);
let _e271 = (*p);
let _e274 = (*p);
(*p) = (_e274 + vec2(dot(_e270, (_e271 + vec2<f32>(47.04f, 47.04f)))));
let _e278 = (*p)[0u];
let _e280 = (*p)[1u];
return fract((_e278 * _e280));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e267 = (*c);
let _e275 = (*c)[2u];
let _e279 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e267.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e279)) * _e275);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e269 = (*c_1);
let _e274 = (*c_1);
let _e280 = (*c_1)[2u];
let _e282 = (*c_1)[1u];
let _e285 = mix(vec4<f32>(_e269.z, _e269.y, -1f, 0.6666667f), vec4<f32>(_e274.y, _e274.z, 0f, -0.33333334f), vec4(step(_e280, _e282)));
q = _e285;
let _e288 = (*c_1)[0u];
let _e293 = (*c_1)[0u];
let _e298 = q[0u];
let _e299 = (*c_1)[0u];
r = mix(vec4<f32>(_e285.x, _e285.y, _e285.w, _e288), vec4<f32>(_e293, _e285.y, _e285.z, _e285.x), vec4(step(_e298, _e299)));
let _e304 = r[0u];
let _e306 = r[3u];
let _e308 = r[1u];
let _e310 = (_e304 - min(_e306, _e308));
let _e312 = r[2u];
let _e313 = r[3u];
let _e314 = r[1u];
let _e321 = r[0u];
let _e324 = r[0u];
return vec3<f32>(abs((_e312 + ((_e313 - _e314) / ((6f * _e310) + 0.000001f)))), (_e310 / (_e321 + 0.000001f)), _e324);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3747_: bool;
let _e271 = given.uCalm;
let _e272 = (_e271 <= 0f);
phi_3747_ = _e272;
if _e272 {
let _e274 = given.uPull;
phi_3747_ = (_e274 <= 0f);
}
let _e277 = phi_3747_;
if _e277 {
let _e278 = (*c_2);
return _e278;
}
let _e279 = (*c_2);
param = _e279;
let _e280 = gradeToHsv_f((&param));
h = _e280;
let _e282 = given.uArcMid;
let _e284 = given.uArcWide;
let _e286 = h[0u];
let _e294 = h[1u];
let _e297 = h[2u];
param_1 = vec3<f32>(fract((_e282 + (_e284 * sin((6.2831855f * (_e286 - 0.32f)))))), (_e294 * 0.9f), _e297);
let _e299 = gradeToRgb_f((&param_1));
let _e300 = (*c_2);
let _e302 = given.uPull;
(*c_2) = mix(_e300, _e299, vec3(_e302));
let _e305 = (*c_2);
let _e307 = (*c_2);
(*c_2) = mix(_e307, vec3(dot(_e305, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e271));
let _e311 = min(_e271, 0.5f);
let _e312 = (*c_2);
return ((_e312 * (1f - (0.2f * _e311))) + vec3((0.024f * _e311)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e268 = (*turn);
let _e269 = (_e268 * 6.2831855f);
let _e270 = cos(_e269);
let _e271 = (*c_3);
let _e273 = (*c_3);
let _e278 = (*c_3);
return (((_e271 * _e270) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e273) * sin(_e269))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e278)) * (1f - _e270)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e267 = (*c_4);
return dot(_e267, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4564_: f32;
var phi_4565_: vec3<f32>;
var phi_4566_: f32;
let _e271 = (*c_5);
let _e275 = given.uTouch[0u];
(*c_5) = (min(_e271, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e275)));
let _e279 = (*c_5);
let _e282 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e279, vec3((1f + (select(1.1f, 0.7f, (_e282 < 0f)) * _e282)))), vec3<f32>(0f, 0f, 0f));
let _e290 = (*c_5);
param_2 = _e290;
let _e291 = worldLight_f((&param_2));
let _e294 = given.uTouch[3u];
phi_4564_ = _e291;
if (_e294 > 0f) {
let _e296 = (*c_5);
(*c_5) = max((_e296 + vec3((_e294 * (1f - (2f * min(_e291, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e304 = (*c_5);
param_3 = _e304;
let _e305 = worldLight_f((&param_3));
phi_4564_ = _e305;
}
let _e307 = phi_4564_;
let _e309 = given.uToned;
if (_e309 > 0f) {
let _e311 = clamp(_e307, 0f, 1f);
if (_e311 < 0.5f) {
let _e315 = given.uTones[0i];
let _e318 = given.uTones[1i];
phi_4565_ = mix(_e315, _e318, vec3(smoothstep(0f, 0.5f, _e311)));
} else {
let _e324 = given.uTones[1i];
let _e327 = given.uTones[2i];
phi_4565_ = mix(_e324, _e327, vec3(smoothstep(0.5f, 1f, _e311)));
}
let _e332 = phi_4565_;
let _e333 = (*c_5);
(*c_5) = mix(_e333, _e332, vec3(_e309));
}
let _e336 = (*c_5);
param_4 = _e336;
let _e337 = worldLight_f((&param_4));
let _e339 = (*c_5);
let _e342 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e337), _e339, vec3((1f + (select(1.2f, 1f, (_e342 < 0f)) * _e342)))), vec3<f32>(0f, 0f, 0f));
let _e352 = given.uMist[3u];
if (_e352 > 0f) {
let _e355 = (*p_1)[1u];
let _e357 = clamp((0.5f + _e355), 0f, 1f);
let _e359 = given.uMistFrom;
if (_e359 < 0f) {
phi_4566_ = mix(1f, (1f - _e357), -(_e359));
} else {
phi_4566_ = mix(1f, _e357, _e359);
}
let _e366 = phi_4566_;
let _e367 = (*c_5);
let _e369 = given.uMist;
(*c_5) = mix(_e367, _e369.xyz, vec3(clamp((_e352 * mix(1f, (1.4f * _e366), abs(_e359))), 0f, 1f)));
}
let _e378 = (*c_5);
let _e380 = given.uEdge;
let _e381 = (*p_1);
return (_e378 * (1f - (_e380 * smoothstep(0.3f, 1.05f, length((_e381 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e267 = (*light);
(*light) = max(_e267, vec3<f32>(0f, 0f, 0f));
let _e269 = (*light);
let _e270 = (*light);
let _e274 = (*light);
(*light) = ((_e269 * (vec3<f32>(1f, 1f, 1f) + (_e270 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e274));
let _e277 = (*light);
return pow(_e277, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bcUp_f(x: ptr<function, f32>) -> f32 {
let _e267 = (*x);
return max(_e267, 0f);
}
fn bcBody_f(o: ptr<function, vec2<f32>>, lit: ptr<function, f32>, tint: ptr<function, vec3<f32>>, under: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: f32;
let _e271 = (*o);
let _e272 = (*o);
let _e274 = min(dot(_e271, _e272), 1f);
let _e276 = sqrt((1f - _e274));
let _e277 = (*o);
let _e280 = vec3<f32>(_e277.x, _e277.y, _e276);
let _e281 = (1f - _e276);
let _e285 = pow(clamp(dot(_e280, vec3<f32>(-0.23043825f, 0.28053352f, 0.93177205f)), 0f, 1f), 60f);
let _e286 = (*lit);
let _e287 = clamp(_e286, 0f, 1f);
let _e288 = (*tint);
let _e292 = (*under);
let _e303 = (*o)[1u];
let _e314 = (_e288 * _e287);
let _e325 = dot(_e280, vec3<f32>(-0.46f, 0.56f, 0.69f));
let _e334 = (*tint);
let _e352 = given.uOwn[4i];
param_5 = _e352;
let _e353 = bcUp_f((&param_5));
return mix((((((_e292 * mix(vec3<f32>(0.94f, 0.94f, 0.94f), (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e288 * 1.1f)), vec3((0.62f + (0.38f * _e287))))) * (1f - ((0.9f * smoothstep(0.45f, 1f, _e274)) * (0.75f - (0.45f * _e303))))) + ((_e288 * pow(clamp(dot(_e280, vec3<f32>(0.42f, -0.6f, 0.68f)), 0f, 1f), 4f)) * (0.35f + (1.3f * _e287)))) + ((_e314 * 0.35f) * _e276)) + ((vec3<f32>(1f, 0.97f, 0.92f) * _e285) * 1.1f)), (((mix(vec3<f32>(0.6f, 0.57f, 0.53f), _e288, vec3((0.8f + (0.2f * _e287)))) * (0.07f + clamp(((_e325 * 0.75f) + 0.25f), 0f, 1f))) * (0.75f + (0.8f * _e287))) + ((((((vec3<f32>(0.25f, 0.25f, 0.25f) + (_e334 * 0.4f)) * 0.35f) * (_e281 * _e281)) + ((vec3<f32>(0.108f, 0.084f, 0.096f) * smoothstep(0.3f, 0.8f, _e274)) * clamp(_e325, 0f, 1f))) + vec3((_e285 * 0.75f))) + (_e314 * 0.3f))), vec3(_e353));
}
fn bead_f(o_1: ptr<function, vec2<f32>>, lit_1: ptr<function, f32>, tint_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e269 = (*o_1);
let _e270 = (*o_1);
let _e271 = dot(_e269, _e270);
if (_e271 > 1f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e274 = sqrt((1f - _e271));
let _e275 = (*o_1);
let _e278 = vec3<f32>(_e275.x, _e275.y, _e274);
let _e287 = (*tint_1);
let _e294 = (*lit_1);
let _e299 = (*tint_1);
let _e300 = (*lit_1);
let _e308 = (*lit_1);
let _e310 = (*lit_1);
return (((((_e287 * 0.5f) + vec3<f32>(0.2f, 0.25f, 0.35f)) * (0.0015f + (0.02f * pow((1f - _e274), 2f)))) + ((vec3<f32>(0.9f, 0.95f, 1f) * pow(clamp(dot(_e278, vec3<f32>(-0.45112923f, 0.55138016f, 0.7017566f)), 0f, 1f), 26f)) * (0.035f + (0.6f * _e294)))) + (((_e299 * _e300) * ((0.3f + ((0.55f * _e274) * _e274)) + (1.3f * pow(clamp(dot(_e278, vec3<f32>(0.30036065f, -0.6007213f, 0.7408896f)), 0f, 1f), 6f)))) + ((((((vec3<f32>(1f, 1f, 1f) * _e308) * _e310) * 0.3f) * _e274) * _e274) * _e274)));
}
fn bcEdge_f(o_2: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var phi_3924_: f32;
var phi_3925_: f32;
let _e268 = (*o_2);
let _e269 = length(_e268);
let _e272 = given.uOwn[1i];
phi_3924_ = _e269;
if (_e272 > 0f) {
let _e274 = (*o_2);
let _e275 = (*o_2);
let _e276 = (_e274 * _e275);
q_1 = (_e276 * _e276);
let _e279 = q_1[0u];
let _e281 = q_1[1u];
phi_3924_ = mix(_e269, pow(((_e279 + _e281) + 0.000000001f), 0.25f), _e272);
}
let _e287 = phi_3924_;
phi_3925_ = _e287;
if (_e272 < 0f) {
let _e290 = (*o_2)[0u];
let _e294 = (*o_2)[1u];
phi_3925_ = mix(_e287, (((abs(_e290) * 1.12f) + (abs(_e294) * 0.82f)) * 0.94f), -(_e272));
}
let _e302 = phi_3925_;
return _e302;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_300_: bool;
var phi_307_: bool;
var phi_314_: bool;
let _e268 = (*uv)[0u];
let _e269 = (_e268 < 0f);
phi_300_ = _e269;
if !(_e269) {
let _e271 = (*uv)[0u];
phi_300_ = (_e271 > 1f);
}
let _e274 = phi_300_;
phi_307_ = _e274;
if !(_e274) {
let _e277 = (*uv)[1u];
phi_307_ = (_e277 < 0f);
}
let _e280 = phi_307_;
phi_314_ = _e280;
if !(_e280) {
let _e283 = (*uv)[1u];
phi_314_ = (_e283 > 1f);
}
let _e286 = phi_314_;
if _e286 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e287 = (*uv);
let _e288 = textureSample(uMapT, uMapS, _e287);
return _e288;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e267 = (*k);
(*k) = clamp(_e267, 0f, 4f);
let _e269 = (*k);
let _e271 = i32(floor(_e269));
let _e274 = given.uKind[_e271];
let _e279 = given.uKind[min((_e271 + 1i), 4i)];
let _e280 = (*k);
return mix(_e274, _e279, vec3(fract(_e280)));
}
fn bandTint_f(x_1: ptr<function, f32>) -> vec3<f32> {
var phi_3920_: vec3<f32>;
var phi_3921_: vec3<f32>;
let _e267 = (*x_1);
(*x_1) = (clamp(_e267, 0f, 1f) * 3f);
let _e270 = (*x_1);
if (_e270 < 1f) {
let _e272 = (*x_1);
phi_3921_ = mix(vec3<f32>(0.16f, 0.8f, 0.86f), vec3<f32>(0.52f, 0.36f, 1f), vec3(_e272));
} else {
let _e275 = (*x_1);
if (_e275 < 2f) {
let _e277 = (*x_1);
phi_3920_ = mix(vec3<f32>(0.52f, 0.36f, 1f), vec3<f32>(1f, 0.36f, 0.56f), vec3((_e277 - 1f)));
} else {
let _e281 = (*x_1);
phi_3920_ = mix(vec3<f32>(1f, 0.36f, 0.56f), vec3<f32>(1f, 0.72f, 0.26f), vec3((_e281 - 2f)));
}
let _e286 = phi_3920_;
phi_3921_ = _e286;
}
let _e288 = phi_3921_;
return _e288;
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e267 = (*x_2);
let _e269 = (clamp(_e267, 0f, 1f) * 15f);
let _e271 = i32(floor(_e269));
let _e274 = given.uBands[_e271];
let _e279 = given.uBands[min((_e271 + 1i), 15i)];
return mix(_e274, _e279, fract(_e269));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e267 = (*n);
return fract((sin((_e267 * 127.1f)) * 43758.547f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e269 = (*p_2);
param_6 = _e269;
let _e270 = hash21_f((&param_6));
let _e271 = (*p_2);
param_7 = ((_e271 + vec2(_e270)) + vec2<f32>(17.3f, 17.3f));
let _e275 = hash21_f((&param_7));
return vec2<f32>(_e270, _e275);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e272 = (*p_3);
let _e273 = floor(_e272);
let _e274 = (*p_3);
let _e275 = fract(_e274);
f = ((_e275 * _e275) * (vec2<f32>(3f, 3f) - (_e275 * 2f)));
param_8 = _e273;
let _e280 = hash21_f((&param_8));
param_9 = (_e273 + vec2<f32>(1f, 0f));
let _e282 = hash21_f((&param_9));
let _e284 = f[0u];
param_10 = (_e273 + vec2<f32>(0f, 1f));
let _e287 = hash21_f((&param_10));
param_11 = (_e273 + vec2<f32>(1f, 1f));
let _e289 = hash21_f((&param_11));
let _e290 = f[0u];
let _e293 = f[1u];
return mix(mix(_e280, _e282, _e284), mix(_e287, _e289, _e290), _e293);
}
fn bcGround_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var phi_3923_: vec3<f32>;
var phi_3922_: vec3<f32>;
let _e273 = given.uOwn[3i];
phi_3923_ = vec3<f32>(0f, 0f, 0f);
if (_e273 > 0f) {
let _e275 = (*p_4);
let _e276 = (_e275 - vec2<f32>(-0.45f, 0.2f));
let _e278 = (*p_4)[0u];
let _e281 = (*p_4)[1u];
param_12 = vec2<f32>((_e278 * 160f), (_e281 * 7f));
let _e284 = noise_f((&param_12));
let _e287 = (*p_4)[0u];
let _e289 = (*p_4)[1u];
param_13 = vec2<f32>((_e287 * 7f), (_e289 * 2f));
let _e292 = noise_f((&param_13));
let _e297 = given.uKind[1i];
let _e303 = dot(_e276, _e276);
let _e311 = given.uLevel;
phi_3923_ = ((((mix(vec3<f32>(1.05f, 1f, 0.92f), ((_e297 * _e297) * 1.5f), vec3<f32>(0.65f, 0.65f, 0.65f)) * _e273) * ((0.965f + (0.035f * _e284)) + (0.03f * _e292))) * (0.62f + (0.75f * exp((_e303 * -1.1f))))) * (0.95f + (0.12f * _e311)));
}
let _e316 = phi_3923_;
phi_3922_ = _e316;
if (_e273 < 0f) {
let _e319 = (*p_4)[1u];
let _e320 = (_e319 + 0.5f);
let _e322 = (*p_4)[0u];
let _e325 = given.uTime;
let _e328 = (*p_4)[1u];
param_14 = vec2<f32>(((_e322 * 1.6f) + (_e325 * 0.01f)), (_e328 * 5f));
let _e331 = noise_f((&param_14));
let _e333 = (*p_4)[0u];
let _e337 = (*p_4)[1u];
param_15 = vec2<f32>(((_e333 * 4f) - (_e325 * 0.013f)), (_e337 * 11f));
let _e340 = noise_f((&param_15));
let _e345 = given.uKind[1i];
let _e349 = given.uKind[0i];
let _e350 = (_e349 * _e349);
let _e352 = given.uLevel;
let _e367 = (*p_4);
let _e369 = ((_e367 - vec2<f32>(0.25f, -0.3f)) * vec2<f32>(0.8f, 1.3f));
let _e372 = given.uKind[3i];
let _e375 = dot(_e369, _e369);
phi_3922_ = ((mix(mix(((_e345 * _e345) * (0.75f + (0.3f * _e352))), (_e350 * 0.35f), vec3(smoothstep(0.05f, 0.75f, (_e320 + (0.22f * (((_e331 * 0.6f) + (0.4f * _e340)) - 0.5f)))))), (_e350 * 0.07f), vec3(smoothstep(0.5f, 1.15f, _e320))) + ((((_e372 * _e372) * 0.55f) * exp((_e375 * -7f))) * (0.7f + (0.5f * _e352)))) * -(_e273));
}
let _e387 = phi_3922_;
return _e387;
}
fn bcLake_f(p_5: ptr<function, vec2<f32>>, under_1: ptr<function, vec3<f32>>, lake: ptr<function, f32>) -> vec3<f32> {
var param_16: vec2<f32>;
var h_1: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var v: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var phi_3929_: vec3<f32>;
var phi_3928_: f32;
var phi_3926_: i32;
var local: f32;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
let _e278 = (*lake);
let _e281 = (*p_5)[1u];
if (_e281 > -0.054f) {
let _e283 = (*under_1);
return _e283;
}
let _e284 = (*p_5)[1u];
let _e288 = (mix(1.4f, 0.36f, _e278) / max((-0.030000001f - _e284), 0.02f));
let _e292 = exp(((0.8f - _e288) * 0.32f));
let _e294 = (*p_5)[0u];
let _e297 = given.uTime;
let _e303 = given.uTravel;
let _e308 = (*p_5)[0u];
let _e309 = (*p_5)[1u];
param_16 = vec2<f32>(_e308, (-0.1f - _e309));
let _e312 = bcGround_f((&param_16));
let _e316 = given.uKind[0i];
phi_3929_ = vec3<f32>(0f, 0f, 0f);
phi_3928_ = 0f;
phi_3926_ = 0i;
loop {
let _e321 = phi_3929_;
let _e323 = phi_3928_;
let _e325 = phi_3926_;
local = _e323;
local_1 = _e321;
if (_e325 < 3i) {
let _e327 = f32(_e325);
let _e334 = ((vec2<f32>((((_e294 * _e288) + (0.4f * sin((_e297 * 0.07f)))) + (_e303 * 0.035f)), (_e288 * 1.6f)) / vec2((0.62f + (0.2f * _e327)))) + vec2((_e327 * 7.3f)));
let _e335 = floor(_e334);
param_17 = (_e335 + vec2((13f * _e327)));
let _e339 = hash22_f((&param_17));
h_1 = _e339;
let _e341 = h_1[0u];
let _e346 = h_1[1u];
let _e348 = fract(((_e297 * (0.16f + (0.1f * _e341))) + _e346));
let _e351 = (_e335 + vec2((3.7f * _e327)));
param_18 = _e351;
let _e352 = hash21_f((&param_18));
param_19 = _e352;
let _e353 = band_f((&param_19));
let _e358 = (((_e334 - _e335) - vec2<f32>(0.5f, 0.5f)) - ((_e339 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
v = _e358;
let _e359 = length(_e358);
let _e365 = (((_e359 - (0.3f * _e348)) * 26f) / (1f + (2f * _e348)));
let _e370 = (1f - _e348);
let _e377 = ((((exp(((-(_e365) * _e365) * 0.6f)) * _e370) * _e370) * smoothstep(0f, 0.06f, _e348)) * (0.25f + (1.1f * _e353)));
let _e379 = v[1u];
param_20 = _e351;
let _e386 = hash21_f((&param_20));
param_21 = (_e386 * 4f);
let _e388 = kindColour_f((&param_21));
local_2 = (_e321 + (_e388 * _e377));
local_3 = (_e323 + (_e377 * (0.55f + ((0.45f * _e379) / max(_e359, 0.001f)))));
continue;
} else {
break;
}
continuing {
let _e443 = local_2;
phi_3929_ = _e443;
let _e446 = local_3;
phi_3928_ = _e446;
phi_3926_ = (_e325 + 1i);
}
}
let _e393 = given.uHits;
let _e394 = (*p_5)[0u];
let _e396 = (*p_5)[1u];
let _e410 = local;
let _e415 = given.uOwn[3i];
param_22 = _e415;
let _e416 = bcUp_f((&param_22));
let _e421 = local_1;
let _e427 = given.uKind[4i];
let _e431 = (*under_1);
let _e432 = (*p_5)[1u];
let _e435 = (*lake);
return mix(_e431, (((((_e312 * 0.75f) + ((_e316 * _e316) * 0.035f)) * (1f + (((0.8f * _e410) * _e292) * _e416))) + ((_e421 * _e292) * 0.55f)) + ((_e427 * (_e393 * exp(-(pow(((length(vec2<f32>((_e394 - 0.1f), ((_e396 + 0.25f) * 2.6f))) - (0.75f * (1f - _e393))) * 9f), 2f))))) * 0.5f)), vec3((smoothstep(0f, 0.05f, (-0.05f - _e432)) * min(1f, (4f * _e435)))));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: vec3<f32>;
var param_34: f32;
var param_35: f32;
var w: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
var o_3: vec2<f32>;
var pc: vec4<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var pc_1: vec4<f32>;
var param_53: vec2<f32>;
var o_4: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec3<f32>;
var phi_3932_: vec3<f32>;
var phi_3930_: f32;
var phi_3933_: vec3<f32>;
var phi_3934_: vec3<f32>;
var phi_3936_: vec3<f32>;
var phi_3935_: i32;
var phi_3939_: f32;
var phi_3972_: f32;
var phi_3940_: f32;
var phi_3942_: f32;
var phi_3946_: f32;
var phi_3951_: f32;
var phi_3963_: vec3<f32>;
var phi_3988_: f32;
var phi_3987_: f32;
var phi_4125_: f32;
var phi_4131_: f32;
var phi_4241_: f32;
var phi_4216_: vec3<f32>;
var phi_4174_: f32;
var phi_4168_: vec3<f32>;
var phi_4141_: f32;
var phi_4132_: i32;
var phi_4265_: f32;
var phi_4273_: f32;
var phi_4271_: f32;
var phi_4284_: vec3<f32>;
var phi_4290_: f32;
var phi_4289_: vec3<f32>;
var phi_4292_: f32;
var phi_4339_: f32;
var phi_4295_: vec3<f32>;
var phi_4374_: vec3<f32>;
var phi_4308_: vec3<f32>;
var phi_4322_: vec3<f32>;
var phi_4533_: f32;
var phi_4529_: vec3<f32>;
var phi_4515_: f32;
var phi_4379_: vec3<f32>;
var phi_4511_: vec3<f32>;
var phi_4530_: f32;
var phi_4526_: vec3<f32>;
var phi_4512_: f32;
var phi_4510_: vec3<f32>;
var phi_4492_: f32;
var phi_3953_: f32;
var phi_3954_: f32;
var phi_4163_: f32;
var phi_3976_: vec3<f32>;
var phi_4017_: vec3<f32>;
var phi_4007_: f32;
var phi_3991_: f32;
var phi_3994_: f32;
var phi_3997_: f32;
var phi_2857_: bool;
var phi_4026_: f32;
var phi_3998_: f32;
var phi_4085_: f32;
var phi_4018_: vec3<f32>;
var phi_4100_: vec3<f32>;
var phi_4088_: f32;
var phi_4077_: vec3<f32>;
var phi_4091_: vec3<f32>;
var phi_4246_: f32;
var phi_4221_: vec3<f32>;
var phi_4179_: f32;
var phi_4240_: f32;
var phi_4215_: vec3<f32>;
var phi_4173_: f32;
var phi_4167_: vec3<f32>;
var phi_4146_: f32;
var phi_4140_: f32;
var phi_4238_: vec3<f32>;
var phi_4485_: vec3<f32>;
var phi_4484_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
let _e317 = given.uOwn[0i];
let _e321 = given.uOwn[1i];
let _e326 = given.uOwn[2i];
let _e327 = abs(_e326);
let _e331 = given.uOwn[3i];
let _e332 = abs(_e331);
let _e336 = given.uOwn[4i];
let _e337 = abs(_e336);
let _e341 = given.uOwn[5i];
let _e346 = given.uOwn[6i];
let _e351 = given.uOwn[7i];
let _e355 = min(1f, (2f * (((((((abs(_e317) + abs(_e321)) + _e327) + _e332) + _e337) + abs(_e341)) + abs(_e346)) + abs(_e351))));
let _e359 = exp2((_e317 * select(1.25f, 0.9f, (_e317 > 0f))));
let _e360 = max(_e332, _e337);
param_23 = -(_e351);
let _e362 = bcUp_f((&param_23));
param_24 = _e351;
let _e363 = bcUp_f((&param_24));
param_25 = -(_e336);
let _e365 = bcUp_f((&param_25));
param_26 = _e321;
let _e366 = bcUp_f((&param_26));
let _e369 = -(_e321);
param_27 = _e369;
let _e370 = bcUp_f((&param_27));
let _e372 = ((1f + (2.3f * _e366)) + (0.3f * _e370));
param_28 = _e321;
let _e373 = bcUp_f((&param_28));
param_29 = _e369;
let _e376 = bcUp_f((&param_29));
let _e378 = ((1f - (0.42f * _e373)) - (0.1f * _e376));
let _e380 = given.uVar;
let _e381 = (_e380 > 0.5f);
let _e383 = given.uHits;
let _e385 = clamp((_e383 * 1.3f), 0f, 1f);
let _e386 = (_e331 != 0f);
phi_3932_ = vec3<f32>(0f, 0f, 0f);
if _e386 {
let _e387 = (*p_6);
param_30 = _e387;
let _e388 = bcGround_f((&param_30));
phi_3932_ = _e388;
}
let _e390 = phi_3932_;
if _e381 {
param_31 = -(_e326);
let _e392 = bcUp_f((&param_31));
phi_3930_ = _e392;
} else {
phi_3930_ = 0f;
}
let _e394 = phi_3930_;
let _e395 = (_e394 > 0f);
phi_3933_ = _e390;
if _e395 {
let _e396 = (*p_6);
param_32 = _e396;
param_33 = _e390;
param_34 = _e394;
let _e397 = bcLake_f((&param_32), (&param_33), (&param_34));
phi_3933_ = _e397;
}
let _e399 = phi_3933_;
phi_3934_ = _e399;
if _e386 {
let _e400 = (*p_6);
let _e406 = ((length((_e400 - vec2<f32>(0.08f, 0.03f))) - 0.1f) - (0.75f * (1f - _e385)));
let _e411 = (_e385 * exp(((_e406 * -5f) * (_e406 * 5f))));
let _e415 = given.uKind[4i];
let _e416 = (_e415 * _e415);
param_35 = -(_e331);
let _e425 = bcUp_f((&param_35));
phi_3934_ = mix((_e399 * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e416) * (0.5f * _e411)))), (_e399 + ((_e416 * 0.45f) * _e411)), vec3(_e425));
}
let _e429 = phi_3934_;
if (_e346 > 0f) {
let _e432 = (*p_6)[1u];
let _e435 = given.uTime;
let _e441 = (*p_6)[1u];
let _e450 = (*p_6)[0u];
(*p_6)[0u] = (_e450 - (_e346 * (((0.56f - _e432) * (0.42f + (0.06f * sin((_e435 * 0.23f))))) + (0.035f * sin(((_e441 * 5f) + (_e435 * 0.6f)))))));
}
let _e452 = (_e346 < 0f);
if _e452 {
let _e456 = (*p_6)[1u];
let _e459 = (*p_6)[1u];
let _e462 = (*p_6)[0u];
let _e466 = given.uTime;
let _e471 = (*p_6)[1u];
let _e479 = (*p_6)[0u];
(*p_6)[0u] = (_e479 - (((_e346 * select(1f, 0.4f, _e381)) * (0.56f - _e456)) * ((0.07f * sin((((_e459 * 6f) + (_e462 * 1.5f)) + (_e466 * 0.33f)))) + (0.04f * sin(((_e471 * 11f) - (_e466 * 0.21f)))))));
}
let _e482 = log(max(_e385, 0.03f));
let _e485 = (0.15f + (_e482 * -0.75f));
let _e488 = given.uRes[1u];
let _e491 = given.uTime;
let _e496 = given.uTravel;
let _e498 = ((0.4f * sin((_e491 * 0.07f))) + (_e496 * 0.035f));
let _e501 = (0.03f * sin((_e491 * 0.11f)));
let _e503 = given.uCue;
let _e505 = ((1f - _e503) * 1.2f);
phi_3936_ = _e429;
phi_3935_ = 0i;
loop {
let _e507 = phi_3936_;
let _e509 = phi_3935_;
local_4 = _e507;
if (_e509 < 4i) {
let _e511 = f32(_e509);
let _e514 = (_e509 == 3i);
let _e516 = ((2.7f - (_e511 * 0.6f)) + select(0f, 0.15f, _e514));
let _e517 = (_e341 > 0f);
phi_3972_ = 1f;
phi_3940_ = _e516;
if _e517 {
phi_3939_ = 1f;
if (_e509 < 3i) {
phi_3939_ = (1f - _e341);
}
let _e522 = phi_3939_;
if (_e522 < 0.004f) {
phi_4484_ = _e507;
continue;
}
phi_3972_ = _e522;
phi_3940_ = mix(_e516, 1.2f, _e341);
}
let _e525 = phi_3972_;
let _e527 = phi_3940_;
phi_3942_ = _e527;
if (_e341 < 0f) {
phi_3942_ = (1f + ((_e527 - 1f) * (1f - (1.9f * _e341))));
}
let _e535 = phi_3942_;
let _e537 = (1f - _e535);
let _e539 = exp((_e537 * 0.55f));
if _e514 {
phi_3946_ = 0.5f;
} else {
phi_3946_ = select(0f, 0.1f, (_e509 == 0i));
}
let _e543 = phi_3946_;
phi_3951_ = _e543;
if _e517 {
phi_3951_ = (_e543 * (1f - _e341));
}
let _e547 = phi_3951_;
let _e548 = (_e511 * 3.71f);
let _e550 = (*p_6)[0u];
let _e555 = (*p_6)[1u];
w = vec2<f32>((((_e550 * _e535) + _e498) + _e548), ((_e555 * _e535) + _e501));
let _e559 = (0.2f / _e359);
let _e561 = w[0u];
let _e563 = floor((_e561 / _e559));
param_36 = (_e563 + (_e511 * 57f));
let _e566 = hash11_f((&param_36));
param_37 = (((_e563 * 1.37f) + (_e511 * 91f)) + 3f);
let _e571 = hash11_f((&param_37));
let _e579 = abs(((fract(((_e563 + (_e511 * 4f)) / (26f * _e359))) * 2f) - 1f));
param_38 = _e579;
let _e580 = band_f((&param_38));
let _e582 = given.uEnergy;
let _e585 = (_e580 * (0.3f + (0.7f * _e582)));
param_39 = _e579;
let _e586 = bandTint_f((&param_39));
let _e587 = (_e355 > 0f);
phi_3963_ = _e586;
if _e587 {
param_40 = (_e579 * 4f);
let _e589 = kindColour_f((&param_40));
phi_3963_ = mix(_e586, ((_e589 * _e589) * 1.25f), vec3(_e355));
}
let _e595 = phi_3963_;
let _e596 = (0.56f * _e535);
let _e598 = (0.034f / _e359);
let _e599 = ((1f / _e488) * _e535);
let _e600 = (0.042f / _e359);
let _e602 = ((_e563 + 0.5f) * _e559);
let _e605 = max(_e547, ((_e599 / _e598) * 1.2f));
let _e608 = (1f / (1f + (_e547 * 2.5f)));
let _e611 = (((_e602 - _e498) - _e548) / _e535);
phi_3988_ = 1f;
if (_e326 > 0f) {
phi_3988_ = mix(1f, ((smoothstep(0.02f, 0.75f, abs(_e611)) * 1.15f) + 0.1f), _e326);
}
let _e619 = phi_3988_;
phi_3987_ = _e619;
if ((_e326 < 0f) && !(_e381)) {
phi_3987_ = mix(1f, ((1.25f * exp(((-(_e611) * _e611) * 5f))) + 0.02f), -(_e326));
}
let _e632 = phi_3987_;
if (_e380 < 0.5f) {
let _e634 = (0.62f * _e566);
let _e636 = ((0.5f + _e634) * _e535);
phi_4125_ = _e636;
if (_e326 != 0f) {
phi_4125_ = (_e636 * (_e632 * mix(1f, (1f / (0.6f + _e634)), (0.7f * _e327))));
}
let _e645 = phi_4125_;
let _e646 = (_e362 > 0f);
phi_4131_ = _e645;
if _e646 {
phi_4131_ = mix(_e645, (1.15f * _e535), _e362);
}
let _e650 = phi_4131_;
let _e651 = ((0.082f / _e359) * _e372);
let _e653 = floor((_e650 / _e651));
if (_e587 && (_e653 < 0.5f)) {
phi_4484_ = _e507;
continue;
}
let _e657 = w[1u];
let _e659 = ((_e596 - _e657) / _e651);
let _e664 = (*p_6)[0u];
let _e669 = pow((_e664 - ((1.6f * (1f - _e385)) - 0.8f)), 2f);
let _e675 = ((_e585 * _e653) * 1.25f);
let _e676 = w[0u];
let _e679 = (1f + _e605);
if (abs((_e676 - _e602)) > (_e600 + (_e598 * ((1.3f * _e679) + 1.3f)))) {
phi_4484_ = _e507;
continue;
}
phi_4241_ = 0f;
phi_4216_ = vec3<f32>(0f, 0f, 0f);
phi_4174_ = 0f;
phi_4168_ = vec3<f32>(0f, 0f, 0f);
phi_4141_ = 0f;
phi_4132_ = 0i;
loop {
let _e686 = phi_4241_;
let _e688 = phi_4216_;
let _e690 = phi_4174_;
let _e692 = phi_4168_;
let _e694 = phi_4141_;
let _e696 = phi_4132_;
local_5 = _e686;
local_6 = _e688;
local_7 = _e690;
local_8 = _e692;
local_9 = _e694;
if (_e696 < 2i) {
let _e698 = (_e696 == 0i);
let _e700 = (floor(_e659) + select(select(-1f, 1f, (fract(_e659) > 0.5f)), 0f, _e698));
if ((_e700 > _e653) || (_e700 < 0f)) {
phi_4530_ = _e686;
phi_4526_ = _e688;
phi_4512_ = _e690;
phi_4510_ = _e692;
phi_4492_ = _e694;
continue;
}
let _e704 = (_e363 > 0f);
if _e704 {
param_41 = vec2<f32>(((_e700 * 1.7f) + 3f), ((_e563 * 0.31f) + (_e511 * 17f)));
let _e711 = hash21_f((&param_41));
phi_4265_ = _e711;
} else {
phi_4265_ = 0.5f;
}
let _e713 = phi_4265_;
phi_4273_ = 1f;
if _e704 {
if (fract((_e713 * 37.7f)) < (0.3f * _e363)) {
phi_4530_ = _e686;
phi_4526_ = _e688;
phi_4512_ = _e690;
phi_4510_ = _e692;
phi_4492_ = _e694;
continue;
}
phi_4273_ = mix(1f, (0.35f + (1.05f * _e713)), _e363);
}
let _e722 = phi_4273_;
let _e725 = (_e596 - ((_e700 + 0.5f) * _e651));
let _e727 = ((_e596 - _e725) / _e535);
let _e729 = given.uLow;
let _e743 = ((((0.02f + (0.03f * _e729)) + (0.06f * (_e385 * exp((_e669 * -7f))))) * _e727) * sin((((_e491 * (0.6f + (0.4f * _e571))) + (_e571 * 6.2831855f)) + (_e727 * 2.2f))));
phi_4271_ = (_e602 + clamp(_e743, -0.042f, 0.042f));
if _e587 {
phi_4271_ = ((_e602 + clamp(_e743, (-0.042f / _e359), _e600)) + (((_e363 * 0.6f) * _e598) * (fract((_e713 * 91.3f)) - 0.5f)));
}
let _e757 = phi_4271_;
let _e760 = w[0u];
let _e762 = w[1u];
o_3 = (vec2<f32>((_e760 - _e757), (_e762 - _e725)) / vec2((_e598 * select(1f, 1.3f, (_e700 == _e653)))));
if _e587 {
let _e770 = o_3;
o_3 = (_e770 / (vec2<f32>(_e378, _e372) * _e722));
}
let _e775 = (_e675 - _e700);
let _e783 = ((smoothstep((_e675 + 0.5f), (_e675 - 0.5f), _e700) * (0.25f + (0.75f * exp((_e775 * -0.3f))))) * smoothstep(0.03f, 0.12f, _e585));
phi_4290_ = _e783;
phi_4289_ = _e595;
if _e646 {
param_42 = vec2<f32>((((((_e757 - _e498) - _e548) / _e535) * 0.56179774f) + 0.5f), (0.5f - ((_e725 - _e501) / _e535)));
let _e793 = piece_f((&param_42));
pc = _e793;
let _e795 = pc[3u];
let _e798 = pc[3u];
if (_e798 > 0.004f) {
let _e800 = _e793.xyz;
let _e802 = pc[3u];
let _e803 = pc[3u];
phi_4284_ = (((_e800 * _e800) / vec3((_e802 * _e803))) * 1.25f);
} else {
let _e810 = given.uKind[1i];
phi_4284_ = ((_e810 * _e810) * (0.6f + (0.6f * _e566)));
}
let _e816 = phi_4284_;
phi_4290_ = mix(_e783, (1.25f * _e795), _e362);
phi_4289_ = mix(_e595, _e816, vec3(_e362));
}
let _e820 = phi_4290_;
let _e822 = phi_4289_;
let _e828 = (_e503 * exp(-(pow(((_e727 - _e505) * 14f), 2f))));
let _e843 = given.uKind[4i];
let _e845 = ((_e385 * exp(-(pow(((length((vec3<f32>(((_e757 - _e498) - _e548), (_e725 - _e501), _e535) - vec3<f32>(0.15f, 0.05f, 1.8f))) - _e485) * 4.5f), 2f)))) * 1.2f);
let _e851 = mix(mix(_e822, (_e843 * 1.4f), vec3(clamp(_e845, 0f, 1f))), vec3<f32>(1f, 0.9f, 0.7f), vec3(clamp(_e828, 0f, 1f)));
let _e854 = (_e820 + (_e845 + (_e828 * 0.9f)));
let _e855 = o_3;
let _e856 = length(_e855);
phi_4292_ = _e856;
if (_e321 != 0f) {
let _e858 = o_3;
param_43 = _e858;
let _e859 = bcEdge_f((&param_43));
let _e862 = o_3;
o_3 = (_e862 * (_e859 / max(_e856, 0.0001f)));
phi_4292_ = _e859;
}
let _e865 = phi_4292_;
let _e868 = (smoothstep(_e679, (1f - _e605), _e865) * _e608);
let _e869 = (_e365 > 0f);
phi_4339_ = _e868;
if _e869 {
phi_4339_ = (_e868 * (1f - ((_e365 * smoothstep((0.78f + _e605), (0.78f - _e605), _e865)) * 0.94f)));
}
let _e878 = phi_4339_;
let _e879 = o_3;
let _e880 = vec2(_e679);
param_44 = (_e879 / _e880);
param_45 = _e854;
param_46 = _e851;
let _e882 = bead_f((&param_44), (&param_45), (&param_46));
let _e883 = (_e321 < 0f);
phi_4295_ = _e882;
if _e883 {
let _e885 = o_3[1u];
let _e887 = o_3[0u];
let _e893 = o_3[0u];
phi_4295_ = (_e882 * mix(1f, ((0.55f + (0.55f * step(0f, (_e885 - (_e887 * 0.2f))))) + (0.35f * step(_e893, 0f))), _e369));
}
let _e900 = phi_4295_;
phi_4374_ = _e900;
if _e869 {
let _e904 = o_3[0u];
let _e908 = o_3[1u];
phi_4374_ = mix(_e900, ((_e851 * (0.07f + _e854)) * (0.5f + (0.8f * clamp(((0.5f - (0.4f * _e904)) + (0.5f * _e908)), 0f, 1f)))), vec3(_e365));
}
let _e918 = phi_4374_;
phi_4533_ = _e686;
phi_4529_ = _e688;
phi_4515_ = _e690;
if (_e360 > 0f) {
let _e920 = o_3;
param_47 = (_e920 / _e880);
param_48 = _e854;
param_49 = _e851;
param_50 = _e507;
let _e922 = bcBody_f((&param_47), (&param_48), (&param_49), (&param_50));
phi_4308_ = _e922;
if _e883 {
let _e924 = o_3[1u];
let _e926 = o_3[0u];
let _e932 = o_3[0u];
phi_4308_ = (_e922 * mix(1f, ((0.62f + (0.4f * step(0f, (_e924 - (_e926 * 0.2f))))) + (0.3f * step(_e932, 0f))), _e369));
}
let _e939 = phi_4308_;
phi_4322_ = _e939;
if _e869 {
param_51 = _e331;
let _e946 = bcUp_f((&param_51));
phi_4322_ = mix(_e939, (mix(vec3<f32>(0.03f, 0.03f, 0.03f), (vec3<f32>(0.02f, 0.02f, 0.02f) + (_e851 * 0.6f)), vec3(clamp((_e854 * 1.5f), 0f, 1f))) + ((_e851 * (1f - _e946)) * (0.1f + _e854))), vec3(_e365));
}
let _e955 = phi_4322_;
let _e962 = max((_e865 - 0.8f), 0f);
let _e967 = o_3[0u];
let _e971 = o_3[1u];
phi_4533_ = max(_e686, _e878);
phi_4529_ = mix(_e688, _e955, vec3(select(1f, _e878, (_e686 > 0f))));
phi_4515_ = max(_e690, (exp((_e962 * -2.2f)) * (0.5f + (0.5f * clamp(((0.5f + (_e967 * 0.3f)) - (_e971 * 0.4f)), 0f, 1f)))));
}
let _e980 = phi_4533_;
let _e982 = phi_4529_;
let _e984 = phi_4515_;
phi_4379_ = _e918;
if (_e547 > 0.3f) {
phi_4379_ = mix(_e918, (_e851 * (0.006f + (_e854 * 0.8f))), vec3<f32>(0.65f, 0.65f, 0.65f));
}
let _e991 = phi_4379_;
let _e996 = max((_e865 - 1f), 0f);
let _e1001 = (1f - _e878);
let _e1008 = (_e692 + ((_e991 * _e878) + ((((((_e851 * _e854) * 0.22f) * exp((_e996 * -3.2f))) * _e1001) * _e608) * (1f - (0.8f * _e327)))));
phi_4511_ = _e1008;
if _e698 {
let _e1013 = w[0u];
phi_4511_ = (_e1008 + ((((_e851 * smoothstep(((_e599 * 1.2f) + (0.002f / _e359)), 0f, abs((_e1013 - _e757)))) * step(_e700, (_e653 - 0.5f))) * (0.012f + (0.05f * _e854))) * _e1001));
}
let _e1027 = phi_4511_;
phi_4530_ = _e980;
phi_4526_ = _e982;
phi_4512_ = _e984;
phi_4510_ = _e1027;
phi_4492_ = max(_e694, _e878);
continue;
} else {
break;
}
continuing {
let _e1029 = phi_4530_;
let _e1031 = phi_4526_;
let _e1033 = phi_4512_;
let _e1035 = phi_4510_;
let _e1037 = phi_4492_;
phi_4241_ = _e1029;
phi_4216_ = _e1031;
phi_4174_ = _e1033;
phi_4168_ = _e1035;
phi_4141_ = _e1037;
phi_4132_ = (_e696 + 1i);
}
}
let _e1563 = local_5;
phi_4240_ = _e1563;
let _e1566 = local_6;
phi_4215_ = _e1566;
let _e1569 = local_7;
phi_4173_ = _e1569;
let _e1572 = local_8;
phi_4167_ = _e1572;
phi_4146_ = _e525;
let _e1576 = local_9;
phi_4140_ = _e1576;
} else {
let _e1044 = (((_e496 * (0.5f + (0.5f * _e566))) * 0.8f) + (_e491 * 0.1f));
phi_3953_ = _e1044;
if _e452 {
phi_3953_ = (_e1044 * (1f + (1.7f * _e346)));
}
let _e1049 = phi_3953_;
let _e1051 = (0.5f + (0.45f * _e571));
phi_3954_ = _e1051;
if (_e317 != 0f) {
phi_3954_ = (_e1051 / sqrt(_e359));
}
let _e1056 = phi_3954_;
let _e1058 = w[1u];
let _e1062 = (((_e1058 + _e1049) / _e1056) + (_e571 * 7f));
let _e1063 = floor(_e1062);
let _e1065 = ((_e1062 - _e1063) * _e1056);
param_52 = (((_e1063 * 3.1f) + (_e563 * 0.77f)) + (_e511 * 13f));
let _e1071 = hash11_f((&param_52));
let _e1072 = (_e1071 - 0.5f);
let _e1075 = (_e602 + ((_e1072 * 0.09f) / _e359));
let _e1076 = w[0u];
if (abs((_e1076 - _e1075)) > (_e598 * (2.3f + _e605))) {
phi_4484_ = _e507;
continue;
}
let _e1082 = w[1u];
let _e1084 = ((_e1082 - _e1065) + _e598);
let _e1086 = ((_e1075 - _e498) - _e548);
let _e1087 = (_e1084 - _e501);
let _e1096 = (_e385 * exp(-(pow(((length((vec3<f32>(_e1086, _e1087, _e535) - vec3<f32>(0.15f, 0.05f, 1.8f))) - _e485) * 4.5f), 2f))));
let _e1104 = (_e503 * exp(-(pow(((((_e596 - _e1084) / _e535) - _e505) * 10f), 2f))));
let _e1107 = given.uKind[4i];
let _e1115 = mix(mix(_e595, (_e1107 * 1.4f), vec3(clamp((_e1096 * 1.2f), 0f, 1f))), vec3<f32>(1f, 0.9f, 0.7f), vec3(clamp(_e1104, 0f, 1f)));
let _e1117 = (_e585 * smoothstep(0.03f, 0.12f, _e585));
let _e1122 = (((0.05f + (1.2f * _e1117)) + (_e1096 * 1.3f)) + _e1104);
let _e1132 = min((((0.05f + (0.75f * _e1117)) + (0.3f * _e1096)) * (0.6f + (0.6f * _e1071))), (_e1056 - (0.08500001f / _e359)));
phi_4163_ = _e525;
if _e395 {
let _e1134 = w[1u];
let _e1141 = (_e525 * smoothstep(0f, (0.045f * _e535), (((_e1134 - _e501) + mix(1.4f, 0.36f, _e394)) - (0.06f * _e1072))));
if (_e1141 < 0.004f) {
phi_4484_ = _e507;
continue;
}
phi_4163_ = _e1141;
}
let _e1144 = phi_4163_;
let _e1145 = min(_e605, 0.3f);
phi_4017_ = _e1115;
phi_4007_ = _e1122;
if (_e362 > 0f) {
param_53 = vec2<f32>((((_e1086 / _e535) * 0.56179774f) + 0.5f), (0.5f - (_e1087 / _e535)));
let _e1153 = piece_f((&param_53));
pc_1 = _e1153;
let _e1155 = pc_1[3u];
let _e1161 = pc_1[3u];
if (_e1161 > 0.004f) {
let _e1163 = _e1153.xyz;
let _e1165 = pc_1[3u];
let _e1166 = pc_1[3u];
phi_3976_ = (((_e1163 * _e1163) / vec3((_e1165 * _e1166))) * 1.25f);
} else {
let _e1173 = given.uKind[1i];
phi_3976_ = ((_e1173 * _e1173) * (0.6f + (0.6f * _e566)));
}
let _e1179 = phi_3976_;
phi_4017_ = mix(_e1115, _e1179, vec3((_e362 * (1f - clamp((_e1096 + _e1104), 0f, 1f)))));
phi_4007_ = mix(_e1122, (((0.04f + (1.25f * _e1155)) + _e1104) + _e1096), _e362);
}
let _e1187 = phi_4017_;
let _e1189 = phi_4007_;
let _e1190 = (_e363 > 0f);
phi_3991_ = 1f;
if _e1190 {
let _e1192 = fract((_e1071 * 37.7f));
phi_3991_ = mix(1f, (0.25f + ((1.5f * _e1192) * _e1192)), _e363);
}
let _e1198 = phi_3991_;
phi_3994_ = _e1132;
if _e1190 {
phi_3994_ = (_e1132 * (1f - (0.75f * _e363)));
}
let _e1203 = phi_3994_;
phi_3997_ = _e1198;
if (_e326 != 0f) {
let _e1211 = (_e1198 * smoothstep(0.12f, 0.5f, (_e632 + (0.25f * (fract((_e1071 * 91.3f)) - 0.5f)))));
if (_e1211 < 0.01f) {
phi_4484_ = _e507;
continue;
}
phi_3997_ = _e1211;
}
let _e1214 = phi_3997_;
phi_2857_ = _e1190;
if _e1190 {
phi_2857_ = (fract(((_e1071 * 17.3f) + _e571)) < (0.25f * _e363));
}
let _e1221 = phi_2857_;
if _e1221 {
phi_4484_ = _e507;
continue;
}
phi_4026_ = _e1203;
if _e452 {
phi_4026_ = max((_e1203 * (1f + _e346)), 0.001f);
}
let _e1226 = phi_4026_;
let _e1227 = w[0u];
let _e1231 = (0.028900003f / _e359);
o_4 = (vec2<f32>((_e1227 - _e1075), (_e598 - _e1065)) / vec2(_e1231));
if _e587 {
let _e1234 = w[0u];
o_4 = (vec2<f32>((_e1234 - _e1075), (((_e598 * _e372) * max(_e1214, 1f)) - _e1065)) / ((vec2<f32>(_e378, _e372) * _e1231) * _e1214));
}
let _e1245 = o_4;
let _e1246 = length(_e1245);
phi_3998_ = _e1246;
if (_e321 != 0f) {
let _e1248 = o_4;
param_54 = _e1248;
let _e1249 = bcEdge_f((&param_54));
let _e1252 = o_4;
o_4 = (_e1252 * (_e1249 / max(_e1246, 0.0001f)));
phi_3998_ = _e1249;
}
let _e1255 = phi_3998_;
let _e1256 = (1f + _e1145);
let _e1259 = (smoothstep(_e1256, (1f - _e1145), _e1255) * _e608);
let _e1260 = (_e365 > 0f);
phi_4085_ = _e1259;
if _e1260 {
let _e1261 = (_e1145 * 0.5f);
phi_4085_ = (_e1259 * (1f - ((_e365 * smoothstep((0.8f + _e1261), (0.8f - _e1261), _e1255)) * 0.94f)));
}
let _e1270 = phi_4085_;
let _e1271 = o_4;
let _e1272 = vec2(_e1256);
param_55 = (_e1271 / _e1272);
param_56 = _e1189;
param_57 = _e1187;
let _e1274 = bead_f((&param_55), (&param_56), (&param_57));
let _e1275 = (_e321 < 0f);
phi_4018_ = _e1274;
if _e1275 {
let _e1277 = o_4[1u];
let _e1279 = o_4[0u];
let _e1285 = o_4[0u];
phi_4018_ = (_e1274 * mix(1f, ((0.55f + (0.55f * step(0f, (_e1277 - (_e1279 * 0.2f))))) + (0.35f * step(_e1285, 0f))), _e369));
}
let _e1292 = phi_4018_;
phi_4100_ = _e1292;
if _e1260 {
let _e1296 = o_4[0u];
let _e1300 = o_4[1u];
phi_4100_ = mix(_e1292, ((_e1187 * (0.07f + _e1189)) * (0.5f + (0.8f * clamp(((0.5f - (0.4f * _e1296)) + (0.5f * _e1300)), 0f, 1f)))), vec3(_e365));
}
let _e1310 = phi_4100_;
let _e1316 = ((0.01088f / _e359) * (1f + _e547));
let _e1319 = w[0u];
let _e1327 = ((smoothstep((_e1316 + _e599), (_e1316 - _e599), abs((_e1319 - _e1075))) * step(_e598, _e1065)) * pow((1f - clamp(((_e1065 - _e598) / _e1226), 0f, 1f)), 1.6f));
phi_4088_ = _e1327;
if _e587 {
phi_4088_ = (_e1327 * (((min(_e1214, 1f) * (1f - (_e363 * 0.9f))) * smoothstep(_e598, (0.064600006f / _e359), _e1065)) * _e378));
}
let _e1338 = phi_4088_;
phi_4246_ = 0f;
phi_4221_ = vec3<f32>(0f, 0f, 0f);
phi_4179_ = 0f;
if (_e360 > 0f) {
let _e1340 = o_4;
param_58 = (_e1340 / _e1272);
param_59 = _e1189;
param_60 = _e1187;
param_61 = _e507;
let _e1342 = bcBody_f((&param_58), (&param_59), (&param_60), (&param_61));
phi_4077_ = _e1342;
if _e1275 {
let _e1344 = o_4[1u];
let _e1346 = o_4[0u];
let _e1352 = o_4[0u];
phi_4077_ = (_e1342 * mix(1f, ((0.62f + (0.4f * step(0f, (_e1344 - (_e1346 * 0.2f))))) + (0.3f * step(_e1352, 0f))), _e369));
}
let _e1359 = phi_4077_;
phi_4091_ = _e1359;
if _e1260 {
param_62 = _e331;
let _e1366 = bcUp_f((&param_62));
phi_4091_ = mix(_e1359, (mix(vec3<f32>(0.03f, 0.03f, 0.03f), (vec3<f32>(0.02f, 0.02f, 0.02f) + (_e1187 * 0.6f)), vec3(clamp((_e1189 * 1.5f), 0f, 1f))) + ((_e1187 * (1f - _e1366)) * (0.1f + _e1189))), vec3(_e365));
}
let _e1375 = phi_4091_;
param_63 = _e331;
let _e1385 = bcUp_f((&param_63));
let _e1394 = max((_e1255 - 0.8f), 0f);
phi_4246_ = max(_e1270, (((_e1338 * 0.75f) * clamp(_e1189, 0f, 1f)) * _e608));
phi_4221_ = mix(mix((_e1187 * (0.3f + (0.7f * _e1189))), (_e1187 * _e1189), vec3((1f - _e1385))), _e1375, vec3(clamp((_e1270 * 1.5f), 0f, 1f)));
phi_4179_ = (exp((_e1394 * -2.2f)) * 0.6f);
}
let _e1400 = phi_4246_;
let _e1402 = phi_4221_;
let _e1404 = phi_4179_;
let _e1410 = (1f - _e1270);
let _e1416 = max((_e1255 - 1f), 0f);
phi_4240_ = _e1400;
phi_4215_ = _e1402;
phi_4173_ = _e1404;
phi_4167_ = (((_e1310 * _e1270) + (((((_e1187 * _e1338) * _e1189) * 0.6f) * _e608) * _e1410)) + ((((((_e1187 * _e1189) * 0.25f) * exp((_e1416 * -3.5f))) * _e1410) * _e608) * smoothstep(0f, 0.03f, min(_e1065, (_e1056 - _e1065)))));
phi_4146_ = _e1144;
phi_4140_ = _e1270;
}
let _e1429 = phi_4240_;
let _e1431 = phi_4215_;
let _e1433 = phi_4173_;
let _e1435 = phi_4167_;
let _e1437 = phi_4146_;
let _e1439 = phi_4140_;
if (_e360 > 0f) {
let _e1445 = (_e1435 * _e539);
param_64 = _e331;
let _e1448 = bcUp_f((&param_64));
if (_e331 == 0f) {
phi_4238_ = (_e1431 * _e539);
} else {
phi_4238_ = _e429;
}
let _e1463 = phi_4238_;
phi_4485_ = mix(((_e507 * (1f - ((_e1439 * 0.92f) * _e1437))) + (_e1445 * _e1437)), (mix((_e507 * (1f - (((0.5f * _e1433) * _e1437) * max(_e1448, 0.4f)))), mix(_e1431, _e1463, vec3(((1f - exp((_e537 * (0.4f - (0.08f * _e1448))))) * 0.8f))), vec3((_e1429 * _e1437))) + ((((_e1445 * (1f - _e1429)) * (1f - _e1448)) * 0.8f) * _e1437)), vec3(_e360));
} else {
phi_4485_ = ((_e507 * (1f - ((_e1439 * 0.92f) * _e1437))) + ((_e1435 * _e539) * _e1437));
}
let _e1487 = phi_4485_;
phi_4484_ = _e1487;
continue;
} else {
break;
}
continuing {
let _e1489 = phi_4484_;
phi_3936_ = _e1489;
phi_3935_ = (_e509 + 1i);
}
}
let _e1492 = local_4;
param_65 = (_e1492 * 1.3f);
let _e1494 = screenOf_f((&param_65));
return _e1494;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e267 = (*a);
let _e268 = cos(_e267);
let _e269 = (*a);
let _e270 = sin(_e269);
return mat2x2<f32>(vec2<f32>(_e268, -(_e270)), vec2<f32>(_e270, _e268));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_66: f32;
var phi_4563_: f32;
let _e270 = given.uStand[0u];
param_66 = _e270;
let _e271 = rot_f((&param_66));
let _e272 = (*p_7);
(*p_7) = (_e271 * _e272);
let _e276 = given.uBend[0u];
if (_e276 > 1.5f) {
let _e278 = (6.2831855f / _e276);
let _e279 = (*p_7);
let _e280 = length(_e279);
if (_e280 > 0.00001f) {
let _e283 = (*p_7)[1u];
let _e285 = (*p_7)[0u];
phi_4563_ = atan2(_e283, _e285);
} else {
phi_4563_ = 0f;
}
let _e288 = phi_4563_;
let _e295 = abs(((_e288 - (floor((_e288 / _e278)) * _e278)) - (3.1415927f / _e276)));
(*p_7) = (vec2<f32>(cos(_e295), sin(_e295)) * _e280);
}
let _e302 = given.uBend[1u];
let _e304 = (*p_7);
let _e305 = (*p_7);
let _e310 = (*p_7);
(*p_7) = (_e310 * max(0.2f, (1f + ((0.55f * _e302) * dot(_e304, _e305)))));
let _e314 = given.uBend[2u];
let _e317 = (*p_7)[1u];
let _e320 = given.uTime;
let _e324 = (*p_7)[1u];
let _e332 = (*p_7)[0u];
let _e337 = (*p_7)[0u];
let _e346 = (*p_7);
(*p_7) = (_e346 + (vec2<f32>((sin(((_e317 * 9f) + (_e320 * 0.53f))) + (0.6f * sin(((_e324 * 21f) - (_e320 * 0.71f))))), (sin(((_e332 * 8f) - (_e320 * 0.47f))) + (0.6f * sin(((_e337 * 19f) + (_e320 * 0.67f)))))) * (0.02f * _e314)));
let _e348 = (*p_7);
let _e351 = given.uStand[3u];
let _e355 = given.uStand;
return ((_e348 / vec2(_e351)) + _e355.yz);
}
fn main_1() {
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec3<f32>;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec2<f32>;
var phi_3918_: vec2<f32>;
var phi_3919_: vec3<f32>;
let _e275 = gl_FragCoord_1[0u];
let _e278 = given.uRes[1u];
let _e280 = gl_FragCoord_1[1u];
let _e282 = gl_FragCoord_1;
let _e287 = vec4<f32>(_e275, (_e278 - _e280), _e282.z, _e282.w).xy;
let _e289 = given.uRes;
let _e293 = ((_e287 - (_e289 * 0.5f)) / vec2(_e278));
let _e295 = given.uSize;
let _e298 = (_e293 / vec2((0.5f + _e295)));
let _e300 = given.uWorld;
let _e301 = (_e300 > 0.5f);
phi_3918_ = _e298;
if _e301 {
param_67 = _e298;
let _e302 = worldStand_f((&param_67));
phi_3918_ = _e302;
}
let _e304 = phi_3918_;
param_68 = _e304;
let _e305 = render_f((&param_68));
let _e306 = max(_e305, vec3<f32>(0f, 0f, 0f));
phi_3919_ = _e306;
if _e301 {
param_69 = _e306;
param_70 = _e293;
let _e307 = worldColour_f((&param_69), (&param_70));
phi_3919_ = _e307;
}
let _e309 = phi_3919_;
param_71 = _e309;
let _e311 = given.uHue;
param_72 = _e311;
let _e312 = hueShift_f((&param_71), (&param_72));
param_73 = _e312;
let _e313 = grade_f((&param_73));
let _e315 = given.uTime;
param_74 = (_e287 + vec2((fract(_e315) * 91.7f)));
let _e320 = hash21_f((&param_74));
let _e325 = clamp((_e313 + vec3(((_e320 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e325.x, _e325.y, _e325.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
