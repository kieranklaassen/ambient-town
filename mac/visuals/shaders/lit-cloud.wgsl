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
var<private> nbMany: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e302 = (*p);
(*p) = fract((_e302 * vec2<f32>(105.354f, 406.228f)));
let _e305 = (*p);
let _e306 = (*p);
let _e309 = (*p);
(*p) = (_e309 + vec2(dot(_e305, (_e306 + vec2<f32>(47.04f, 47.04f)))));
let _e313 = (*p)[0u];
let _e315 = (*p)[1u];
return fract((_e313 * _e315));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e302 = (*c);
let _e310 = (*c)[2u];
let _e314 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e302.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e314)) * _e310);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e304 = (*c_1);
let _e309 = (*c_1);
let _e315 = (*c_1)[2u];
let _e317 = (*c_1)[1u];
let _e320 = mix(vec4<f32>(_e304.z, _e304.y, -1f, 0.6666667f), vec4<f32>(_e309.y, _e309.z, 0f, -0.33333334f), vec4(step(_e315, _e317)));
q = _e320;
let _e323 = (*c_1)[0u];
let _e328 = (*c_1)[0u];
let _e333 = q[0u];
let _e334 = (*c_1)[0u];
r = mix(vec4<f32>(_e320.x, _e320.y, _e320.w, _e323), vec4<f32>(_e328, _e320.y, _e320.z, _e320.x), vec4(step(_e333, _e334)));
let _e339 = r[0u];
let _e341 = r[3u];
let _e343 = r[1u];
let _e345 = (_e339 - min(_e341, _e343));
let _e347 = r[2u];
let _e348 = r[3u];
let _e349 = r[1u];
let _e356 = r[0u];
let _e359 = r[0u];
return vec3<f32>(abs((_e347 + ((_e348 - _e349) / ((6f * _e345) + 0.000001f)))), (_e345 / (_e356 + 0.000001f)), _e359);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3755_: bool;
let _e306 = given.uCalm;
let _e307 = (_e306 <= 0f);
phi_3755_ = _e307;
if _e307 {
let _e309 = given.uPull;
phi_3755_ = (_e309 <= 0f);
}
let _e312 = phi_3755_;
if _e312 {
let _e313 = (*c_2);
return _e313;
}
let _e314 = (*c_2);
param = _e314;
let _e315 = gradeToHsv_f((&param));
h = _e315;
let _e317 = given.uArcMid;
let _e319 = given.uArcWide;
let _e321 = h[0u];
let _e329 = h[1u];
let _e332 = h[2u];
param_1 = vec3<f32>(fract((_e317 + (_e319 * sin((6.2831855f * (_e321 - 0.32f)))))), (_e329 * 0.9f), _e332);
let _e334 = gradeToRgb_f((&param_1));
let _e335 = (*c_2);
let _e337 = given.uPull;
(*c_2) = mix(_e335, _e334, vec3(_e337));
let _e340 = (*c_2);
let _e342 = (*c_2);
(*c_2) = mix(_e342, vec3(dot(_e340, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e306));
let _e346 = min(_e306, 0.5f);
let _e347 = (*c_2);
return ((_e347 * (1f - (0.2f * _e346))) + vec3((0.024f * _e346)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e303 = (*turn);
let _e304 = (_e303 * 6.2831855f);
let _e305 = cos(_e304);
let _e306 = (*c_3);
let _e308 = (*c_3);
let _e313 = (*c_3);
return (((_e306 * _e305) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e308) * sin(_e304))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e313)) * (1f - _e305)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e302 = (*c_4);
return dot(_e302, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4099_: f32;
var phi_4100_: vec3<f32>;
var phi_4101_: f32;
let _e306 = (*c_5);
let _e310 = given.uTouch[0u];
(*c_5) = (min(_e306, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e310)));
let _e314 = (*c_5);
let _e317 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e314, vec3((1f + (select(1.1f, 0.7f, (_e317 < 0f)) * _e317)))), vec3<f32>(0f, 0f, 0f));
let _e325 = (*c_5);
param_2 = _e325;
let _e326 = worldLight_f((&param_2));
let _e329 = given.uTouch[3u];
phi_4099_ = _e326;
if (_e329 > 0f) {
let _e331 = (*c_5);
(*c_5) = max((_e331 + vec3((_e329 * (1f - (2f * min(_e326, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e339 = (*c_5);
param_3 = _e339;
let _e340 = worldLight_f((&param_3));
phi_4099_ = _e340;
}
let _e342 = phi_4099_;
let _e344 = given.uToned;
if (_e344 > 0f) {
let _e346 = clamp(_e342, 0f, 1f);
if (_e346 < 0.5f) {
let _e350 = given.uTones[0i];
let _e353 = given.uTones[1i];
phi_4100_ = mix(_e350, _e353, vec3(smoothstep(0f, 0.5f, _e346)));
} else {
let _e359 = given.uTones[1i];
let _e362 = given.uTones[2i];
phi_4100_ = mix(_e359, _e362, vec3(smoothstep(0.5f, 1f, _e346)));
}
let _e367 = phi_4100_;
let _e368 = (*c_5);
(*c_5) = mix(_e368, _e367, vec3(_e344));
}
let _e371 = (*c_5);
param_4 = _e371;
let _e372 = worldLight_f((&param_4));
let _e374 = (*c_5);
let _e377 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e372), _e374, vec3((1f + (select(1.2f, 1f, (_e377 < 0f)) * _e377)))), vec3<f32>(0f, 0f, 0f));
let _e387 = given.uMist[3u];
if (_e387 > 0f) {
let _e390 = (*p_1)[1u];
let _e392 = clamp((0.5f + _e390), 0f, 1f);
let _e394 = given.uMistFrom;
if (_e394 < 0f) {
phi_4101_ = mix(1f, (1f - _e392), -(_e394));
} else {
phi_4101_ = mix(1f, _e392, _e394);
}
let _e401 = phi_4101_;
let _e402 = (*c_5);
let _e404 = given.uMist;
(*c_5) = mix(_e402, _e404.xyz, vec3(clamp((_e387 * mix(1f, (1.4f * _e401), abs(_e394))), 0f, 1f)));
}
let _e413 = (*c_5);
let _e415 = given.uEdge;
let _e416 = (*p_1);
return (_e413 * (1f - (_e415 * smoothstep(0.3f, 1.05f, length((_e416 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e302 = (*light);
(*light) = max(_e302, vec3<f32>(0f, 0f, 0f));
let _e304 = (*light);
let _e305 = (*light);
let _e309 = (*light);
(*light) = ((_e304 * (vec3<f32>(1f, 1f, 1f) + (_e305 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e309));
let _e312 = (*light);
return pow(_e312, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e304 = (*p_2);
param_5 = _e304;
let _e305 = hash21_f((&param_5));
let _e306 = (*p_2);
param_6 = ((_e306 + vec2(_e305)) + vec2<f32>(17.3f, 17.3f));
let _e310 = hash21_f((&param_6));
return vec2<f32>(_e305, _e310);
}
fn nbSnow_f(p_3: ptr<function, vec2<f32>>, n: ptr<function, f32>, fall: ptr<function, f32>) -> f32 {
var g: vec2<f32>;
var h_1: vec2<f32>;
var param_7: vec2<f32>;
let _e308 = (*p_3)[0u];
let _e310 = (*p_3)[1u];
let _e311 = (*fall);
let _e314 = (*n);
g = (vec2<f32>(_e308, (_e310 + _e311)) * _e314);
let _e317 = g[1u];
let _e320 = given.uTime;
let _e326 = g[0u];
g[0u] = (_e326 + (0.35f * sin(((_e317 * 0.4f) + (_e320 * 0.2f)))));
let _e328 = g;
param_7 = (floor(_e328) + vec2<f32>(11f, 11f));
let _e331 = hash22_f((&param_7));
h_1 = _e331;
let _e332 = g;
let _e339 = h_1[0u];
let _e344 = h_1[0u];
let _e347 = h_1[1u];
return (smoothstep((0.1f + (0.08f * _e339)), 0.02f, length(((fract(_e332) - vec2<f32>(0.5f, 0.5f)) - ((_e331 - vec2<f32>(0.5f, 0.5f)) * 0.6f)))) * step(0.45f, fract(((_e344 * 7.3f) + _e347))));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e307 = (*p_4);
let _e308 = floor(_e307);
let _e309 = (*p_4);
let _e310 = fract(_e309);
f = ((_e310 * _e310) * (vec2<f32>(3f, 3f) - (_e310 * 2f)));
param_8 = _e308;
let _e315 = hash21_f((&param_8));
param_9 = (_e308 + vec2<f32>(1f, 0f));
let _e317 = hash21_f((&param_9));
let _e319 = f[0u];
param_10 = (_e308 + vec2<f32>(0f, 1f));
let _e322 = hash21_f((&param_10));
param_11 = (_e308 + vec2<f32>(1f, 1f));
let _e324 = hash21_f((&param_11));
let _e325 = f[0u];
let _e328 = f[1u];
return mix(mix(_e315, _e317, _e319), mix(_e322, _e324, _e325), _e328);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e302 = (*n_1);
return fract((sin((_e302 * 127.1f)) * 43758.547f));
}
fn hash31_f(p_5: ptr<function, vec3<f32>>) -> f32 {
let _e302 = (*p_5);
(*p_5) = fract((_e302 * 0.1031f));
let _e305 = (*p_5);
let _e306 = (*p_5);
let _e310 = (*p_5);
(*p_5) = (_e310 + vec3(dot(_e305, (_e306.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e314 = (*p_5)[0u];
let _e316 = (*p_5)[1u];
let _e319 = (*p_5)[2u];
return fract(((_e314 + _e316) * _e319));
}
fn noise_ff(p_6: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
let _e311 = (*p_6);
let _e312 = floor(_e311);
let _e313 = (*p_6);
let _e314 = fract(_e313);
f_1 = ((_e314 * _e314) * (vec3<f32>(3f, 3f, 3f) - (_e314 * 2f)));
param_12 = _e312;
let _e319 = hash31_f((&param_12));
param_13 = (_e312 + vec3<f32>(1f, 0f, 0f));
let _e321 = hash31_f((&param_13));
let _e323 = f_1[0u];
param_14 = (_e312 + vec3<f32>(0f, 1f, 0f));
let _e326 = hash31_f((&param_14));
param_15 = (_e312 + vec3<f32>(1f, 1f, 0f));
let _e328 = hash31_f((&param_15));
let _e329 = f_1[0u];
let _e332 = f_1[1u];
param_16 = (_e312 + vec3<f32>(0f, 0f, 1f));
let _e335 = hash31_f((&param_16));
param_17 = (_e312 + vec3<f32>(1f, 0f, 1f));
let _e337 = hash31_f((&param_17));
let _e338 = f_1[0u];
param_18 = (_e312 + vec3<f32>(0f, 1f, 1f));
let _e341 = hash31_f((&param_18));
param_19 = (_e312 + vec3<f32>(1f, 1f, 1f));
let _e343 = hash31_f((&param_19));
let _e344 = f_1[0u];
let _e346 = f_1[1u];
let _e349 = f_1[2u];
return mix(mix(mix(_e319, _e321, _e323), mix(_e326, _e328, _e329), _e332), mix(mix(_e335, _e337, _e338), mix(_e341, _e343, _e344), _e346), _e349);
}
fn nbSmoke_f(q_1: ptr<function, vec3<f32>>, drift: ptr<function, f32>) -> f32 {
var s: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var phi_4014_: f32;
let _e306 = (*q_1);
let _e308 = (*drift);
let _e310 = (*drift);
let _e312 = (*drift);
let _e317 = given.uOwn[6i];
let _e322 = (*drift);
let _e330 = (((_e306 * vec3<f32>(1f, 0.6f, 1f)) + (vec3<f32>((0.3f * _e308), -(_e310), (0.1f * _e312)) * (1f - abs(_e317)))) + (vec3<f32>(-(min(_e317, 0f)), -(max(_e317, 0f)), 0f) * (_e322 * 2f)));
s = _e330;
let _e332 = s[0u];
let _e335 = s[1u];
let _e338 = s[2u];
let _e346 = (0.5f + (0.5f * sin(((_e332 * 0.9f) + (1.7f * sin(((_e335 * 0.7f) + (_e338 * 0.5f))))))));
param_20 = ((_e330 * 1.3f) + vec3((_e346 * 2.2f)));
let _e351 = noise_ff((&param_20));
param_21 = ((_e330 * 3.4f) - vec3((_e346 * 3f)));
let _e357 = noise_ff((&param_21));
let _e359 = ((_e351 * 0.62f) + (0.38f * _e357));
let _e366 = given.uOwn[3i];
if (_e366 > 0f) {
phi_4014_ = 0.13f;
} else {
phi_4014_ = (1.9f * smoothstep(0.5f, 0.78f, _e359));
}
let _e371 = phi_4014_;
return mix(pow(clamp(((_e359 * 1.7f) - 0.38f), 0f, 1f), 2f), _e371, abs(_e366));
}
fn nbDeep_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e302 = (*c_6);
let _e303 = (*c_6);
let _e305 = (*c_6);
let _e308 = (*c_6);
return ((((_e302 * _e303) * _e305) * 3f) + (_e308 * 0.06f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_373_: bool;
var phi_380_: bool;
var phi_387_: bool;
let _e303 = (*uv)[0u];
let _e304 = (_e303 < 0f);
phi_373_ = _e304;
if !(_e304) {
let _e306 = (*uv)[0u];
phi_373_ = (_e306 > 1f);
}
let _e309 = phi_373_;
phi_380_ = _e309;
if !(_e309) {
let _e312 = (*uv)[1u];
phi_380_ = (_e312 < 0f);
}
let _e315 = phi_380_;
phi_387_ = _e315;
if !(_e315) {
let _e318 = (*uv)[1u];
phi_387_ = (_e318 > 1f);
}
let _e321 = phi_387_;
if _e321 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e322 = (*uv);
let _e323 = textureSample(uMapT, uMapS, _e322);
return _e323;
}
fn nbGlass_f(w: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_22: vec2<f32>;
var pane: vec2<f32>;
var c_7: vec2<f32>;
var param_23: vec3<f32>;
var phi_4018_: f32;
var phi_4017_: f32;
var phi_2418_: bool;
var phi_4019_: vec3<f32>;
let _e310 = (*w)[0u];
let _e314 = (*w)[1u];
let _e317 = vec2<f32>(((_e310 + 4f) * 0.125f), ((3.9f - _e314) * 0.2777778f));
uv_1 = _e317;
param_22 = _e317;
let _e318 = piece_f((&param_22));
m = _e318;
let _e320 = nbMany;
pane = abs((fract(((_e317 * vec2<f32>(16f, 9f)) * _e320)) - vec2<f32>(0.5f, 0.5f)));
let _e327 = given.uOwn[3i];
let _e331 = (*soft);
(*soft) = (_e331 * (1f - (0.85f * max(_e327, 0f))));
let _e335 = given.uOwn[2i];
let _e336 = (_e335 > 0f);
phi_4018_ = 1f;
if _e336 {
let _e337 = (*w)[0u];
let _e342 = abs((fract(((_e337 * 0.625f) + 0.5f)) - 0.5f));
let _e347 = (*soft);
let _e351 = (*w)[1u];
phi_4018_ = mix(1f, (smoothstep(0.25f, (0.22f - (0.1f * _e347)), _e342) * smoothstep(0f, -0.1f, (_e351 - (3.75f - (((3.2f * _e342) * _e342) * 4f))))), _e335);
}
let _e357 = phi_4018_;
let _e358 = (_e335 < 0f);
phi_4017_ = _e357;
if _e358 {
let _e359 = (*w);
let _e360 = (_e359 - vec2<f32>(0f, 2.1f));
c_7 = _e360;
let _e361 = length(_e360);
let _e362 = (*soft);
let _e366 = -(_e335);
let _e368 = pane;
let _e371 = nbMany[1u];
let _e374 = c_7[1u];
let _e376 = c_7[0u];
let _e378 = atan2(_e374, (_e376 + 0.00001f));
pane = mix(_e368, abs((fract(vec2<f32>(((_e361 * 1.7f) * _e371), (_e378 * 1.9098592f))) - vec2<f32>(0.5f, 0.5f))), vec2(step(0.5f, _e366)));
phi_4017_ = mix(1f, smoothstep(1.85f, (1.8f - (0.25f * _e362)), _e361), _e366);
}
let _e389 = phi_4017_;
let _e391 = pane[0u];
let _e394 = pane[1u];
let _e397 = pane[0u];
let _e401 = pane[1u];
let _e406 = (*soft);
let _e407 = mix((smoothstep(0.5f, 0.38f, _e391) * smoothstep(0.5f, 0.36f, _e394)), (0.55f + ((0.45f * cos((_e397 * 6.2831855f))) * cos((_e401 * 6.2831855f)))), _e406);
let _e410 = m[3u];
param_23 = (_e318.xyz / vec3(max(_e410, 0.02f)));
let _e414 = nbDeep_f((&param_23));
let _e415 = m[3u];
let _e417 = m[3u];
let _e420 = (((_e414 * _e415) * (0.25f + _e417)) * _e407);
phi_2418_ = _e358;
if !(_e358) {
phi_2418_ = _e336;
}
let _e423 = phi_2418_;
phi_4019_ = _e420;
if _e423 {
let _e429 = given.uKind[1i];
let _e432 = uv_1[1u];
let _e435 = uv_1[1u];
phi_4019_ = ((_e420 + (((_e429 * ((abs(_e335) * _e407) * 0.05f)) * step(0f, _e432)) * step(_e435, 1f))) * _e389);
}
let _e441 = phi_4019_;
return _e441;
}
fn nbRoom_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var ld: vec3<f32>;
var pn: vec3<f32>;
var param_24: vec2<f32>;
var q_2: vec3<f32>;
var glass: vec3<f32>;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: f32;
var h_2: vec3<f32>;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var q_3: vec3<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: vec2<f32>;
var up: vec3<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var phi_4020_: f32;
var phi_4021_: f32;
var phi_4022_: f32;
var phi_4050_: f32;
var phi_4045_: f32;
var phi_4029_: f32;
var phi_4040_: f32;
var phi_4030_: f32;
var phi_4026_: i32;
var phi_4086_: f32;
var phi_4083_: f32;
var phi_4085_: f32;
var phi_4082_: f32;
var phi_4036_: f32;
var phi_4028_: f32;
var phi_4031_: f32;
var phi_4077_: f32;
var phi_4033_: vec3<f32>;
var phi_4032_: i32;
var phi_4084_: vec3<f32>;
var local: vec3<f32>;
var phi_4052_: f32;
var phi_4053_: f32;
var phi_4057_: f32;
var phi_4056_: f32;
var phi_4066_: vec3<f32>;
var phi_4072_: vec3<f32>;
var phi_4071_: vec3<f32>;
var phi_4074_: vec3<f32>;
var phi_4076_: vec3<f32>;
var phi_4075_: vec3<f32>;
var phi_4073_: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: vec3<f32>;
let _e330 = given.uOwn[5i];
let _e331 = max(_e330, 0f);
let _e333 = max(-(_e330), 0f);
let _e336 = given.uOwn[1i];
let _e337 = max(_e336, 0f);
let _e339 = max(-(_e336), 0f);
let _e342 = given.uOwn[0i];
nbMany = vec2(exp2(_e342));
let _e346 = given.uTime;
let _e352 = (*p_7)[0u];
let _e354 = (*p_7)[1u];
rd = normalize(vec3<f32>(_e352, (_e354 + 0.2f), 0.85f));
let _e366 = (vec3<f32>((0.6f * sin((_e346 * 0.06f))), -0.6f, 0f) + vec3<f32>((-1.6f * _e331), ((-0.6f * _e331) + (0.5f * _e333)), ((2.2f * _e331) - (4.2f * _e333))));
ro = _e366;
if (_e330 != 0f) {
let _e368 = (*p_7)[0u];
let _e371 = (*p_7)[1u];
rd = normalize(vec3<f32>((_e368 + (0.38f * _e331)), (((_e371 + 0.2f) + (0.42f * _e331)) - (0.13f * _e333)), (0.85f + (0.1f * _e333))));
}
let _e382 = given.uTravel;
let _e389 = given.uOwn[6i];
let _e394 = given.uOwn[4i];
let _e403 = normalize(vec3<f32>(((0.2f * sin((_e346 * 0.04f))) + (0.75f * _e389)), ((-0.62f - (0.55f * max(_e394, 0f))) + (0.4f * max(-(_e394), 0f))), -1f));
ld = _e403;
let _e405 = ro[2u];
let _e408 = rd[2u];
let _e409 = ((7f - _e405) / _e408);
let _e411 = rd[1u];
if (_e411 < -0.001f) {
let _e414 = ro[1u];
let _e416 = rd[1u];
phi_4020_ = ((-1.7f - _e414) / _e416);
} else {
phi_4020_ = 1000f;
}
let _e419 = phi_4020_;
let _e420 = min(_e409, _e419);
pn = vec3<f32>(0f, 0f, 0f);
let _e421 = (_e336 != 0f);
phi_4050_ = 1000f;
phi_4045_ = 1000f;
phi_4029_ = _e420;
if _e421 {
let _e423 = rd[0u];
let _e427 = ro[0u];
let _e429 = rd[0u];
if (abs(_e429) > 0.0001f) {
let _e432 = rd[0u];
phi_4021_ = _e432;
} else {
phi_4021_ = 0.0001f;
}
let _e434 = phi_4021_;
let _e435 = (((5.4f * sign(_e423)) - _e427) / _e434);
let _e436 = rd[1u];
if (_e436 > 0.001f) {
let _e439 = ro[1u];
let _e441 = rd[1u];
phi_4022_ = ((5f - _e439) / _e441);
} else {
phi_4022_ = 1000f;
}
let _e444 = phi_4022_;
phi_4050_ = _e435;
phi_4045_ = _e444;
phi_4029_ = min(_e420, min(_e435, _e444));
}
let _e448 = phi_4050_;
let _e450 = phi_4045_;
let _e452 = phi_4029_;
let _e455 = given.uOwn[7i];
phi_4036_ = 0f;
phi_4028_ = _e452;
if (_e455 > 0f) {
phi_4040_ = 0f;
phi_4030_ = _e452;
phi_4026_ = 0i;
loop {
let _e458 = phi_4040_;
let _e460 = phi_4030_;
let _e462 = phi_4026_;
local_3 = _e458;
local_4 = _e460;
if (_e462 < 8i) {
let _e474 = (vec2<f32>(select(2.6f, -2.6f, ((_e462 & 1i) == 0i)), (6.2f - (1.75f * f32((_e462 >> u32(1i)))))) - _e366.xz);
let _e475 = rd;
let _e476 = _e475.xz;
let _e477 = dot(_e476, _e476);
let _e478 = dot(_e474, _e476);
let _e479 = (0.4f * _e455);
let _e485 = ((_e478 * _e478) - (_e477 * (dot(_e474, _e474) - (_e479 * _e479))));
phi_4085_ = _e458;
phi_4082_ = _e460;
if (_e485 > 0f) {
let _e489 = ((_e478 - sqrt(_e485)) / _e477);
phi_4086_ = _e458;
phi_4083_ = _e460;
if ((_e489 > 0f) && (_e489 < _e460)) {
let _e496 = (((_e476 * _e489) - _e474) / vec2(_e479));
pn = vec3<f32>(_e496.x, _e496.y, 0f);
phi_4086_ = 1f;
phi_4083_ = _e489;
}
let _e501 = phi_4086_;
let _e503 = phi_4083_;
phi_4085_ = _e501;
phi_4082_ = _e503;
}
let _e505 = phi_4085_;
let _e507 = phi_4082_;
local_1 = _e505;
local_2 = _e507;
continue;
} else {
break;
}
continuing {
let _e854 = local_1;
phi_4040_ = _e854;
let _e857 = local_2;
phi_4030_ = _e857;
phi_4026_ = (_e462 + 1i);
}
}
let _e865 = local_3;
phi_4036_ = _e865;
let _e868 = local_4;
phi_4028_ = _e868;
}
let _e510 = phi_4036_;
let _e512 = phi_4028_;
let _e513 = rd;
let _e521 = gl_FragCoord_1[0u];
let _e524 = given.uRes[1u];
let _e526 = gl_FragCoord_1[1u];
let _e528 = gl_FragCoord_1;
let _e533 = vec4<f32>(_e521, (_e524 - _e526), _e528.z, _e528.w).xy;
param_24 = _e533;
let _e534 = hash21_f((&param_24));
let _e540 = given.uOwn[2i];
let _e545 = given.uOwn[3i];
phi_4031_ = _e534;
if ((((((((abs(_e342) + abs(_e336)) + abs(_e540)) + abs(_e545)) + abs(_e394)) + abs(_e330)) + abs(_e389)) + abs(_e455)) > 0f) {
phi_4031_ = fract((52.983f * fract(dot(_e533, vec2<f32>(0.06711f, 0.00584f)))));
}
let _e562 = phi_4031_;
let _e563 = (_e512 * 0.03846154f);
phi_4077_ = (_e563 * _e562);
phi_4033_ = vec3<f32>(0f, 0f, 0f);
phi_4032_ = 0i;
loop {
let _e566 = phi_4077_;
let _e568 = phi_4033_;
let _e570 = phi_4032_;
local = _e568;
if (_e570 < 26i) {
let _e572 = rd;
let _e574 = (_e366 + (_e572 * _e566));
q_2 = _e574;
let _e576 = q_2[2u];
let _e579 = ld[2u];
let _e581 = ((7f - _e576) / -(_e579));
param_25 = (_e574.xy - (_e403.xy * _e581));
param_26 = 1f;
let _e586 = nbGlass_f((&param_25), (&param_26));
glass = _e586;
let _e588 = glass[0u];
let _e590 = glass[1u];
let _e593 = glass[2u];
phi_4084_ = _e568;
if (((_e588 + _e590) + _e593) > 0.003f) {
param_27 = _e574;
param_28 = (_e382 * 0.2f);
let _e596 = nbSmoke_f((&param_27), (&param_28));
let _e599 = given.uLevel;
phi_4084_ = (_e568 + (((_e586 * (0.05f + ((2.6f * _e596) * (0.6f + (0.6f * _e599))))) * _e563) * exp((_e581 * -0.05f))));
}
let _e612 = phi_4084_;
local_5 = (_e566 + _e563);
local_6 = _e612;
continue;
} else {
break;
}
continuing {
let _e872 = local_5;
phi_4077_ = _e872;
let _e875 = local_6;
phi_4033_ = _e875;
phi_4032_ = (_e570 + 1i);
}
}
let _e616 = local;
let _e619 = given.uLevel;
let _e622 = ((_e616 * (0.3f + (1.2f * pow(clamp(dot(_e513, -(_e403)), 0f, 1f), 3f)))) * (1.6f - (0.7f * _e619)));
let _e623 = (_e510 > 0f);
phi_4071_ = _e622;
if (_e421 || _e623) {
let _e625 = rd;
let _e627 = (_e366 + (_e625 * _e512));
h_2 = _e627;
let _e630 = given.uKind[0i];
let _e633 = mix(vec3<f32>(0.92f, 0.89f, 0.83f), _e630, vec3(mix(0.22f, 0.85f, _e339)));
let _e636 = h_2[2u];
let _e642 = h_2[1u];
let _e646 = (_e512 == _e419);
if _e646 {
phi_4053_ = 1.1f;
} else {
if (_e512 == _e450) {
phi_4052_ = 0.62f;
} else {
phi_4052_ = select(0.9f, 0.78f, (_e512 == _e448));
}
let _e651 = phi_4052_;
phi_4053_ = _e651;
}
let _e653 = phi_4053_;
let _e655 = h_2[0u];
let _e658 = h_2[2u];
let _e661 = h_2[1u];
let _e663 = h_2[1u];
let _e667 = max(min(min((5.4f - abs(_e655)), (7.05f - _e658)), min((_e661 + 1.7f), (5f - _e663))), 0f);
phi_4057_ = (1f - (0.35f * exp((_e667 * -1.6f))));
phi_4056_ = _e653;
if _e623 {
let _e674 = pn[1u];
let _e681 = pn[0u];
let _e683 = h_2[0u];
phi_4057_ = 1f;
phi_4056_ = ((0.35f + (0.65f * clamp((0.5f + (0.5f * _e674)), 0f, 1f))) + ((0.12f * _e681) * sign(_e683)));
}
let _e688 = phi_4057_;
let _e690 = phi_4056_;
let _e703 = (((((_e633 * _e633) * ((mix(0.4f, 1.25f, smoothstep(-2.5f, 7f, _e636)) * mix(1f, 0.5f, _e339)) * mix(0.75f, 1f, smoothstep(5f, -1.7f, _e642)))) * _e690) * _e688) * ((((_e337 * 1.15f) * (0.8f + (0.3f * _e619))) + ((_e339 * 0.17f) * (0.4f + _e619))) + 0.05f));
phi_4066_ = _e703;
if (_e646 && (_e510 < 0.5f)) {
let _e706 = h_2[0u];
let _e714 = h_2[0u];
param_29 = floor(((_e714 * 0.9f) + 0.5f));
let _e718 = hash11_f((&param_29));
phi_4066_ = (_e703 * ((1f - (0.16f * smoothstep(0.46f, 0.495f, abs((fract((_e706 * 0.9f)) - 0.5f))))) - (0.12f * (_e718 - 0.5f))));
}
let _e724 = phi_4066_;
let _e732 = h_2[1u];
param_30 = ((_e627.xz * 3f) + vec2((_e732 * 4f)));
let _e736 = noise_f((&param_30));
let _e740 = ((_e622 * (1f - ((0.45f * _e337) * (1f - _e339)))) + (_e724 * (0.95f + (0.08f * _e736))));
phi_4072_ = _e740;
if _e623 {
let _e741 = h_2[2u];
let _e744 = ld[2u];
param_31 = (_e627.xy - (_e403.xy * ((7f - _e741) / -(_e744))));
param_32 = 1f;
let _e751 = nbGlass_f((&param_31), (&param_32));
let _e753 = pn[1u];
phi_4072_ = (_e740 + ((_e751 * max(_e753, 0f)) * 0.5f));
}
let _e759 = phi_4072_;
phi_4071_ = _e759;
}
let _e761 = phi_4071_;
let _e762 = rd;
let _e764 = (_e366 + (_e762 * _e512));
q_3 = _e764;
if (_e409 < _e419) {
param_33 = _e764.xy;
param_34 = 0f;
let _e767 = nbGlass_f((&param_33), (&param_34));
let _e769 = (_e512 == _e409);
let _e772 = (_e761 + ((_e767 * 1.6f) * select(0f, 1f, _e769)));
phi_4074_ = _e772;
if ((_e337 > 0f) && _e769) {
phi_4074_ = (_e772 + (_e767 * 1f));
}
let _e778 = phi_4074_;
phi_4073_ = _e778;
} else {
phi_4075_ = _e761;
if (_e512 == _e419) {
let _e781 = q_3[2u];
let _e784 = ld[2u];
let _e786 = ((7f - _e781) / -(_e784));
param_35 = (_e764.xy - (_e403.xy * _e786));
param_36 = 0f;
let _e791 = nbGlass_f((&param_35), (&param_36));
let _e798 = q_3[0u];
let _e800 = q_3[2u];
param_37 = vec2<f32>((_e798 * 7f), (_e800 * 0.6f));
let _e803 = noise_f((&param_37));
let _e807 = (_e761 + (((_e791 * 0.4f) * exp((_e786 * -0.05f))) * (0.7f + (0.3f * _e803))));
phi_4076_ = _e807;
if (_e339 > 0f) {
let _e810 = rd[0u];
let _e811 = rd[1u];
let _e813 = rd[2u];
up = vec3<f32>(_e810, -(_e811), _e813);
param_38 = ((_e764.xz * vec2<f32>(3f, 7f)) + vec2((_e346 * 0.2f)));
let _e820 = noise_f((&param_38));
let _e824 = up[0u];
up[0u] = (_e824 + (0.03f * (_e820 - 0.5f)));
let _e826 = up;
let _e827 = q_3[2u];
let _e830 = up[2u];
param_39 = (_e764 + (_e826 * ((7f - _e827) / max(_e830, 0.05f)))).xy;
param_40 = 0.2f;
let _e836 = nbGlass_f((&param_39), (&param_40));
phi_4076_ = (_e807 + ((_e836 * _e339) * 0.75f));
}
let _e841 = phi_4076_;
phi_4075_ = _e841;
}
let _e843 = phi_4075_;
phi_4073_ = _e843;
}
let _e845 = phi_4073_;
return _e845;
}
fn nbStars_f(p_8: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_3: vec2<f32>;
var param_41: vec2<f32>;
let _e306 = (*p_8);
let _e307 = (*n_2);
let _e308 = (_e306 * _e307);
let _e312 = (*seed);
param_41 = (floor(_e308) + vec2(_e312));
let _e315 = hash22_f((&param_41));
h_3 = _e315;
let _e319 = length(((fract(_e308) - vec2<f32>(0.5f, 0.5f)) - ((_e315 - vec2<f32>(0.5f, 0.5f)) * 0.7f)));
let _e321 = h_3[0u];
let _e324 = given.uTime;
let _e326 = h_3[1u];
let _e330 = h_3[1u];
let _e336 = (pow(_e321, 16f) * (0.75f + (0.25f * sin(((_e324 * (0.6f + (2f * _e326))) + (_e330 * 40f))))));
return (((_e336 * smoothstep(0.07f, 0f, _e319)) * 3f) + (((_e336 * _e336) * 0.006f) / (((_e319 * _e319) * 30f) + 0.01f)));
}
fn nbLevel_f(k: ptr<function, f32>) -> f32 {
var l: array<f32, 5>;
let _e304 = given.uDrone;
let _e306 = given.uPad;
let _e308 = given.uTexture;
let _e310 = given.uPhrase;
let _e312 = given.uHits;
l = array<f32, 5>(_e304, _e306, _e308, _e310, _e312);
let _e314 = (*k);
(*k) = clamp(_e314, 0f, 4f);
let _e316 = (*k);
let _e318 = i32(floor(_e316));
let _e320 = l[_e318];
let _e324 = l[min((_e318 + 1i), 4i)];
let _e325 = (*k);
return mix(_e320, _e324, fract(_e325));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e302 = (*k_1);
(*k_1) = clamp(_e302, 0f, 4f);
let _e304 = (*k_1);
let _e306 = i32(floor(_e304));
let _e309 = given.uKind[_e306];
let _e314 = given.uKind[min((_e306 + 1i), 4i)];
let _e315 = (*k_1);
return mix(_e309, _e314, vec3(fract(_e315)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e302 = (*a);
let _e303 = cos(_e302);
let _e304 = (*a);
let _e305 = sin(_e304);
return mat2x2<f32>(vec2<f32>(_e303, -(_e305)), vec2<f32>(_e305, _e303));
}
fn nbCloud_f(x: ptr<function, vec2<f32>>) -> f32 {
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var phi_3929_: f32;
var phi_3928_: f32;
var phi_3927_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e306 = (*x);
param_42 = ((_e306 * 0.9f) + vec2<f32>(3.1f, 3.1f));
let _e309 = noise_f((&param_42));
let _e310 = (*x);
param_43 = ((_e310 * 0.9f) + vec2<f32>(17.7f, 17.7f));
let _e313 = noise_f((&param_43));
let _e317 = (*x);
(*x) = (_e317 + ((vec2<f32>(_e309, _e313) - vec2<f32>(0.5f, 0.5f)) * 1.5f));
phi_3929_ = 0.5f;
phi_3928_ = 0f;
phi_3927_ = 0i;
loop {
let _e320 = phi_3929_;
let _e322 = phi_3928_;
let _e324 = phi_3927_;
local_7 = _e322;
if (_e324 < 4i) {
let _e326 = (*x);
param_44 = _e326;
let _e327 = noise_f((&param_44));
param_45 = 0.6f;
let _e330 = rot_f((&param_45));
let _e331 = (*x);
(*x) = (((_e330 * _e331) * 2.1f) + vec2<f32>(5.3f, 5.3f));
local_8 = (_e320 * 0.5f);
local_9 = (_e322 + (_e320 * _e327));
continue;
} else {
break;
}
continuing {
let _e342 = local_8;
phi_3929_ = _e342;
let _e345 = local_9;
phi_3928_ = _e345;
phi_3927_ = (_e324 + 1i);
}
}
let _e338 = local_7;
return (_e338 * 1.0638298f);
}
fn nbSky_f(s_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_46: vec2<f32>;
var phi_3926_: vec3<f32>;
let _e305 = given.uKind[0i];
let _e306 = (_e305 * _e305);
let _e309 = given.uKind[1i];
let _e312 = given.uKind[2i];
let _e313 = mix(_e309, _e312, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e314 = (_e313 * _e313);
let _e319 = (*s_1)[1u];
let _e323 = (*s_1)[1u];
let _e324 = (_e323 + 0.16f);
let _e325 = abs(_e324);
let _e335 = given.uKind[3i];
let _e343 = (*s_1)[0u];
let _e345 = (*s_1)[0u];
let _e350 = (mix((_e314 * 1.25f), (_e306 * 0.16f), vec3(smoothstep(0f, 0.62f, sqrt((_e325 + 0.0004f))))) + ((((_e335 * _e335) * 0.6f) * exp((_e325 * -9f))) * exp(((-(_e343) * _e345) * 1.4f))));
phi_3926_ = _e350;
if (_e324 < 0f) {
let _e352 = (*s_1)[0u];
let _e360 = given.uTime;
param_46 = vec2<f32>(((_e352 * 2f) / (_e325 + 0.03f)), ((log2((_e325 + 0.012f)) * 9f) + (_e360 * 0.12f)));
let _e364 = noise_f((&param_46));
phi_3926_ = (_e350 * (0.5f + (0.16f * _e364)));
}
let _e369 = phi_3926_;
let _e372 = given.uOwn[1i];
let _e379 = given.uLevel;
return ((select(_e369, mix((mix(vec3<f32>(1f, 0.97f, 0.92f), _e314, vec3<f32>(0.55f, 0.55f, 0.55f)) * 1.2f), (_e306 * 0.6f), vec3(smoothstep(-0.4f, 0.42f, _e319))), vec3((_e372 > 0f))) * abs(_e372)) * (0.68f + (0.5f * _e379)));
}
fn nbSpace_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var side: vec2<f32>;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var param_47: f32;
var slope: vec2<f32>;
var star: vec3<f32>;
var param_48: f32;
var param_49: f32;
var star2_: vec3<f32>;
var param_50: f32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: vec2<f32>;
var q_4: vec3<f32>;
var param_54: f32;
var param_55: vec3<f32>;
var cq: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var phi_3955_: vec3<f32>;
var phi_3988_: vec3<f32>;
var phi_3976_: f32;
var phi_3930_: i32;
var phi_3931_: f32;
var phi_3932_: f32;
var phi_3938_: f32;
var phi_3934_: f32;
var phi_3936_: vec3<f32>;
var phi_3943_: vec3<f32>;
var phi_3941_: f32;
var phi_3945_: vec3<f32>;
var phi_3946_: vec3<f32>;
var phi_3958_: vec3<f32>;
var phi_3978_: vec3<f32>;
var phi_4013_: vec3<f32>;
var phi_4012_: f32;
var phi_4002_: f32;
var phi_4001_: vec3<f32>;
var phi_4006_: vec3<f32>;
var phi_4008_: vec3<f32>;
var phi_4010_: vec3<f32>;
var local_10: vec3<f32>;
var local_11: f32;
let _e354 = given.uTravel;
let _e358 = given.uOwn[6i];
let _e362 = ((_e354 * 0.5f) * (1f - (0.9f * abs(_e358))));
let _e369 = (vec2<f32>(max(-(_e358), 0f), -(max(_e358, 0f))) * (_e354 * 0.225f));
side = _e369;
let _e370 = (_e362 * 0.11f);
let _e373 = (_e362 * 0.14f);
ro_1 = vec3<f32>((0.6f * sin(_e370)), (0.4f * cos(_e373)), _e362);
let _e379 = given.uOwn[0i];
let _e385 = given.uOwn[2i];
let _e397 = given.uOwn[3i];
let _e398 = max(_e397, 0f);
let _e400 = max(-(_e397), 0f);
let _e403 = given.uOwn[4i];
let _e404 = max(_e403, 0f);
let _e406 = max(-(_e403), 0f);
let _e409 = given.uOwn[1i];
let _e410 = max(_e409, 0f);
let _e412 = max(-(_e409), 0f);
let _e413 = (*p_9);
let _e415 = given.uTime;
let _e421 = given.uOwn[5i];
let _e422 = abs(_e421);
let _e427 = given.uOwn[7i];
param_47 = ((0.15f * sin((_e415 * 0.04f))) * (1f - (0.9f * max(max(_e422, abs(_e409)), _e427))));
let _e432 = rot_f((&param_47));
let _e439 = ((_e413 * _e432) + vec2<f32>((0.07f * cos(_e370)), (-0.05f * sin(_e373))));
let _e443 = normalize(vec3<f32>(_e439.x, _e439.y, 0.95f));
rd_1 = _e443;
let _e446 = rd_1[2u];
let _e448 = (_e443.xy / vec2(_e446));
slope = _e448;
let _e453 = given.uLevel;
let _e458 = floor(((_e362 + 1f) * 0.14285715f));
param_48 = _e458;
let _e459 = hash11_f((&param_48));
param_49 = (_e458 + 7.7f);
let _e463 = hash11_f((&param_49));
let _e466 = (_e458 * 7f);
star = vec3<f32>((1.6f * (_e459 - 0.5f)), (1.2f * (_e463 - 0.5f)), (_e466 + 4.6f));
param_50 = (_e458 + 1f);
let _e470 = hash11_f((&param_50));
param_51 = (_e458 + 8.7f);
let _e474 = hash11_f((&param_51));
star2_ = vec3<f32>((1.6f * (_e470 - 0.5f)), (1.2f * (_e474 - 0.5f)), (_e466 + 11.6f));
let _e489 = given.uKind[4i];
param_52 = _e489;
let _e490 = nbDeep_f((&param_52));
let _e491 = mix(vec3<f32>(1f, 0.85f, 0.8f), _e490, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e493 = given.uCue;
let _e496 = (_e448 - vec2<f32>((0.5f * sin(((_e415 * 0.11f) + 1f))), (0.24f * cos((_e415 * 0.13f)))));
let _e497 = dot(_e496, _e496);
let _e498 = (_e409 != 0f);
phi_3955_ = vec3<f32>(0f, 0f, 0f);
if _e498 {
param_53 = _e448;
let _e499 = nbSky_f((&param_53));
phi_3955_ = _e499;
}
let _e501 = phi_3955_;
let _e507 = (0.115f * _e404);
let _e508 = (0.05f + _e507);
let _e512 = slope[1u];
let _e515 = (min((_e404 * 2f), 1f) * mix(1f, smoothstep(-0.165f, -0.155f, _e512), _e412));
let _e516 = length((_e448 - vec2<f32>(0.2f, (0.1f - ((0.17f * _e412) * _e404)))));
let _e519 = given.uKind[3i];
let _e520 = mix(vec3<f32>(1f, 0.93f, 0.82f), _e519, vec3<f32>(0.45f, 0.45f, 0.45f));
let _e521 = (_e520 * _e520);
let _e522 = star;
let _e524 = (_e522.xy + _e369);
star[0u] = _e524.x;
star[1u] = _e524.y;
let _e529 = star2_;
let _e531 = (_e529.xy + _e369);
star2_[0u] = _e531.x;
star2_[1u] = _e531.y;
let _e536 = ro_1;
let _e538 = (_e536.xy + _e369);
ro_1[0u] = _e538.x;
ro_1[1u] = _e538.y;
phi_3988_ = vec3<f32>(0f, 0f, 0f);
phi_3976_ = 1f;
phi_3930_ = 0i;
loop {
let _e544 = phi_3988_;
let _e546 = phi_3976_;
let _e548 = phi_3930_;
phi_4002_ = _e546;
phi_4001_ = _e544;
if (_e548 < 10i) {
let _e551 = ((floor((_e362 * 0.8333333f)) + 1f) + f32(_e548));
let _e552 = (_e551 * 1.2f);
let _e553 = (_e552 - _e362);
let _e554 = ro_1;
let _e557 = (_e554.xy + (_e448 * _e553));
let _e560 = vec3<f32>(_e557.x, _e557.y, _e552);
q_4 = _e560;
param_54 = (_e551 * 3.7f);
let _e562 = hash11_f((&param_54));
let _e564 = (_e560.xy * exp2(((vec2((_e379 * select(0.9f, 1.1f, (_e379 > 0f)))) + (vec2<f32>(-1.35f, 0.75f) * max(_e385, 0f))) + (vec2<f32>(0.85f, -1.3f) * max(-(_e385), 0f)))));
let _e566 = q_4[2u];
param_55 = (vec3<f32>(_e564.x, _e564.y, _e566) * 0.34f);
let _e571 = noise_ff((&param_55));
let _e575 = ((0.665f - (0.025f * _e453)) - (0.06f * max(_e410, (0.6f * _e412))));
let _e576 = (_e421 != 0f);
phi_3931_ = _e575;
if _e576 {
let _e579 = q_4[1u];
let _e580 = ro_1[1u];
phi_3931_ = (_e575 + ((0.34f * _e422) * (smoothstep(-0.75f, 0.35f, (((_e579 - _e580) * sign(_e421)) + 0.35f)) - 0.45f)));
}
let _e590 = phi_3931_;
phi_3938_ = 0f;
phi_3934_ = 0f;
if (_e571 > (_e590 - 0.17f)) {
let _e599 = (((_e564 * 0.55f) + vec2((_e562 * 40f))) + vec2((_e415 * 0.004f)));
cq = _e599;
param_56 = _e599;
let _e600 = nbCloud_f((&param_56));
phi_3932_ = _e600;
if (_e400 > 0f) {
let _e604 = cq[0u];
let _e609 = cq[1u];
param_57 = vec2<f32>(((_e604 * 1.3f) + (_e600 * 2f)), ((_e609 * 13f) + (_e600 * 9f)));
let _e614 = noise_f((&param_57));
phi_3932_ = mix(_e600, (0.5f * (_e600 + _e614)), _e400);
}
let _e620 = phi_3932_;
let _e623 = ((_e571 * 0.62f) + (0.38f * _e620));
phi_3938_ = _e623;
phi_3934_ = smoothstep((_e590 + (0.02f * _e398)), ((_e590 + 0.2f) - (0.175f * _e398)), _e623);
}
let _e631 = phi_3938_;
let _e633 = phi_3934_;
let _e637 = (_e633 * (smoothstep(0.96f, 5.4f, _e553) * smoothstep(12f, 9.84f, _e553)));
phi_4013_ = _e544;
phi_4012_ = _e546;
if (_e637 > 0.003f) {
let _e640 = q_4[0u];
let _e642 = q_4[2u];
let _e646 = q_4[1u];
let _e648 = q_4[2u];
param_58 = (vec2<f32>(((_e640 * 0.42f) + (_e642 * 0.17f)), ((_e646 * 0.42f) - (_e648 * 0.13f))) + vec2<f32>(40f, 40f));
let _e653 = noise_f((&param_58));
let _e657 = (clamp(((_e653 - 0.28f) * 2.3f), 0f, 1f) * 3f);
param_59 = _e657;
let _e658 = kindColour_f((&param_59));
param_60 = _e658;
let _e659 = nbDeep_f((&param_60));
let _e662 = (1f - (0.85f * smoothstep(0.35f, 1f, _e637)));
let _e663 = star;
let _e664 = (_e663 - _e560);
let _e665 = star2_;
let _e666 = (_e665 - _e560);
param_61 = _e657;
let _e669 = nbLevel_f((&param_61));
let _e687 = (((_e659 * (0.02f + (0.85f * _e669))) * _e662) + (((mix(vec3<f32>(0.85f, 0.92f, 1f), _e659, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.3f + (0.4f * _e453))) * _e662) * ((1f / ((dot(_e664, _e664) * 1.3f) + 0.2f)) + (1f / ((dot(_e666, _e666) * 1.3f) + 0.2f)))));
phi_3936_ = _e687;
if (_e406 > 0f) {
phi_3936_ = (_e687 * (1f - (0.75f * _e406)));
}
let _e694 = phi_3936_;
phi_3943_ = _e694;
if (_e398 > 0f) {
param_62 = _e657;
let _e696 = nbLevel_f((&param_62));
let _e700 = (_e631 - _e590);
phi_3943_ = mix(_e694, ((_e659 * (0.16f + (0.75f * _e696))) * ((0.55f + (0.9f * smoothstep(0.1f, 0f, _e700))) + (0.3f * smoothstep(0.02f, 0.2f, _e700)))), vec3((_e398 * (1f - (0.6f * _e410)))));
}
let _e714 = phi_3943_;
phi_3941_ = 0.5f;
if ((((_e406 + _e410) + _e412) + _e422) > 0f) {
let _e719 = (_e564 + vec2<f32>(0.1f, 0.75f));
let _e720 = q_4[2u];
param_63 = (vec3<f32>(_e719.x, _e719.y, _e720) * 0.34f);
let _e725 = noise_ff((&param_63));
phi_3941_ = clamp((0.5f + (4.2f * (_e571 - _e725))), 0f, 1f);
}
let _e731 = phi_3941_;
param_64 = _e657;
let _e732 = kindColour_f((&param_64));
let _e733 = (_e732 * _e732);
param_65 = _e657;
let _e740 = nbLevel_f((&param_65));
let _e744 = (_e714 + (((_e733 * _e406) * (0.02f + (((2.2f * _e731) * _e731) * _e731))) * (0.35f + (0.9f * _e740))));
phi_3945_ = _e744;
if (_e410 > 0f) {
param_66 = _e657;
let _e747 = nbLevel_f((&param_66));
param_67 = _e657;
let _e759 = nbLevel_f((&param_67));
phi_3945_ = mix(_e744, (((mix(vec3<f32>(1f, 1f, 1f), (_e733 * 1.2f), vec3((0.2f + (0.7f * _e747)))) * mix(0.2f, 2.6f, smoothstep(0.05f, 0.95f, _e731))) * mix(0.7f, 1.05f, _e662)) * ((0.5f + (0.35f * _e453)) + (0.45f * _e759))), vec3(_e410));
}
let _e766 = phi_3945_;
phi_3946_ = _e766;
if _e576 {
phi_3946_ = (_e766 * mix(1f, (0.25f + (1.6f * _e731)), (_e422 * (1f - _e410))));
}
let _e774 = phi_3946_;
phi_3958_ = _e774;
if (_e412 > 0f) {
let _e781 = given.uKind[2i];
param_68 = _e657;
let _e786 = nbLevel_f((&param_68));
phi_3958_ = ((_e774 * mix(1f, 0.8f, _e412)) + (((_e501 * 0.35f) + ((((_e733 * _e781) * 0.5f) * (1f - _e731)) * (0.4f + _e786))) * _e412));
}
let _e793 = phi_3958_;
let _e811 = given.uHits;
let _e831 = (((_e793 + ((((_e521 * _e515) * (0.2f + (1.5f * _e662))) * exp((_e516 * -3.2f))) * (0.6f + (0.6f * _e453)))) + (((_e491 * smoothstep(2.5f, 5.5f, _e553)) * (0.3f + (0.7f * _e662))) * (((_e811 * 7f) * exp((_e497 * -11f))) + ((_e493 * 2.2f) * exp(-(pow(((sqrt(_e497) - ((1f - _e493) * 0.9f)) * 6f), 2f))))))) * exp((_e553 * -0.07f)));
phi_3978_ = _e831;
if _e498 {
phi_3978_ = mix(_e831, mix((_e501 * 0.95f), (_e831 * exp((_e553 * 0.07f))), vec3(exp((-(_e553) * (0.1f - (0.02f * _e398)))))), vec3(max(_e410, (0.7f * _e412))));
}
let _e847 = phi_3978_;
let _e856 = mix((_e637 * mix(0.45f, 0.9f, smoothstep(2.5f, 6.5f, _e553))), (_e637 * mix(0.75f, 0.97f, smoothstep(1.5f, 3f, _e553))), max(_e398, (0.5f * _e410)));
let _e859 = (_e544 + (_e847 * (_e546 * _e856)));
let _e861 = (_e546 * (1f - _e856));
if (_e861 < 0.03f) {
phi_4002_ = _e861;
phi_4001_ = _e859;
break;
}
phi_4013_ = _e859;
phi_4012_ = _e861;
}
let _e864 = phi_4013_;
let _e866 = phi_4012_;
local_10 = _e864;
local_11 = _e866;
continue;
} else {
break;
}
continuing {
let _e1101 = local_10;
phi_3988_ = _e1101;
let _e1104 = local_11;
phi_3976_ = _e1104;
phi_3930_ = (_e548 + 1i);
}
}
let _e869 = phi_4002_;
let _e871 = phi_4001_;
let _e873 = given.uHits;
let _e881 = star;
let _e882 = ro_1;
let _e883 = (_e881 - _e882);
let _e884 = dot(_e883, _e443);
let _e894 = (((1f - _e406) * (1f - (0.85f * _e412))) * (1f - (0.8f * _e410)));
let _e901 = (0.25f + (0.75f * _e869));
let _e906 = star2_;
let _e907 = (_e906 - _e882);
let _e908 = dot(_e907, _e443);
param_69 = (_e448 + vec2<f32>(3f, 3f));
param_70 = 14f;
param_71 = 1f;
let _e920 = nbStars_f((&param_69), (&param_70), (&param_71));
param_72 = 0.4f;
let _e921 = rot_f((&param_72));
param_73 = ((_e448 * _e921) + vec2<f32>(9f, 9f));
param_74 = 31f;
param_75 = 5f;
let _e924 = nbStars_f((&param_73), (&param_74), (&param_75));
let _e930 = given.uHigh;
let _e937 = slope[1u];
let _e942 = slope[1u];
let _e955 = (((((_e871 + ((((_e491 * _e873) * 0.012f) / vec3((_e497 + 0.006f))) * _e869)) + (((((vec3<f32>(0.8f, 0.9f, 1f) * _e894) * 0.004f) / vec3(((dot(_e883, _e883) - (_e884 * _e884)) + 0.0015f))) * _e901) * smoothstep(0.3f, 2f, _e884))) + ((((vec3<f32>(1f, 0.9f, 0.8f) * _e894) * 0.004f) / vec3(((dot(_e907, _e907) - (_e908 * _e908)) + 0.0015f))) * _e901)) + ((((((vec3<f32>(0.85f, 0.92f, 1f) * (_e869 * (_e920 + (0.6f * _e924)))) * (0.7f + (0.6f * _e930))) * (1f - _e410)) * (1f - ((0.8f * _e412) * smoothstep(0.35f, -0.1f, _e937)))) * (1f - (_e412 * smoothstep(-0.1f, -0.2f, _e942)))) * (1f - (smoothstep((_e508 * 2f), (_e508 * 0.95f), _e516) * _e515)))) + (_e501 * _e869));
phi_4006_ = _e955;
if (_e404 > 0f) {
phi_4006_ = (_e955 + (((_e521 * (_e515 * (0.06f + ((0.94f * _e869) * _e869)))) * ((1.5f * smoothstep((_e507 + 0.054f), (_e507 + 0.046f), _e516)) + (0.3f * exp((_e516 * -5f))))) * (0.75f + (0.35f * _e453))));
}
let _e977 = phi_4006_;
phi_4008_ = _e977;
if (_e427 > 0f) {
let _e980 = (*p_9)[0u];
let _e983 = side[0u];
let _e985 = ((_e980 * 1.1f) + (0.15f * _e983));
let _e988 = given.uKind[0i];
let _e989 = (_e988 * _e988);
let _e992 = max(_e410, _e412);
let _e994 = mix((_e989 * 0.05f), (_e501 * 0.45f), vec3(_e992));
let _e995 = (_e985 * 34f);
param_76 = (floor(_e995) + 3f);
let _e998 = hash11_f((&param_76));
let _e1004 = ((_e985 * 23f) + 0.4f);
param_77 = (floor(_e1004) + 51f);
let _e1007 = hash11_f((&param_77));
let _e1010 = abs((fract(_e1004) - 0.5f));
let _e1014 = (1f - (abs((fract(_e995) - 0.5f)) * 2f));
param_78 = vec2<f32>((_e985 * 2.1f), 9f);
let _e1028 = noise_f((&param_78));
param_79 = vec2<f32>((_e985 * 11f), 4f);
let _e1033 = noise_f((&param_79));
let _e1037 = (*p_9)[1u];
let _e1038 = (((-0.36f + (0.17f * _e1028)) + (0.03f * _e1033)) - _e1037);
param_80 = vec2<f32>(((_e985 * 1.3f) + 5f), 1f);
let _e1042 = noise_f((&param_80));
let _e1046 = (*p_9)[1u];
phi_4008_ = mix(mix(_e977, (_e994 + (_e871 * 0.2f)), vec3(((smoothstep(0f, 0.004f, _e1038) * _e427) * (1f - ((0.5f * smoothstep(0f, 0.25f, _e1038)) * _e992))))), ((_e989 * mix(0.02f, 0.07f, _e410)) + (_e994 * 0.04f)), vec3((smoothstep(0f, 0.004f, (((-0.52f + (0.2f * _e1042)) + max((((0.085f * (0.3f + _e998)) * _e1014) * (0.55f + (0.45f * _e1014))), (((0.11f * (0.2f + _e1007)) * (1f - (_e1010 * 2f))) * (1f - _e1010)))) - _e1046)) * _e427)));
}
let _e1068 = phi_4008_;
phi_4010_ = _e1068;
if (_e427 < 0f) {
let _e1071 = (*p_9);
param_81 = _e1071;
param_82 = 7f;
param_83 = (_e415 * 0.1f);
let _e1072 = nbSnow_f((&param_81), (&param_82), (&param_83));
let _e1073 = (*p_9);
param_84 = (_e1073 + vec2<f32>(3.3f, 3.3f));
param_85 = 15f;
param_86 = (_e415 * 0.075f);
let _e1076 = nbSnow_f((&param_84), (&param_85), (&param_86));
let _e1079 = (*p_9);
param_87 = (_e1079 + vec2<f32>(8.1f, 8.1f));
param_88 = 29f;
param_89 = (_e415 * 0.05f);
let _e1082 = nbSnow_f((&param_87), (&param_88), (&param_89));
phi_4010_ = mix(_e1068, ((vec3<f32>(0.5f, 0.5f, 0.5f) * mix((0.35f + _e453), 3.4f, _e410)) + (_e871 * 0.8f)), vec3(((clamp(((_e1072 + (0.8f * _e1076)) + (0.5f * _e1082)), 0f, 1f) * -(_e427)) * 0.8f)));
}
let _e1097 = phi_4010_;
return _e1097;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var phi_4095_: vec3<f32>;
var phi_3278_: bool;
var phi_4097_: vec3<f32>;
let _e315 = given.uVar;
if (_e315 < 0.5f) {
let _e317 = (*p_10);
param_90 = _e317;
let _e318 = nbSpace_f((&param_90));
phi_4095_ = _e318;
} else {
let _e319 = (*p_10);
param_91 = _e319;
let _e320 = nbRoom_f((&param_91));
phi_4095_ = _e320;
}
let _e322 = phi_4095_;
let _e323 = (_e315 > 0.5f);
phi_3278_ = _e323;
if _e323 {
let _e326 = given.uOwn[7i];
phi_3278_ = (_e326 < 0f);
}
let _e329 = phi_3278_;
phi_4097_ = _e322;
if _e329 {
let _e331 = given.uTime;
let _e333 = (*p_10);
param_92 = _e333;
param_93 = 6f;
param_94 = (_e331 * 0.07f);
let _e334 = nbSnow_f((&param_92), (&param_93), (&param_94));
let _e335 = (*p_10);
param_95 = (_e335 + vec2<f32>(3.3f, 3.3f));
param_96 = 13f;
param_97 = (_e331 * 0.055f);
let _e338 = nbSnow_f((&param_95), (&param_96), (&param_97));
let _e341 = (*p_10);
param_98 = (_e341 + vec2<f32>(8.1f, 8.1f));
param_99 = 27f;
param_100 = (_e331 * 0.04f);
let _e344 = nbSnow_f((&param_98), (&param_99), (&param_100));
let _e350 = given.uOwn[7i];
let _e356 = given.uOwn[1i];
phi_4097_ = (_e322 + (((_e322 * 1.6f) + vec3((0.04f * (1f + (4f * max(_e356, 0f)))))) * (clamp(((_e334 + (0.8f * _e338)) + (0.5f * _e344)), 0f, 1f) * -(_e350))));
}
let _e366 = phi_4097_;
param_101 = _e366;
let _e367 = screenOf_f((&param_101));
return _e367;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_102: f32;
var phi_4098_: f32;
let _e305 = given.uStand[0u];
param_102 = _e305;
let _e306 = rot_f((&param_102));
let _e307 = (*p_11);
(*p_11) = (_e306 * _e307);
let _e311 = given.uBend[0u];
if (_e311 > 1.5f) {
let _e313 = (6.2831855f / _e311);
let _e314 = (*p_11);
let _e315 = length(_e314);
if (_e315 > 0.00001f) {
let _e318 = (*p_11)[1u];
let _e320 = (*p_11)[0u];
phi_4098_ = atan2(_e318, _e320);
} else {
phi_4098_ = 0f;
}
let _e323 = phi_4098_;
let _e330 = abs(((_e323 - (floor((_e323 / _e313)) * _e313)) - (3.1415927f / _e311)));
(*p_11) = (vec2<f32>(cos(_e330), sin(_e330)) * _e315);
}
let _e337 = given.uBend[1u];
let _e339 = (*p_11);
let _e340 = (*p_11);
let _e345 = (*p_11);
(*p_11) = (_e345 * max(0.2f, (1f + ((0.55f * _e337) * dot(_e339, _e340)))));
let _e349 = given.uBend[2u];
let _e352 = (*p_11)[1u];
let _e355 = given.uTime;
let _e359 = (*p_11)[1u];
let _e367 = (*p_11)[0u];
let _e372 = (*p_11)[0u];
let _e381 = (*p_11);
(*p_11) = (_e381 + (vec2<f32>((sin(((_e352 * 9f) + (_e355 * 0.53f))) + (0.6f * sin(((_e359 * 21f) - (_e355 * 0.71f))))), (sin(((_e367 * 8f) - (_e355 * 0.47f))) + (0.6f * sin(((_e372 * 19f) + (_e355 * 0.67f)))))) * (0.02f * _e349)));
let _e383 = (*p_11);
let _e386 = given.uStand[3u];
let _e390 = given.uStand;
return ((_e383 / vec2(_e386)) + _e390.yz);
}
fn main_1() {
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec3<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: vec3<f32>;
var param_110: vec2<f32>;
var phi_3924_: vec2<f32>;
var phi_3925_: vec3<f32>;
let _e310 = gl_FragCoord_1[0u];
let _e313 = given.uRes[1u];
let _e315 = gl_FragCoord_1[1u];
let _e317 = gl_FragCoord_1;
let _e322 = vec4<f32>(_e310, (_e313 - _e315), _e317.z, _e317.w).xy;
let _e324 = given.uRes;
let _e328 = ((_e322 - (_e324 * 0.5f)) / vec2(_e313));
let _e330 = given.uSize;
let _e333 = (_e328 / vec2((0.5f + _e330)));
let _e335 = given.uWorld;
let _e336 = (_e335 > 0.5f);
phi_3924_ = _e333;
if _e336 {
param_103 = _e333;
let _e337 = worldStand_f((&param_103));
phi_3924_ = _e337;
}
let _e339 = phi_3924_;
param_104 = _e339;
let _e340 = render_f((&param_104));
let _e341 = max(_e340, vec3<f32>(0f, 0f, 0f));
phi_3925_ = _e341;
if _e336 {
param_105 = _e341;
param_106 = _e328;
let _e342 = worldColour_f((&param_105), (&param_106));
phi_3925_ = _e342;
}
let _e344 = phi_3925_;
param_107 = _e344;
let _e346 = given.uHue;
param_108 = _e346;
let _e347 = hueShift_f((&param_107), (&param_108));
param_109 = _e347;
let _e348 = grade_f((&param_109));
let _e350 = given.uTime;
param_110 = (_e322 + vec2((fract(_e350) * 91.7f)));
let _e355 = hash21_f((&param_110));
let _e360 = clamp((_e348 + vec3(((_e355 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e360.x, _e360.y, _e360.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
