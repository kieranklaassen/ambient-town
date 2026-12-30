struct Pin {
h: f32,
hue: vec3<f32>,
loud: f32,
ring: f32,
off: vec2<f32>,
s: f32,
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
var<private> prN: vec2<f32>;
@group(0) @binding(0)
var<storage> given: U;
var<private> prG: f32;
var<private> prOther: bool;
var<private> prSun: vec3<f32>;
var<private> prSteps: i32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e299 = (*p);
(*p) = fract((_e299 * vec2<f32>(105.354f, 406.228f)));
let _e302 = (*p);
let _e303 = (*p);
let _e306 = (*p);
(*p) = (_e306 + vec2(dot(_e302, (_e303 + vec2<f32>(47.04f, 47.04f)))));
let _e310 = (*p)[0u];
let _e312 = (*p)[1u];
return fract((_e310 * _e312));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e299 = (*c);
let _e307 = (*c)[2u];
let _e311 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e299.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e311)) * _e307);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e301 = (*c_1);
let _e306 = (*c_1);
let _e312 = (*c_1)[2u];
let _e314 = (*c_1)[1u];
let _e317 = mix(vec4<f32>(_e301.z, _e301.y, -1f, 0.6666667f), vec4<f32>(_e306.y, _e306.z, 0f, -0.33333334f), vec4(step(_e312, _e314)));
q = _e317;
let _e320 = (*c_1)[0u];
let _e325 = (*c_1)[0u];
let _e330 = q[0u];
let _e331 = (*c_1)[0u];
r = mix(vec4<f32>(_e317.x, _e317.y, _e317.w, _e320), vec4<f32>(_e325, _e317.y, _e317.z, _e317.x), vec4(step(_e330, _e331)));
let _e336 = r[0u];
let _e338 = r[3u];
let _e340 = r[1u];
let _e342 = (_e336 - min(_e338, _e340));
let _e344 = r[2u];
let _e345 = r[3u];
let _e346 = r[1u];
let _e353 = r[0u];
let _e356 = r[0u];
return vec3<f32>(abs((_e344 + ((_e345 - _e346) / ((6f * _e342) + 0.000001f)))), (_e342 / (_e353 + 0.000001f)), _e356);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4919_: bool;
let _e303 = given.uCalm;
let _e304 = (_e303 <= 0f);
phi_4919_ = _e304;
if _e304 {
let _e306 = given.uPull;
phi_4919_ = (_e306 <= 0f);
}
let _e309 = phi_4919_;
if _e309 {
let _e310 = (*c_2);
return _e310;
}
let _e311 = (*c_2);
param = _e311;
let _e312 = gradeToHsv_f((&param));
h = _e312;
let _e314 = given.uArcMid;
let _e316 = given.uArcWide;
let _e318 = h[0u];
let _e326 = h[1u];
let _e329 = h[2u];
param_1 = vec3<f32>(fract((_e314 + (_e316 * sin((6.2831855f * (_e318 - 0.32f)))))), (_e326 * 0.9f), _e329);
let _e331 = gradeToRgb_f((&param_1));
let _e332 = (*c_2);
let _e334 = given.uPull;
(*c_2) = mix(_e332, _e331, vec3(_e334));
let _e337 = (*c_2);
let _e339 = (*c_2);
(*c_2) = mix(_e339, vec3(dot(_e337, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e303));
let _e343 = min(_e303, 0.5f);
let _e344 = (*c_2);
return ((_e344 * (1f - (0.2f * _e343))) + vec3((0.024f * _e343)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e300 = (*turn);
let _e301 = (_e300 * 6.2831855f);
let _e302 = cos(_e301);
let _e303 = (*c_3);
let _e305 = (*c_3);
let _e310 = (*c_3);
return (((_e303 * _e302) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e305) * sin(_e301))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e310)) * (1f - _e302)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e299 = (*c_4);
return dot(_e299, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5450_: f32;
var phi_5451_: vec3<f32>;
var phi_5452_: f32;
let _e303 = (*c_5);
let _e307 = given.uTouch[0u];
(*c_5) = (min(_e303, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e307)));
let _e311 = (*c_5);
let _e314 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e311, vec3((1f + (select(1.1f, 0.7f, (_e314 < 0f)) * _e314)))), vec3<f32>(0f, 0f, 0f));
let _e322 = (*c_5);
param_2 = _e322;
let _e323 = worldLight_f((&param_2));
let _e326 = given.uTouch[3u];
phi_5450_ = _e323;
if (_e326 > 0f) {
let _e328 = (*c_5);
(*c_5) = max((_e328 + vec3((_e326 * (1f - (2f * min(_e323, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e336 = (*c_5);
param_3 = _e336;
let _e337 = worldLight_f((&param_3));
phi_5450_ = _e337;
}
let _e339 = phi_5450_;
let _e341 = given.uToned;
if (_e341 > 0f) {
let _e343 = clamp(_e339, 0f, 1f);
if (_e343 < 0.5f) {
let _e347 = given.uTones[0i];
let _e350 = given.uTones[1i];
phi_5451_ = mix(_e347, _e350, vec3(smoothstep(0f, 0.5f, _e343)));
} else {
let _e356 = given.uTones[1i];
let _e359 = given.uTones[2i];
phi_5451_ = mix(_e356, _e359, vec3(smoothstep(0.5f, 1f, _e343)));
}
let _e364 = phi_5451_;
let _e365 = (*c_5);
(*c_5) = mix(_e365, _e364, vec3(_e341));
}
let _e368 = (*c_5);
param_4 = _e368;
let _e369 = worldLight_f((&param_4));
let _e371 = (*c_5);
let _e374 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e369), _e371, vec3((1f + (select(1.2f, 1f, (_e374 < 0f)) * _e374)))), vec3<f32>(0f, 0f, 0f));
let _e384 = given.uMist[3u];
if (_e384 > 0f) {
let _e387 = (*p_1)[1u];
let _e389 = clamp((0.5f + _e387), 0f, 1f);
let _e391 = given.uMistFrom;
if (_e391 < 0f) {
phi_5452_ = mix(1f, (1f - _e389), -(_e391));
} else {
phi_5452_ = mix(1f, _e389, _e391);
}
let _e398 = phi_5452_;
let _e399 = (*c_5);
let _e401 = given.uMist;
(*c_5) = mix(_e399, _e401.xyz, vec3(clamp((_e384 * mix(1f, (1.4f * _e398), abs(_e391))), 0f, 1f)));
}
let _e410 = (*c_5);
let _e412 = given.uEdge;
let _e413 = (*p_1);
return (_e410 * (1f - (_e412 * smoothstep(0.3f, 1.05f, length((_e413 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e299 = (*c_6);
(*c_6) = max(_e299, vec3<f32>(0f, 0f, 0f));
let _e302 = (*c_6)[0u];
let _e304 = (*c_6)[1u];
let _e306 = (*c_6)[2u];
let _e308 = max(_e302, max(_e304, _e306));
let _e311 = (1f + _e308);
let _e313 = (*c_6);
(*c_6) = (_e313 * ((1f + (_e308 * 0.1f)) / _e311));
let _e315 = (*c_6);
(*c_6) = mix(_e315, vec3((_e308 / _e311)), vec3(clamp(((_e308 * 0.12f) - 0.1f), 0f, 1f)));
let _e323 = (*c_6);
return pow(_e323, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e304 = (*p_2);
let _e305 = floor(_e304);
let _e306 = (*p_2);
let _e307 = fract(_e306);
f = ((_e307 * _e307) * (vec2<f32>(3f, 3f) - (_e307 * 2f)));
param_5 = _e305;
let _e312 = hash21_f((&param_5));
param_6 = (_e305 + vec2<f32>(1f, 0f));
let _e314 = hash21_f((&param_6));
let _e316 = f[0u];
param_7 = (_e305 + vec2<f32>(0f, 1f));
let _e319 = hash21_f((&param_7));
param_8 = (_e305 + vec2<f32>(1f, 1f));
let _e321 = hash21_f((&param_8));
let _e322 = f[0u];
let _e325 = f[1u];
return mix(mix(_e312, _e314, _e316), mix(_e319, _e321, _e322), _e325);
}
fn prSky_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e301 = given.uKind[1i];
let _e305 = (*rd)[1u];
let _e311 = given.uLevel;
let _e315 = (*rd);
let _e316 = prSun;
return ((mix(vec3<f32>(0.9f, 0.87f, 0.82f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e301 * 0.5f)), vec3((smoothstep(-0.05f, 0.6f, _e305) * 0.7f))) * (1.05f + (0.1f * _e311))) + (vec3<f32>(0.5f, 0.4f, 0.25f) * pow(clamp(dot(_e315, _e316), 0f, 1f), 12f)));
}
fn prRoom_f(r_1: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec3<f32>;
let _e303 = given.uOwn[2i];
let _e305 = (*r_1);
let _e306 = prSun;
let _e308 = clamp(dot(_e305, _e306), 0f, 1f);
let _e310 = (*r_1)[1u];
let _e314 = (*r_1)[1u];
let _e316 = abs((_e314 - 0.15f));
let _e323 = (*r_1);
param_9 = _e323;
let _e324 = prSky_f((&param_9));
let _e327 = (*r_1)[1u];
let _e342 = (*hue);
return (((mix((mix(vec3<f32>(0.015f, 0.02f, 0.03f), vec3<f32>(0.2f, 0.24f, 0.3f), vec3(smoothstep(0f, 0.9f, _e310))) + ((vec3<f32>(0.9f, 0.82f, 0.72f) * exp((_e316 * -8f))) * 0.7f)), _e324, vec3(max(_e303, 0f))) * mix(1f, 0.25f, smoothstep(0.12f, -0.25f, _e327))) + ((vec3<f32>(1f, 0.93f, 0.82f) * ((pow(_e308, 24f) * 1.2f) + (pow(_e308, 200f) * 5f))) * (1f - max(-(_e303), 0f)))) + (_e342 * 0.12f));
}
fn prDye_f(d: ptr<function, Pin>, id: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_10: vec2<f32>;
let _e303 = given.uKind[0i];
let _e306 = given.uKind[2i];
let _e308 = (*id)[0u];
let _e310 = prN[0u];
let _e316 = (*id)[1u];
param_10 = (vec2<f32>((_e308 - (floor((_e308 / _e310)) * _e310)), _e316) + vec2<f32>(3f, 3f));
let _e319 = hash21_f((&param_10));
let _e324 = (*d).hue;
let _e326 = (*d).loud;
return mix((mix(_e303, _e306, vec3(_e319)) * 0.7f), _e324, vec3(smoothstep(0.02f, 0.3f, _e326)));
}
fn prGround_f() -> vec3<f32> {
let _e300 = given.uKind[2i];
return mix(vec3<f32>(0.8f, 0.77f, 0.72f), ((_e300 * 0.95f) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3<f32>(0.85f, 0.85f, 0.85f));
}
fn around_f(d_1: ptr<function, vec3<f32>>, below: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_11: vec3<f32>;
var phi_2685_: bool;
let _e301 = prSun;
let _e302 = (*d_1);
let _e304 = clamp(dot(_e302, _e301), 0f, 1f);
let _e305 = (_e304 * _e304);
let _e306 = (_e305 * _e305);
let _e307 = (_e306 * _e306);
let _e308 = (_e307 * _e307);
let _e311 = given.uOwn[2i];
let _e312 = (_e311 != 0f);
phi_2685_ = _e312;
if !(_e312) {
let _e316 = given.uOwn[7i];
phi_2685_ = (_e316 < 0f);
}
let _e319 = phi_2685_;
if _e319 {
let _e322 = given.uOwn[7i];
let _e341 = (*below);
let _e343 = (*d_1)[1u];
let _e351 = prGround_f();
let _e353 = (*d_1)[1u];
let _e359 = (*d_1);
param_11 = _e359;
let _e360 = prSky_f((&param_11));
let _e362 = (*d_1)[1u];
return ((((vec3<f32>(1f, 0.94f, 0.85f) * ((((((_e308 * _e308) * _e308) * _e308) * 7f) + (_e308 * 0.12f)) + ((max(-(_e322), 0f) * smoothstep(0.86f, 0.93f, _e304)) * 1.6f))) * (1f - max(-(_e311), 0f))) + ((_e341 * clamp(((_e343 * -1.5f) + 0.2f), 0f, 1f)) * 0.7f)) + (mix(((_e351 * 0.5f) * (1f - (0.4f * clamp(-(_e353), 0f, 1f)))), (_e360 * 0.85f), vec3(smoothstep(-0.1f, 0.1f, _e362))) * max(_e311, 0f)));
}
let _e375 = (*below);
let _e377 = (*d_1)[1u];
return ((vec3<f32>(1f, 0.94f, 0.85f) * (((((_e308 * _e308) * _e308) * _e308) * 7f) + (_e308 * 0.12f))) + ((_e375 * clamp(((_e377 * -1.5f) + 0.2f), 0f, 1f)) * 0.7f));
}
fn bump_f(x: ptr<function, f32>) -> f32 {
let _e299 = (*x);
let _e300 = (*x);
(*x) = clamp((1f - (_e299 * _e300)), 0f, 1f);
let _e304 = (*x);
let _e305 = (*x);
return (_e304 * _e305);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_245_: bool;
var phi_252_: bool;
var phi_259_: bool;
let _e300 = (*uv)[0u];
let _e301 = (_e300 < 0f);
phi_245_ = _e301;
if !(_e301) {
let _e303 = (*uv)[0u];
phi_245_ = (_e303 > 1f);
}
let _e306 = phi_245_;
phi_252_ = _e306;
if !(_e306) {
let _e309 = (*uv)[1u];
phi_252_ = (_e309 < 0f);
}
let _e312 = phi_252_;
phi_259_ = _e312;
if !(_e312) {
let _e315 = (*uv)[1u];
phi_259_ = (_e315 > 1f);
}
let _e318 = phi_259_;
if _e318 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e319 = (*uv);
let _e320 = textureSample(uMapT, uMapS, _e319);
return _e320;
}
fn pinAt_f(id_1: ptr<function, vec2<f32>>) -> Pin {
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_12: vec2<f32>;
var d_2: Pin;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var phi_5093_: f32;
var phi_5092_: f32;
var phi_544_: bool;
var phi_552_: bool;
var phi_558_: bool;
var phi_778_: bool;
let _e312 = (*id_1)[0u];
let _e315 = prN[0u];
let _e319 = (*id_1)[1u];
let _e322 = prN[1u];
let _e325 = vec2<f32>(fract(((_e312 + 0.5f) / _e315)), (1f - ((_e319 + 0.5f) / _e322)));
uv_1 = _e325;
param_12 = _e325;
let _e326 = piece_f((&param_12));
m = _e326;
let _e328 = m[3u];
let _e330 = given.uEnergy;
d_2.loud = clamp((_e328 * (0.6f + (0.6f * _e330))), 0f, 1f);
let _e337 = m[3u];
d_2.hue = (_e326.xyz / vec3(max(_e337, 0.001f)));
let _e342 = d_2.hue;
let _e345 = d_2.hue;
d_2.hue = max(mix(vec3(dot(_e342, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e345, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e349 = uv_1[0u];
let _e351 = given.uLoop;
let _e355 = (fract(((_e349 - _e351) + 0.5f)) - 0.5f);
param_13 = (_e355 * 5.2799997f);
let _e358 = bump_f((&param_13));
let _e359 = (*id_1)[1u];
let _e361 = prG;
let _e365 = length(vec2<f32>((_e355 * 48f), (((_e359 + 0.5f) / _e361) - 10.8f)));
let _e367 = given.uHits;
let _e371 = given.uCue;
phi_5093_ = 0f;
phi_5092_ = 0f;
if ((_e367 + _e371) > 0.001f) {
let _e376 = (_e365 - ((1f - _e367) * 20f));
param_14 = (_e376 * 0.55f);
let _e378 = bump_f((&param_14));
let _e380 = (0.7f * _e371);
let _e381 = (_e365 - ((1f - _e371) * 30f));
param_15 = (_e381 * 0.4f);
let _e383 = bump_f((&param_15));
param_16 = ((_e376 + 2f) * 0.5f);
let _e388 = bump_f((&param_16));
param_17 = ((_e381 + 2.6f) * 0.4f);
let _e392 = bump_f((&param_17));
phi_5093_ = ((_e367 * _e388) + (_e380 * _e392));
phi_5092_ = ((_e367 * _e378) + (_e380 * _e383));
}
let _e396 = phi_5093_;
let _e398 = phi_5092_;
d_2.ring = _e398;
let _e400 = d_2.loud;
let _e402 = d_2.loud;
d_2.h = (0.22f + (((3.4f * _e400) * sqrt(_e402)) * (0.4f + (0.6f * _e358))));
let _e410 = d_2.h;
d_2.h = ((_e410 * (1f - (0.75f * _e396))) + (1.1f * _e398));
let _e416 = prOther;
phi_544_ = _e416;
if !(_e416) {
let _e420 = given.uOwn[2i];
phi_544_ = (_e420 != 0f);
}
let _e423 = phi_544_;
phi_552_ = _e423;
if !(_e423) {
let _e427 = given.uOwn[6i];
phi_552_ = (_e427 != 0f);
}
let _e430 = phi_552_;
phi_558_ = _e430;
if _e430 {
phi_558_ = (_e367 > 0.001f);
}
let _e433 = phi_558_;
if _e433 {
let _e440 = d_2.ring;
d_2.ring = (_e440 + ((0.55f * _e367) * exp(((-(_e365) * _e365) * 0.012f))));
}
d_2.off = vec2<f32>(0f, 0f);
d_2.s = 1f;
let _e444 = prOther;
if _e444 {
let _e445 = (*id_1)[0u];
let _e446 = prN[0u];
let _e451 = (*id_1)[1u];
let _e452 = vec2<f32>((_e445 - (floor((_e445 / _e446)) * _e446)), _e451);
let _e455 = given.uOwn[5i];
if (_e455 > 0f) {
let _e457 = d_2.h;
let _e458 = d_2.loud;
d_2.h = mix(_e457, (((0.2f + (2.5f * (1f - smoothstep(0f, 0.75f, (_e458 * (0.6f + (0.4f * _e358))))))) * (1f - (0.6f * _e396))) + (0.8f * _e398)), _e455);
}
if (_e455 < 0f) {
let _e473 = (*id_1)[0u];
let _e475 = prN[0u];
let _e478 = (*id_1)[1u];
let _e480 = prG;
let _e484 = given.uTime;
let _e488 = (*id_1)[0u];
let _e490 = prN[0u];
let _e493 = (*id_1)[1u];
let _e495 = prG;
let _e508 = d_2.h;
d_2.h = (_e508 + ((_e455 * -1.1f) * (1f + ((sin((((6.2831855f * ((3f * _e473) / _e475)) + ((0.21f * _e478) / _e480)) - (_e484 * 0.22f))) + (0.5f * sin((((6.2831855f * ((5f * _e488) / _e490)) - ((0.33f * _e493) / _e495)) - (_e484 * 0.31f))))) * 0.66f))));
}
let _e512 = given.uOwn[3i];
if (_e512 > 0f) {
param_18 = _e452;
let _e514 = hash21_f((&param_18));
param_19 = (_e452 + vec2<f32>(41.3f, 41.3f));
let _e516 = hash21_f((&param_19));
param_20 = (_e452 + vec2<f32>(7.9f, 7.9f));
let _e518 = hash21_f((&param_20));
d_2.s = mix(1f, ((0.35f + (0.65f * _e514)) * smoothstep(0.1f, 0.3f, _e516)), _e512);
let _e530 = d_2.s;
d_2.off = ((((vec2<f32>(_e518, fract(((_e514 * 37f) + _e516))) - vec2<f32>(0.5f, 0.5f)) * 2f) * (0.49f - (0.4f * _e530))) * _e512);
let _e540 = d_2.h;
d_2.h = (_e540 * mix(1f, ((0.45f + (0.95f * _e518)) * smoothstep(0.05f, 0.25f, _e516)), _e512));
}
let _e543 = given.uVar;
let _e545 = prG;
let _e547 = d_2.h;
d_2.h = (_e547 * select(1f, _e545, (_e543 < 0.5f)));
}
let _e550 = uv_1[1u];
let _e551 = (_e550 < 0f);
phi_778_ = _e551;
if !(_e551) {
let _e553 = uv_1[1u];
phi_778_ = (_e553 > 1f);
}
let _e556 = phi_778_;
if _e556 {
d_2.h = 0f;
}
let _e557 = d_2;
return _e557;
}
fn beadBed_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var sc: vec3<f32>;
var inv: vec3<f32>;
var param_21: vec3<f32>;
var id_2: vec2<f32>;
var stp: vec2<f32>;
var tMax: vec2<f32>;
var tDel: vec2<f32>;
var d_3: Pin;
var param_22: vec2<f32>;
var c_7: vec3<f32>;
var rdW: vec3<f32>;
var P2_: vec3<f32>;
var rout: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var Nw: vec3<f32>;
var param_27: Pin;
var param_28: vec2<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec2<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var Q: vec3<f32>;
var cell: vec2<f32>;
var param_34: vec2<f32>;
var phi_5231_: f32;
var phi_5233_: f32;
var phi_5234_: f32;
var phi_5235_: f32;
var phi_5412_: vec3<f32>;
var phi_2983_: bool;
var phi_5245_: f32;
var phi_5244_: f32;
var phi_3017_: bool;
var phi_3018_: bool;
var phi_5304_: vec3<f32>;
var phi_5281_: f32;
var phi_5246_: i32;
var phi_5247_: f32;
var phi_5248_: vec3<f32>;
var phi_5249_: vec3<f32>;
var phi_3257_: bool;
var phi_5257_: f32;
var phi_5259_: vec3<f32>;
var phi_5261_: vec3<f32>;
var phi_5265_: vec3<f32>;
var phi_3458_: bool;
var phi_3465_: bool;
var phi_3502_: bool;
var phi_5266_: vec3<f32>;
var phi_5267_: vec3<f32>;
var phi_5268_: vec3<f32>;
var phi_5269_: vec3<f32>;
var phi_5292_: vec3<f32>;
var phi_5291_: vec3<f32>;
var phi_5393_: vec3<f32>;
var phi_5385_: f32;
var phi_3817_: bool;
var phi_3829_: bool;
var phi_3830_: bool;
var phi_5376_: vec3<f32>;
var phi_5379_: vec3<f32>;
var phi_5387_: vec3<f32>;
var phi_5406_: f32;
var phi_5396_: vec3<f32>;
var phi_5405_: f32;
var phi_5395_: vec3<f32>;
var local: vec3<f32>;
var local_1: f32;
let _e328 = (*rd_1);
let _e332 = (*rd_1);
(*rd_1) = (_e332 + (step(abs(_e328), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e335 = given.uHits;
let _e337 = given.uCue;
let _e340 = (0.9f * max(_e335, (0.7f * _e337)));
let _e342 = (_e340 + 0.95f);
let _e345 = given.uOwn[2i];
let _e346 = max(_e345, 0f);
let _e348 = max(-(_e345), 0f);
let _e351 = given.uOwn[3i];
let _e353 = max(-(_e351), 0f);
sc = vec3<f32>(1f, 1f, 1f);
let _e354 = prOther;
phi_5233_ = _e342;
if _e354 {
let _e359 = given.uOwn[1i];
if (_e359 > 0f) {
phi_5231_ = (1f + (1.3f * _e359));
} else {
phi_5231_ = (1f + (0.62f * _e359));
}
let _e366 = phi_5231_;
let _e376 = ((1f - (0.1f * max(_e359, 0f))) + (0.12f * max(-(_e359), 0f)));
sc = (vec3<f32>((1f + (0.16f * _e353)), _e366, (1f - (0.45f * _e353))) * vec3<f32>(_e376, 1f, _e376));
let _e380 = sc[1u];
let _e386 = given.uOwn[5i];
phi_5233_ = (((_e342 + (0.9f * (_e380 - 1f))) + (2.1f * max(-(_e386), 0f))) + (2.4f * max(_e386, 0f)));
}
let _e395 = phi_5233_;
let _e396 = (*rd_1);
let _e397 = (vec3<f32>(1f, 1f, 1f) / _e396);
inv = _e397;
let _e399 = (*ro)[1u];
let _e402 = inv[1u];
let _e403 = ((_e395 - _e399) * _e402);
let _e404 = (*ro)[1u];
let _e406 = inv[1u];
let _e407 = (-(_e404) * _e406);
let _e409 = (*ro)[2u];
let _e412 = inv[2u];
let _e413 = (-(_e409) * _e412);
let _e415 = prN[1u];
let _e416 = (*ro)[2u];
let _e418 = inv[2u];
let _e419 = ((_e415 - _e416) * _e418);
let _e420 = (_e346 > 0f);
phi_5412_ = vec3<f32>(0f, 0f, 0f);
if _e420 {
let _e422 = (*rd_1)[1u];
if (_e422 < -0.001f) {
let _e424 = (*ro)[1u];
let _e426 = inv[1u];
phi_5234_ = (-(_e424) * _e426);
} else {
phi_5234_ = 1000f;
}
let _e429 = phi_5234_;
let _e431 = (*rd_1)[0u];
let _e432 = (*rd_1)[1u];
let _e435 = (*rd_1)[2u];
param_21 = vec3<f32>(_e431, max(_e432, 0f), _e435);
let _e437 = prSky_f((&param_21));
let _e438 = prGround_f();
let _e440 = (*rd_1)[1u];
if (_e440 < 0f) {
let _e444 = prG;
phi_5235_ = exp(((_e429 * -0.016f) / _e444));
} else {
phi_5235_ = 0f;
}
let _e448 = phi_5235_;
phi_5412_ = (mix(_e437, (_e438 * 0.95f), vec3(_e448)) * _e346);
}
let _e453 = phi_5412_;
let _e456 = given.uOwn[4i];
let _e457 = (_e456 < 0f);
phi_2983_ = _e457;
if _e457 {
let _e459 = (*rd_1)[1u];
phi_2983_ = (_e459 > 0f);
}
let _e462 = phi_2983_;
phi_5245_ = _e407;
phi_5244_ = _e403;
if _e462 {
phi_5245_ = _e403;
phi_5244_ = _e407;
}
let _e464 = phi_5245_;
let _e466 = phi_5244_;
let _e469 = max(max(_e466, min(_e413, _e419)), 0f);
let _e471 = min(_e464, max(_e413, _e419));
let _e472 = (_e471 <= _e469);
phi_3018_ = _e472;
if !(_e472) {
let _e475 = (*rd_1)[1u];
let _e476 = (_e475 > -0.001f);
phi_3017_ = _e476;
if _e476 {
phi_3017_ = (_e456 >= 0f);
}
let _e479 = phi_3017_;
phi_3018_ = _e479;
}
let _e481 = phi_3018_;
if _e481 {
return (_e453 * 1.9f);
}
let _e483 = (*ro);
let _e484 = (*rd_1);
let _e489 = floor((_e483 + (_e484 * (_e469 + 0.001f))).xz);
id_2 = _e489;
let _e490 = (*rd_1);
let _e492 = sign(_e490.xz);
stp = _e492;
let _e495 = (*ro);
let _e498 = _e397.xz;
tMax = (((_e489 + max(_e492, vec2<f32>(0f, 0f))) - _e495.xz) * _e498);
tDel = abs(_e498);
phi_5304_ = vec3<f32>(0f, 0f, 0f);
phi_5281_ = 0f;
phi_5246_ = 0i;
loop {
let _e502 = phi_5304_;
let _e504 = phi_5281_;
let _e506 = phi_5246_;
let _e507 = prSteps;
phi_5405_ = _e504;
phi_5395_ = _e502;
if (_e506 < _e507) {
let _e509 = id_2;
param_22 = _e509;
let _e510 = pinAt_f((&param_22));
d_3 = _e510;
let _e512 = d_3.loud;
let _e514 = d_3.h;
let _e515 = (_e514 - 0.22f);
let _e524 = d_3.ring;
let _e526 = ((_e512 * (0.6f + (0.4f * sqrt(clamp((_e515 * 0.58823526f), 0f, 1f))))) + (0.6f * _e524));
let _e530 = (0.2f + (0.23f * sqrt(clamp(_e526, 0f, 1f))));
let _e531 = d_3.ring;
let _e532 = (0.5f * _e531);
let _e533 = prOther;
phi_5247_ = _e530;
if _e533 {
let _e535 = d_3.s;
phi_5247_ = (_e530 * _e535);
}
let _e538 = phi_5247_;
let _e540 = id_2[0u];
let _e544 = id_2[1u];
c_7 = vec3<f32>((_e540 + 0.5f), (_e538 + _e532), (_e544 + 0.5f));
let _e547 = (*ro);
let _e548 = (*rd_1);
rdW = _e548;
let _e549 = prOther;
if _e549 {
let _e550 = id_2[0u];
let _e554 = d_3.off[0u];
let _e557 = sc[1u];
let _e560 = id_2[1u];
let _e564 = d_3.off[1u];
c_7 = vec3<f32>(((_e550 + 0.5f) + _e554), ((_e538 * _e557) + _e532), ((_e560 + 0.5f) + _e564));
let _e569 = given.uOwn[5i];
if (_e569 > 0f) {
let _e572 = d_3.loud;
let _e574 = d_3.loud;
let _e577 = c_7[1u];
c_7[1u] = (_e577 + (((_e569 * 2.4f) * _e572) * _e574));
}
if (_e569 < 0f) {
let _e580 = d_3.h;
let _e582 = d_3.loud;
let _e584 = d_3.loud;
let _e587 = d_3.ring;
let _e594 = c_7[1u];
c_7[1u] = (_e594 + (max(((_e580 - 0.22f) - ((((3.4f * _e582) * sqrt(_e584)) + _e587) * 0.8f)), 0f) * 0.6f));
}
}
let _e597 = d_3.hue;
let _e600 = d_3.ring;
let _e603 = (((_e597 * _e526) * 2.6f) + ((vec3<f32>(1f, 0.9f, 0.8f) * _e600) * 0.5f));
let _e604 = d_3.hue;
let _e605 = (_e604 * _e526);
let _e606 = prOther;
if _e606 {
let _e607 = c_7;
let _e609 = sc;
phi_5248_ = (_e607 + ((_e547 - _e607) / _e609));
} else {
phi_5248_ = _e547;
}
let _e613 = phi_5248_;
let _e614 = prOther;
if _e614 {
let _e615 = sc;
phi_5249_ = normalize((_e548 / _e615));
} else {
phi_5249_ = _e548;
}
let _e619 = phi_5249_;
let _e620 = c_7;
let _e621 = (_e620 - _e613);
let _e622 = dot(_e621, _e619);
let _e625 = (dot(_e621, _e621) - (_e622 * _e622));
let _e628 = prOther;
phi_3257_ = _e628;
if _e628 {
phi_3257_ = ((_e538 < 0.02f) || (_e622 < 0f));
}
let _e633 = phi_3257_;
phi_5257_ = sqrt(max(_e625, 0f));
if _e633 {
phi_5257_ = 9f;
}
let _e635 = phi_5257_;
let _e639 = given.uRes[1u];
let _e641 = (0.008f + ((_e622 * 1.1f) / _e639));
let _e644 = smoothstep((_e538 + _e641), (_e538 - _e641), _e635);
phi_5393_ = _e502;
phi_5385_ = _e504;
if (_e644 > 0f) {
let _e646 = (_e538 * _e538);
let _e655 = (_e538 * 0.992f);
if (_e635 > _e655) {
let _e657 = c_7;
phi_5259_ = ((_e657 - (_e613 + (_e619 * _e622))) * (1f - (_e655 / _e635)));
} else {
phi_5259_ = vec3<f32>(0f, 0f, 0f);
}
let _e665 = phi_5259_;
let _e666 = ((_e613 + (_e619 * (_e622 - sqrt(max((_e646 - min(_e625, (_e646 * 0.985f))), 0f))))) + _e665);
let _e667 = c_7;
let _e669 = normalize((_e666 - _e667));
let _e672 = clamp(-(dot(_e669, _e619)), 0f, 1f);
let _e673 = (1f - _e672);
let _e675 = (0.96f * pow(_e673, 5f));
let _e676 = (0.04f + _e675);
let _e679 = given.uOwn[6i];
let _e681 = (abs(_e679) < 1f);
phi_5265_ = vec3<f32>(0f, 0f, 0f);
if _e681 {
let _e682 = refract(_e619, _e669, 0.6666667f);
let _e689 = (_e666 + (_e682 * ((2f * _e538) * clamp(-(dot(_e669, _e682)), 0f, 1f))));
P2_ = _e689;
let _e690 = c_7;
let _e694 = refract(_e682, -(normalize((_e689 - _e690))), 1.5f);
rout = _e694;
let _e696 = rout[1u];
phi_5261_ = vec3<f32>(0f, 0f, 0f);
if (_e696 < -0.01f) {
let _e699 = P2_[1u];
let _e701 = rout[1u];
let _e706 = c_7;
let _e709 = length(((_e689 + (_e694 * (-(_e699) / _e701))).xz - _e706.xz));
phi_5261_ = (_e603 * ((1.5f * exp(((-(_e709) * _e709) * 10f))) + (1.6f * smoothstep(0.2f, 0.1f, _e709))));
}
let _e720 = phi_5261_;
param_23 = _e694;
param_24 = _e605;
let _e721 = around_f((&param_23), (&param_24));
let _e724 = d_3.hue;
param_25 = reflect(_e619, _e669);
param_26 = _e605;
let _e731 = around_f((&param_25), (&param_26));
phi_5265_ = ((((_e720 + (_e721 * 0.12f)) + ((_e724 * _e526) * 0.035f)) * (0.96f - _e675)) + (_e731 * _e676));
}
let _e735 = phi_5265_;
let _e736 = (_e679 != 0f);
phi_3458_ = _e736;
if !(_e736) {
phi_3458_ = (_e345 != 0f);
}
let _e740 = phi_3458_;
phi_3465_ = _e740;
if !(_e740) {
let _e744 = given.uOwn[7i];
phi_3465_ = (_e744 > 0f);
}
let _e747 = phi_3465_;
phi_5291_ = _e735;
if _e747 {
let _e748 = sc;
let _e750 = normalize((_e669 / _e748));
Nw = _e750;
let _e751 = reflect(_e548, _e750);
param_27 = _e510;
let _e752 = id_2;
param_28 = _e752;
let _e753 = prDye_f((&param_27), (&param_28));
let _e754 = prSun;
let _e757 = Nw[1u];
let _e760 = (0.4f + (0.6f * smoothstep(-0.9f, 0.5f, _e757)));
phi_3502_ = _e420;
if _e420 {
phi_3502_ = _e681;
}
let _e762 = phi_3502_;
phi_5266_ = _e735;
if _e762 {
let _e763 = prGround_f();
let _e771 = prSun;
let _e772 = dot(_e669, _e771);
param_29 = _e751;
param_30 = _e605;
let _e785 = around_f((&param_29), (&param_30));
let _e788 = prSun;
let _e801 = given.uKind[4i];
let _e805 = d_3.ring;
phi_5266_ = mix(mix(_e735, ((((((mix((_e763 * 0.9f), (_e753 * 1.15f), vec3((0.35f + (0.5f * smoothstep(0f, 0.5f, _e526))))) * (0.4f + (0.75f * clamp(((_e772 * -0.8f) + 0.35f), 0f, 1f)))) * (0.55f + (0.45f * _e672))) * (0.96f - _e675)) + (_e785 * _e676)) + ((vec3<f32>(1f, 0.96f, 0.9f) * pow(clamp(dot(_e751, _e788), 0f, 1f), 90f)) * 2f)) + (_e603 * 0.12f)), vec3(_e346)), (_e801 * (0.5f + (0.5f * _e672))), vec3((clamp((_e805 * 0.6f), 0f, 1f) * _e346)));
}
let _e812 = phi_5266_;
phi_5267_ = _e812;
if (_e348 > 0f) {
let _e817 = d_3.hue;
let _e818 = d_3.hue;
let _e829 = given.uKind[0i];
let _e831 = id_2[0u];
let _e833 = prN[0u];
let _e838 = id_2[1u];
param_31 = vec2<f32>((_e831 - (floor((_e831 / _e833)) * _e833)), _e838);
let _e840 = hash21_f((&param_31));
phi_5267_ = (((_e812 * (1f - (0.5f * _e348))) + ((((_e817 * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e818)) * _e526) * _e348) * (0.25f + (0.5f * _e672)))) + ((_e829 * (0.05f + ((0.22f * _e672) * _e840))) * _e348));
}
let _e847 = phi_5267_;
let _e850 = given.uOwn[7i];
phi_5268_ = _e847;
if (_e850 > 0f) {
let _e859 = Nw[1u];
phi_5268_ = (_e847 + ((((((vec3<f32>(0.2f, 0.2f, 0.2f) + _e753) * (0.15f + _e526)) * pow(_e673, 2f)) * 1.6f) * _e850) * clamp((0.4f + _e859), 0f, 1f)));
}
let _e865 = phi_5268_;
phi_5269_ = _e865;
if (_e679 < 0f) {
let _e874 = (1f - _e348);
let _e878 = Nw[1u];
let _e894 = given.uKind[4i];
let _e895 = d_3.ring;
let _e899 = prSun;
let _e906 = d_3.ring;
phi_5269_ = mix(_e865, (((((_e753 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e753 * 0.6f))) * ((((vec3<f32>(1.35f, 1.2825f, 1.188f) * clamp(((dot(_e750, _e754) * 0.8f) + 0.2f), 0f, 1f)) * _e874) + vec3(((0.1f + (0.55f * _e346)) * (0.6f + (0.4f * _e878))))) + vec3(((0.5f * _e526) * (0.3f + (_e348 * 2f)))))) * _e760) + ((_e894 * _e895) * 0.25f)) + ((((vec3<f32>(1f, 0.95f, 0.9f) * pow(clamp(dot(_e751, _e899), 0f, 1f), 14f)) * 0.12f) * _e874) + vec3((_e906 * 0.2f)))), vec3(-(_e679)));
}
let _e915 = phi_5269_;
phi_5292_ = _e915;
if (_e679 > 0f) {
param_32 = _e751;
param_33 = _e605;
let _e917 = prRoom_f((&param_32), (&param_33));
let _e918 = d_3.hue;
let _e936 = given.uKind[4i];
let _e937 = d_3.ring;
phi_5292_ = mix(_e915, ((((((_e917 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + _e918), vec3((0.8f * smoothstep(0.02f, 0.4f, _e526))))) * _e760) * (_e675 + 0.84000003f)) * 1.4f) + ((_e603 * 0.05f) * (1f + (4f * _e348)))) + ((_e936 * _e937) * 0.3f)), vec3(_e679));
}
let _e944 = phi_5292_;
phi_5291_ = _e944;
}
let _e946 = phi_5291_;
let _e948 = ((1f - _e504) * _e644);
let _e950 = (_e502 + (_e946 * _e948));
let _e951 = (_e504 + _e948);
if (_e951 > 0.985f) {
phi_5405_ = _e951;
phi_5395_ = _e950;
break;
}
phi_5393_ = _e950;
phi_5385_ = _e951;
}
let _e954 = phi_5393_;
let _e956 = phi_5385_;
let _e958 = tMax[0u];
let _e960 = tMax[1u];
local = _e954;
local_1 = _e956;
if (min(_e958, _e960) > _e471) {
let _e964 = (_e547 + (_e548 * _e464));
Q = _e964;
let _e966 = Q[2u];
let _e967 = (_e966 > 0f);
phi_3817_ = _e967;
if _e967 {
let _e968 = Q[2u];
let _e969 = prN[1u];
phi_3817_ = (_e968 < _e969);
}
let _e972 = phi_3817_;
phi_3830_ = _e972;
if _e972 {
let _e973 = (_e456 >= 0f);
phi_3829_ = _e973;
if !(_e973) {
let _e976 = rdW[1u];
phi_3829_ = (_e976 < 0f);
}
let _e979 = phi_3829_;
phi_3830_ = _e979;
}
let _e981 = phi_3830_;
phi_5406_ = _e956;
phi_5396_ = _e954;
if _e981 {
let _e982 = _e964.xz;
let _e983 = c_7;
let _e986 = length((_e982 - _e983.xz));
let _e990 = (-(_e986) * _e986);
let _e1002 = ((_e603 * ((smoothstep(0.25f, 0.21f, _e986) * 1.2f) + (0.1f * exp((_e990 * 9f))))) * (0.25f + (0.75f * smoothstep((_e538 * 0.2f), (_e538 * 1.2f), (_e986 + _e532)))));
phi_5376_ = _e1002;
if (_e348 > 0f) {
let _e1005 = (fract(_e982) - vec2<f32>(0.5f, 0.5f));
cell = (vec2<f32>(1f, 1f) - ((_e1005 * 4f) * _e1005));
let _e1015 = cell[0u];
let _e1018 = cell[1u];
phi_5376_ = (_e1002 + (((((_e603 * _e348) * 0.3f) * exp((_e990 * 8f))) * _e1015) * _e1018));
}
let _e1022 = phi_5376_;
let _e1025 = given.uOwn[6i];
phi_5379_ = _e1022;
if (_e1025 != 0f) {
phi_5379_ = (_e1022 * (1f - clamp((1.5f * abs(_e1025)), 0f, 1f)));
}
let _e1033 = phi_5379_;
phi_5387_ = _e1033;
if _e420 {
let _e1034 = c_7;
let _e1037 = prSun;
let _e1040 = prSun[1u];
let _e1045 = c_7[1u];
let _e1051 = prGround_f();
let _e1066 = Q[0u];
let _e1067 = prG;
let _e1069 = Q[2u];
let _e1070 = prG;
let _e1081 = prG;
let _e1082 = ((abs((fract((((_e1066 / _e1067) - (abs(((_e1069 / _e1070) - 12f)) * 0.8f)) * 0.20833333f)) - 0.5f)) * 4.8f) * _e1081);
param_34 = (_e982 * 0.6f);
let _e1084 = noise_f((&param_34));
let _e1090 = Q[2u];
let _e1091 = prG;
let _e1102 = ((((_e1051 * (0.5f + (0.5f * smoothstep((0.1f * _e538), (1.5f * _e538), length(((_e982 - _e1034.xz) + (((_e1037.xz / vec2(max(_e1040, 0.15f))) * (_e1045 - (_e538 * 0.3f))) * 0.5f))))))) * (0.6f + (0.4f * smoothstep(0f, (1.4f * _e538), _e986)))) * 1.05f) * ((0.86f + (0.28f * _e1084)) * (((1f + (0.22f * smoothstep(0.22f, 0.04f, _e1082))) + (0.22f * smoothstep(0.3f, 0.1f, abs((_e1090 - (12f * _e1091)))))) - (0.1f * smoothstep(0.9f, 0.2f, _e1082)))));
let _e1103 = d_3.hue;
phi_5387_ = mix(_e1033, mix(_e1102, (_e1102 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e1103)), vec3((clamp((_e526 * 1.5f), 0f, 1f) * exp((_e990 * 6f))))), vec3(_e346));
}
let _e1116 = phi_5387_;
let _e1117 = (1f - _e956);
phi_5406_ = (_e956 + (_e1117 * _e346));
phi_5396_ = (_e954 + (_e1116 * _e1117));
}
let _e1123 = phi_5406_;
let _e1125 = phi_5396_;
phi_5405_ = _e1123;
phi_5395_ = _e1125;
break;
}
let _e1126 = tMax[0u];
let _e1127 = tMax[1u];
if (_e1126 < _e1127) {
let _e1130 = tDel[0u];
let _e1131 = tMax[0u];
tMax[0u] = (_e1131 + _e1130);
let _e1134 = stp[0u];
let _e1135 = id_2[0u];
id_2[0u] = (_e1135 + _e1134);
} else {
let _e1138 = tDel[1u];
let _e1139 = tMax[1u];
tMax[1u] = (_e1139 + _e1138);
let _e1142 = stp[1u];
let _e1143 = id_2[1u];
id_2[1u] = (_e1143 + _e1142);
}
continue;
} else {
break;
}
continuing {
let _e1200 = local;
phi_5304_ = _e1200;
let _e1203 = local_1;
phi_5281_ = _e1203;
phi_5246_ = (_e506 + 1i);
}
}
let _e1147 = phi_5405_;
let _e1149 = phi_5395_;
if _e420 {
let _e1156 = prG;
let _e1159 = max((_e469 - (8f * _e1156)), 0f);
let _e1162 = prG;
let _e1169 = max(_e464, 0f);
return (mix((_e1149 + (_e453 * (1f - _e1147))), (_e453 / vec3(max(_e346, 0.01f))), vec3((_e346 * (1f - exp(((_e1159 * -0.018f) / _e1162)))))) * mix(exp((_e1169 * -0.012f)), 1.9f, _e346));
}
let _e1175 = prOther;
if _e1175 {
let _e1177 = clamp(select(_e464, _e471, _e457), 0f, 60f);
let _e1180 = prG;
return (_e1149 * exp(((_e1177 * -0.012f) / _e1180)));
}
return (_e1149 * exp((_e464 * -0.012f)));
}
fn footOf_f(s: ptr<function, f32>) -> vec3<f32> {
var f_1: vec3<f32>;
let _e302 = given.uOwn[1i];
let _e303 = max(_e302, 0f);
let _e306 = given.uOwn[3i];
let _e308 = max(-(_e306), 0f);
let _e309 = mix(0.5f, 0.465f, _e303);
f_1 = vec3<f32>(_e309, _e309, 0.39f);
let _e312 = f_1[2u];
f_1[2u] = mix(_e312, 0.72f, max(_e303, _e308));
let _e315 = f_1;
let _e321 = mix(_e315.xy, vec2<f32>(0.501f, (0.2f + (0.08f * _e303))), vec2(_e308));
f_1[0u] = _e321.x;
f_1[1u] = _e321.y;
let _e326 = f_1;
let _e327 = (*s);
return (_e326 * vec3(_e327));
}
fn shadowOf_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var l: vec3<f32>;
var id_3: vec2<f32>;
var stp_1: vec2<f32>;
var tMax_1: vec2<f32>;
var tDel_1: vec2<f32>;
var d_4: Pin;
var param_35: vec2<f32>;
var f_2: vec3<f32>;
var param_36: f32;
var phi_5119_: f32;
var phi_5114_: i32;
var phi_5116_: f32;
var phi_5115_: vec2<f32>;
var phi_5120_: f32;
var phi_1332_: bool;
var phi_5125_: f32;
var local_2: f32;
let _e308 = prSun;
l = _e308;
let _e310 = (*p_3);
let _e312 = floor(_e310.xz);
id_3 = _e312;
let _e313 = _e308.xz;
let _e314 = sign(_e313);
stp_1 = _e314;
let _e317 = (*p_3);
let _e320 = (vec3<f32>(1f, 1f, 1f) / _e308).xz;
tMax_1 = (((_e312 + max(_e314, vec2<f32>(0f, 0f))) - _e317.xz) * _e320);
tDel_1 = abs(_e320);
let _e323 = dot(_e313, _e313);
phi_5119_ = 1f;
phi_5114_ = 0i;
loop {
let _e325 = phi_5119_;
let _e327 = phi_5114_;
phi_5125_ = _e325;
if (_e327 < 10i) {
let _e330 = tMax_1[0u];
let _e332 = tMax_1[1u];
if (_e330 < _e332) {
let _e335 = tDel_1[0u];
let _e336 = tMax_1[0u];
tMax_1[0u] = (_e336 + _e335);
let _e339 = stp_1[0u];
let _e341 = id_3[0u];
id_3[0u] = (_e341 + _e339);
} else {
let _e344 = tDel_1[1u];
let _e345 = tMax_1[1u];
tMax_1[1u] = (_e345 + _e344);
let _e348 = stp_1[1u];
let _e350 = id_3[1u];
id_3[1u] = (_e350 + _e348);
}
let _e352 = id_3;
param_35 = _e352;
let _e353 = pinAt_f((&param_35));
d_4 = _e353;
let _e354 = id_3;
let _e356 = (*p_3);
let _e358 = ((_e354 + vec2<f32>(0.5f, 0.5f)) - _e356.xz);
let _e359 = prOther;
phi_5116_ = 0.39f;
phi_5115_ = _e358;
if _e359 {
let _e361 = d_4.s;
param_36 = _e361;
let _e362 = footOf_f((&param_36));
f_2 = _e362;
let _e364 = d_4.off;
let _e367 = f_2[2u];
let _e368 = d_4.s;
let _e371 = d_4.s;
let _e375 = given.uOwn[1i];
let _e377 = max(-(_e375), 0f);
let _e381 = d_4.h;
d_4.h = (_e381 * mix(1f, 0.9f, _e377));
phi_5116_ = mix(min(_e367, (0.56f * _e368)), (0.36f * _e371), _e377);
phi_5115_ = (_e358 + _e364);
}
let _e384 = phi_5116_;
let _e386 = phi_5115_;
let _e387 = dot(_e386, _e313);
let _e393 = ((_e387 * _e387) - (_e323 * (dot(_e386, _e386) - (_e384 * _e384))));
let _e399 = d_4.h;
let _e401 = (*p_3)[1u];
let _e403 = l[1u];
let _e411 = (_e325 * (1f - (smoothstep(0f, 0.03f, _e393) * smoothstep(0f, 0.12f, (_e399 - (_e401 + (_e403 * ((_e387 - sqrt(max(_e393, 0f))) / _e323))))))));
let _e412 = (_e411 < 0.02f);
local_2 = _e411;
phi_1332_ = _e412;
if !(_e412) {
let _e414 = (*p_3)[1u];
let _e415 = l[1u];
let _e416 = tMax_1[0u];
let _e417 = tMax_1[1u];
let _e421 = prOther;
if _e421 {
let _e422 = prG;
phi_5120_ = (6.4f * _e422);
} else {
phi_5120_ = 4.8f;
}
let _e425 = phi_5120_;
phi_1332_ = ((_e414 + (_e415 * min(_e416, _e417))) > _e425);
}
let _e428 = phi_1332_;
if _e428 {
phi_5125_ = _e411;
break;
}
continue;
} else {
break;
}
continuing {
let _e434 = local_2;
phi_5119_ = _e434;
phi_5114_ = (_e327 + 1i);
}
}
let _e431 = phi_5125_;
return _e431;
}
fn pinHit_f(id_4: ptr<function, vec2<f32>>, d_5: ptr<function, Pin>, ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, inv_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, n: ptr<function, vec3<f32>>) -> bool {
var f_3: vec3<f32>;
var param_37: f32;
var o: vec3<f32>;
var q_1: vec2<f32>;
var ta: vec2<f32>;
var tb: vec2<f32>;
var phi_870_: bool;
var phi_5102_: f32;
var phi_5105_: f32;
var phi_5107_: f32;
var phi_5109_: f32;
var phi_5106_: f32;
var phi_5112_: f32;
var phi_5113_: f32;
var phi_5111_: f32;
let _e312 = (*d_5).s;
param_37 = _e312;
let _e313 = footOf_f((&param_37));
f_3 = _e313;
let _e315 = (*ro_1)[0u];
let _e317 = (*id_4)[0u];
let _e322 = (*d_5).off[0u];
let _e325 = (*ro_1)[1u];
let _e327 = (*ro_1)[2u];
let _e329 = (*id_4)[1u];
let _e334 = (*d_5).off[1u];
let _e336 = vec3<f32>((((_e315 - _e317) - 0.5f) - _e322), _e325, (((_e327 - _e329) - 0.5f) - _e334));
o = _e336;
(*n) = vec3<f32>(0f, 1f, 0f);
(*t) = 0f;
let _e338 = (*d_5).h;
let _e339 = (_e338 < 0.004f);
phi_870_ = _e339;
if !(_e339) {
let _e342 = f_3[2u];
phi_870_ = (_e342 < 0.01f);
}
let _e345 = phi_870_;
if _e345 {
return false;
}
let _e346 = (*rd_2);
let _e348 = (*rd_2);
let _e350 = dot(_e346.xz, _e348.xz);
let _e351 = _e336.xz;
let _e352 = (*rd_2);
let _e355 = -(dot(_e351, _e352.xz));
let _e359 = f_3[2u];
let _e360 = f_3[2u];
let _e364 = ((_e355 * _e355) - (_e350 * (dot(_e351, _e351) - (_e359 * _e360))));
if (_e364 <= 0f) {
return false;
}
let _e366 = sqrt(_e364);
let _e368 = ((_e355 - _e366) / _e350);
let _e371 = (*rd_2);
q_1 = (_e351 + (_e371.xz * _e368));
let _e376 = q_1[0u];
let _e378 = q_1[1u];
let _e380 = f_3[2u];
(*n) = (vec3<f32>(_e376, 0f, _e378) / vec3(_e380));
let _e383 = (*rd_2);
let _e387 = _e313.xy;
let _e390 = (*inv_1);
ta = (((-(sign(_e383.xz)) * _e387) - _e351) * _e390.xz);
let _e393 = (*rd_2);
let _e398 = (*inv_1);
tb = (((sign(_e393.xz) * _e387) - _e351) * _e398.xz);
let _e402 = ta[0u];
phi_5102_ = _e368;
if (_e402 > _e368) {
let _e404 = ta[0u];
let _e406 = (*rd_2)[0u];
(*n) = vec3<f32>(-(sign(_e406)), 0f, 0f);
phi_5102_ = _e404;
}
let _e411 = phi_5102_;
let _e413 = ta[1u];
phi_5105_ = _e411;
if (_e413 > _e411) {
let _e415 = ta[1u];
let _e417 = (*rd_2)[2u];
(*n) = vec3<f32>(0f, 0f, -(sign(_e417)));
phi_5105_ = _e415;
}
let _e422 = phi_5105_;
let _e424 = tb[0u];
let _e426 = tb[1u];
let _e428 = min(((_e355 + _e366) / _e350), min(_e424, _e426));
let _e429 = (*d_5).h;
let _e431 = o[1u];
let _e434 = (*inv_1)[1u];
let _e435 = ((_e429 - _e431) * _e434);
let _e437 = (*rd_2)[1u];
if (_e437 < 0f) {
phi_5107_ = _e422;
if (_e435 > _e422) {
(*n) = vec3<f32>(0f, 1f, 0f);
phi_5107_ = _e435;
}
let _e441 = phi_5107_;
phi_5109_ = _e428;
phi_5106_ = _e441;
} else {
phi_5109_ = min(_e428, _e435);
phi_5106_ = _e422;
}
let _e444 = phi_5109_;
let _e446 = phi_5106_;
let _e449 = given.uOwn[1i];
phi_5113_ = _e444;
phi_5111_ = _e446;
if (_e449 < 0f) {
let _e453 = f_3[2u];
let _e454 = (*d_5).h;
let _e455 = f_3[2u];
let _e458 = (vec3<f32>(1f, 1f, 1f) / (vec3<f32>(_e453, _e454, _e455) * mix(1.415f, 1f, -(_e449))));
let _e459 = (_e336 * _e458);
let _e460 = (*rd_2);
let _e461 = (_e460 * _e458);
let _e462 = dot(_e461, _e461);
let _e464 = -(dot(_e459, _e461));
let _e469 = ((_e464 * _e464) - (_e462 * (dot(_e459, _e459) - 1f)));
if (_e469 <= 0f) {
return false;
}
let _e471 = sqrt(_e469);
let _e473 = ((_e464 - _e471) / _e462);
phi_5112_ = _e446;
if (_e473 > _e446) {
(*n) = normalize(((_e459 + (_e461 * _e473)) * _e458));
phi_5112_ = _e473;
}
let _e480 = phi_5112_;
phi_5113_ = min(_e444, ((_e464 + _e471) / _e462));
phi_5111_ = _e480;
}
let _e485 = phi_5113_;
let _e487 = phi_5111_;
(*t) = _e487;
return ((_e485 > _e487) && (_e487 > 0f));
}
fn ivoryBed_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var inv_2: vec3<f32>;
var param_38: vec3<f32>;
var id_5: vec2<f32>;
var stp_2: vec2<f32>;
var tMax_2: vec2<f32>;
var tDel_2: vec2<f32>;
var n_1: vec3<f32>;
var hit: Pin;
var d_6: Pin;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: Pin;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var q_2: vec2<f32>;
var P: vec3<f32>;
var param_47: vec3<f32>;
var q_3: vec2<f32>;
var f_4: vec3<f32>;
var param_48: f32;
var k: vec2<f32>;
var param_49: Pin;
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var phi_5128_: f32;
var phi_5129_: f32;
var phi_5130_: f32;
var phi_5201_: vec3<f32>;
var phi_1635_: bool;
var phi_5140_: f32;
var phi_5139_: f32;
var phi_1669_: bool;
var phi_1670_: bool;
var phi_5141_: i32;
var phi_5155_: vec2<f32>;
var phi_5146_: f32;
var phi_1973_: bool;
var phi_1986_: bool;
var phi_5154_: vec2<f32>;
var phi_5152_: f32;
var phi_5162_: f32;
var phi_5163_: f32;
var phi_2252_: bool;
var phi_5164_: vec3<f32>;
var phi_5165_: f32;
var phi_5166_: f32;
var phi_5187_: vec3<f32>;
var phi_5185_: vec3<f32>;
var phi_5188_: vec3<f32>;
var phi_5190_: vec3<f32>;
var phi_5189_: vec3<f32>;
var phi_5229_: vec3<f32>;
var phi_5226_: f32;
var phi_5227_: f32;
let _e332 = (*rd_3);
let _e336 = (*rd_3);
(*rd_3) = (_e336 + (step(abs(_e332), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e339 = given.uHits;
let _e341 = given.uCue;
let _e344 = (1.1f * max(_e339, (0.7f * _e341)));
let _e346 = (_e344 + 3.6699998f);
let _e349 = given.uOwn[2i];
let _e350 = max(_e349, 0f);
let _e352 = max(-(_e349), 0f);
let _e353 = prOther;
phi_5128_ = _e346;
if _e353 {
let _e356 = given.uOwn[3i];
let _e363 = given.uOwn[5i];
let _e368 = prG;
phi_5128_ = (((_e346 * (1f + (0.4f * max(_e356, 0f)))) + (2.2f * max(-(_e363), 0f))) * _e368);
}
let _e371 = phi_5128_;
let _e372 = (*rd_3);
let _e373 = (vec3<f32>(1f, 1f, 1f) / _e372);
inv_2 = _e373;
let _e375 = (*ro_2)[1u];
let _e378 = inv_2[1u];
let _e379 = ((_e371 - _e375) * _e378);
let _e380 = (*ro_2)[1u];
let _e382 = inv_2[1u];
let _e383 = (-(_e380) * _e382);
let _e385 = (*ro_2)[2u];
let _e388 = inv_2[2u];
let _e389 = (-(_e385) * _e388);
let _e391 = prN[1u];
let _e392 = (*ro_2)[2u];
let _e394 = inv_2[2u];
let _e395 = ((_e391 - _e392) * _e394);
let _e396 = (_e350 > 0f);
phi_5201_ = vec3<f32>(0f, 0f, 0f);
if _e396 {
let _e398 = (*rd_3)[1u];
if (_e398 < -0.001f) {
let _e400 = (*ro_2)[1u];
let _e402 = inv_2[1u];
phi_5129_ = (-(_e400) * _e402);
} else {
phi_5129_ = 1000f;
}
let _e405 = phi_5129_;
let _e407 = (*rd_3)[0u];
let _e408 = (*rd_3)[1u];
let _e411 = (*rd_3)[2u];
param_38 = vec3<f32>(_e407, max(_e408, 0f), _e411);
let _e413 = prSky_f((&param_38));
let _e414 = prGround_f();
let _e416 = (*rd_3)[1u];
if (_e416 < 0f) {
let _e420 = prG;
phi_5130_ = exp(((_e405 * -0.016f) / _e420));
} else {
phi_5130_ = 0f;
}
let _e424 = phi_5130_;
phi_5201_ = (mix(_e413, (_e414 * 0.95f), vec3(_e424)) * _e350);
}
let _e429 = phi_5201_;
let _e432 = given.uOwn[4i];
let _e433 = (_e432 < 0f);
phi_1635_ = _e433;
if _e433 {
let _e435 = (*rd_3)[1u];
phi_1635_ = (_e435 > 0f);
}
let _e438 = phi_1635_;
phi_5140_ = _e383;
phi_5139_ = _e379;
if _e438 {
phi_5140_ = _e379;
phi_5139_ = _e383;
}
let _e440 = phi_5140_;
let _e442 = phi_5139_;
let _e445 = max(max(_e442, min(_e389, _e395)), 0f);
let _e447 = min(_e440, max(_e389, _e395));
let _e448 = (_e447 <= _e445);
phi_1670_ = _e448;
if !(_e448) {
let _e451 = (*rd_3)[1u];
let _e452 = (_e451 > -0.001f);
phi_1669_ = _e452;
if _e452 {
phi_1669_ = (_e432 >= 0f);
}
let _e455 = phi_1669_;
phi_1670_ = _e455;
}
let _e457 = phi_1670_;
if _e457 {
return (_e429 * 1.9f);
}
let _e459 = (*ro_2);
let _e460 = (*rd_3);
let _e465 = floor((_e459 + (_e460 * (_e445 + 0.001f))).xz);
id_5 = _e465;
let _e466 = (*rd_3);
let _e468 = sign(_e466.xz);
stp_2 = _e468;
let _e471 = (*ro_2);
let _e474 = _e373.xz;
tMax_2 = (((_e465 + max(_e468, vec2<f32>(0f, 0f))) - _e471.xz) * _e474);
tDel_2 = abs(_e474);
let _e477 = (*rd_3);
let _e479 = (*rd_3);
let _e481 = dot(_e477.xz, _e479.xz);
n_1 = vec3<f32>(0f, 1f, 0f);
hit.h = 0f;
hit.loud = 0f;
hit.ring = 0f;
hit.hue = vec3<f32>(0f, 0f, 0f);
phi_5141_ = 0i;
loop {
let _e487 = phi_5141_;
let _e488 = prSteps;
phi_5155_ = vec2<f32>(0f, 0f);
phi_5146_ = -1f;
if (_e487 < _e488) {
let _e490 = id_5;
param_39 = _e490;
let _e491 = pinAt_f((&param_39));
d_6 = _e491;
let _e492 = prOther;
if _e492 {
let _e493 = id_5;
param_40 = _e493;
param_41 = _e491;
let _e494 = (*ro_2);
param_42 = _e494;
let _e495 = (*rd_3);
param_43 = _e495;
param_44 = _e373;
let _e496 = pinHit_f((&param_40), (&param_41), (&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
let _e497 = param_45;
let _e498 = param_46;
if _e496 {
n_1 = _e498;
hit = _e491;
let _e499 = id_5;
let _e501 = d_6.off;
phi_5155_ = (_e499 + _e501);
phi_5146_ = _e497;
break;
}
let _e504 = tMax_2[0u];
let _e506 = tMax_2[1u];
if (min(_e504, _e506) > _e447) {
phi_5155_ = vec2<f32>(0f, 0f);
phi_5146_ = -1f;
break;
}
let _e509 = tMax_2[0u];
let _e510 = tMax_2[1u];
if (_e509 < _e510) {
let _e513 = tDel_2[0u];
let _e514 = tMax_2[0u];
tMax_2[0u] = (_e514 + _e513);
let _e517 = stp_2[0u];
let _e519 = id_5[0u];
id_5[0u] = (_e519 + _e517);
} else {
let _e522 = tDel_2[1u];
let _e523 = tMax_2[1u];
tMax_2[1u] = (_e523 + _e522);
let _e526 = stp_2[1u];
let _e528 = id_5[1u];
id_5[1u] = (_e528 + _e526);
}
continue;
}
let _e530 = id_5;
let _e532 = (*ro_2);
let _e534 = ((_e530 + vec2<f32>(0.5f, 0.5f)) - _e532.xz);
let _e535 = (*rd_3);
let _e537 = dot(_e534, _e535.xz);
let _e542 = ((_e537 * _e537) - (_e481 * (dot(_e534, _e534) - 0.1521f)));
if (_e542 > 0f) {
let _e544 = sqrt(_e542);
let _e546 = ((_e537 - _e544) / _e481);
let _e549 = (*ro_2)[1u];
let _e551 = (*rd_3)[1u];
let _e555 = d_6.h;
if ((_e549 + (_e551 * _e546)) < _e555) {
let _e557 = (*ro_2);
let _e559 = (*rd_3);
let _e563 = id_5;
q_2 = (((_e557.xz + (_e559.xz * _e546)) - _e563) - vec2<f32>(0.5f, 0.5f));
let _e567 = q_2[0u];
let _e569 = q_2[1u];
n_1 = (vec3<f32>(_e567, 0f, _e569) * vec3<f32>(2.5641026f, 2.5641026f, 2.5641026f));
hit = _e491;
phi_5155_ = _e563;
phi_5146_ = _e546;
break;
}
let _e572 = d_6.h;
let _e573 = (*ro_2)[1u];
let _e575 = inv_2[1u];
let _e576 = ((_e572 - _e573) * _e575);
if (_e576 < ((_e537 + _e544) / _e481)) {
n_1 = vec3<f32>(0f, 1f, 0f);
hit = _e491;
let _e578 = id_5;
phi_5155_ = _e578;
phi_5146_ = _e576;
break;
}
}
let _e580 = tMax_2[0u];
let _e582 = tMax_2[1u];
if (min(_e580, _e582) > _e447) {
phi_5155_ = vec2<f32>(0f, 0f);
phi_5146_ = -1f;
break;
}
let _e585 = tMax_2[0u];
let _e586 = tMax_2[1u];
if (_e585 < _e586) {
let _e589 = tDel_2[0u];
let _e590 = tMax_2[0u];
tMax_2[0u] = (_e590 + _e589);
let _e593 = stp_2[0u];
let _e595 = id_5[0u];
id_5[0u] = (_e595 + _e593);
} else {
let _e598 = tDel_2[1u];
let _e599 = tMax_2[1u];
tMax_2[1u] = (_e599 + _e598);
let _e602 = stp_2[1u];
let _e604 = id_5[1u];
id_5[1u] = (_e604 + _e602);
}
continue;
} else {
break;
}
continuing {
phi_5141_ = (_e487 + 1i);
}
}
let _e608 = phi_5155_;
let _e610 = phi_5146_;
let _e611 = (_e610 < 0f);
phi_5154_ = _e608;
phi_5152_ = _e610;
if _e611 {
let _e612 = (_e350 == 0f);
phi_1973_ = _e612;
if !(_e612) {
let _e615 = (*rd_3)[1u];
phi_1973_ = (_e615 > -0.001f);
}
let _e618 = phi_1973_;
phi_1986_ = _e618;
if !(_e618) {
let _e620 = (*ro_2)[1u];
let _e622 = inv_2[1u];
phi_1986_ = ((-(_e620) * _e622) > (_e447 + 0.01f));
}
let _e627 = phi_1986_;
if _e627 {
return (_e429 * 1.9f);
}
let _e629 = (*ro_2)[1u];
let _e631 = inv_2[1u];
let _e632 = (-(_e629) * _e631);
let _e633 = (*ro_2);
let _e634 = (*rd_3);
phi_5154_ = floor((_e633 + (_e634 * _e632)).xz);
phi_5152_ = _e632;
}
let _e640 = phi_5154_;
let _e642 = phi_5152_;
let _e643 = (*ro_2);
let _e644 = (*rd_3);
let _e646 = (_e643 + (_e644 * _e642));
P = _e646;
let _e647 = prSun;
let _e648 = n_1;
param_47 = (_e646 + (_e648 * 0.004f));
let _e651 = shadowOf_f((&param_47));
let _e653 = P[1u];
let _e654 = smoothstep(0.3f, 1f, _e653);
phi_5162_ = _e654;
if _e396 {
phi_5162_ = mix(_e654, 1f, _e350);
}
let _e657 = phi_5162_;
let _e658 = n_1;
let _e659 = dot(_e658, _e647);
let _e660 = _e646.xz;
let _e662 = ((_e660 - _e640) - vec2<f32>(0.5f, 0.5f));
q_3 = _e662;
let _e663 = length(_e662);
let _e665 = prOther;
phi_5163_ = (_e663 * 2.5641026f);
if _e665 {
let _e667 = hit.s;
param_48 = _e667;
let _e668 = footOf_f((&param_48));
f_4 = _e668;
k = (abs(_e662) / max(_e668.xy, vec2<f32>(0.001f, 0.001f)));
let _e674 = f_4[2u];
let _e678 = k[0u];
let _e680 = k[1u];
phi_5163_ = min(max((_e663 / max(_e674, 0.001f)), max(_e678, _e680)), 1f);
}
let _e685 = phi_5163_;
let _e687 = n_1[1u];
let _e688 = step(0.5f, _e687);
let _e689 = clamp(_e659, 0f, 1f);
let _e703 = (*rd_3);
let _e706 = n_1;
let _e726 = _e647.xz;
let _e743 = hit.hue;
let _e744 = hit.loud;
let _e748 = P[1u];
let _e749 = hit.h;
let _e764 = hit.ring;
let _e772 = ((((((((((vec3<f32>(2.139f, 1.86093f, 1.43336f) * _e689) * _e651) * _e657) + (((((vec3<f32>(1.9251f, 0.8374185f, 0.430008f) * clamp((_e659 + 0.3f), 0f, 1f)) * clamp((0.3f - _e659), 0f, 1f)) * 1.2f) * _e651) * _e657)) + ((((vec3<f32>(2.3f, 2.139f, 1.886f) * pow(clamp(dot(_e706, normalize((_e647 - _e703))), 0f, 1f), 40f)) * 0.25f) * _e651) * _e657)) * mix(1f, (0.86f + (0.14f * smoothstep(1f, 0.8f, _e685))), _e688)) + ((((((vec3<f32>(2.139f, 1.86093f, 1.43336f) * _e688) * smoothstep(0.84f, 0.97f, _e685)) * clamp(dot((_e662 / vec2(max(_e663, 0.0001f))), normalize(_e726)), 0f, 1f)) * 0.55f) * _e651) * _e657)) + ((((((_e743 * _e744) * vec3<f32>(0.93f, 0.87f, 0.76f)) * mix(clamp((0.5f - ((0.5f * dot(_e706.xz, _e726)) / length(_e726))), 0f, 1f), 0.22f, _e688)) * (0.08f + (0.42f * clamp((_e748 / (_e749 + 0.01f)), 0f, 1f)))) * (0.35f + (0.65f * _e657))) * (1f - ((0.7f * _e651) * _e689)))) + (((vec3<f32>(1f, 0.9f, 0.8f) * _e764) * 0.25f) * _e688)) + ((vec3<f32>(0.02f, 0.022f, 0.03f) * _e688) * smoothstep(1f, 0.7f, _e685)));
let _e775 = given.uOwn[6i];
let _e776 = (_e775 != 0f);
phi_2252_ = _e776;
if !(_e776) {
phi_2252_ = (_e349 != 0f);
}
let _e780 = phi_2252_;
phi_5189_ = _e772;
if _e780 {
if _e611 {
let _e781 = prGround_f();
phi_5164_ = _e781;
} else {
let _e783 = hit;
param_49 = _e783;
param_50 = floor(_e660);
let _e784 = prDye_f((&param_49), (&param_50));
phi_5164_ = _e784;
}
let _e786 = phi_5164_;
if _e611 {
phi_5165_ = 1f;
} else {
phi_5165_ = max(-(_e775), 0f);
}
let _e793 = phi_5165_;
let _e795 = mix(vec3<f32>(0.93f, 0.87f, 0.76f), (_e786 * (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e786 * 0.55f))), vec3(_e793));
let _e796 = P[1u];
let _e797 = hit.h;
let _e800 = clamp((_e796 / (_e797 + 0.01f)), 0f, 1f);
if _e611 {
phi_5166_ = 0.45f;
} else {
phi_5166_ = mix((0.35f + (0.65f * smoothstep(0f, 1f, _e800))), 1f, _e688);
}
let _e806 = phi_5166_;
let _e814 = hit.hue;
let _e815 = hit.loud;
let _e818 = n_1;
param_51 = _e818;
let _e819 = prSky_f((&param_51));
let _e822 = n_1[1u];
let _e834 = hit.ring;
let _e842 = given.uKind[4i];
let _e843 = n_1[1u];
let _e848 = hit.ring;
let _e859 = (mix((((((((_e795 * vec3<f32>(2.3f, 2.139f, 1.886f)) * (1f - (0.4f * _e350))) * _e689) * _e651) * _e657) + ((_e795 * mix(((_e814 * _e815) * 0.3f), ((vec3<f32>(0.12f, 0.15f, 0.2f) + (_e819 * 0.2f)) * (0.6f + (0.4f * _e822))), vec3(_e350))) * _e806)) + (((_e795 * vec3<f32>(0.03f, 0.033f, 0.04f)) * (0.4f + _e688)) + (((_e795 * _e834) * 0.3f) * _e688))), (_e842 * (0.3f + (0.7f * max(_e843, 0f)))), vec3((clamp((_e848 * 0.7f), 0f, 1f) * (1f - _e352)))) * mix(1f, (0.8f + (0.2f * smoothstep(1f, 0.85f, _e685))), _e688));
phi_5187_ = _e772;
phi_5185_ = _e859;
if (_e352 > 0f) {
let _e861 = hit.hue;
let _e862 = hit.hue;
let _e866 = hit.loud;
let _e868 = hit.ring;
let _e873 = given.uKind[0i];
param_52 = _e640;
let _e875 = hash21_f((&param_52));
let _e886 = n_1[1u];
let _e891 = ((_e795 * vec3<f32>(0.02f, 0.024f, 0.035f)) * (0.3f + _e688));
let _e892 = vec3(_e352);
let _e896 = (((((_e861 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e862 * 0.6f))) * ((_e866 * 1.7f) + _e868)) + ((_e873 * 0.2f) * (0.25f + _e875))) * mix((0.12f + (((0.55f * _e800) * _e800) * _e800)), (0.75f + (0.6f * smoothstep(1f, 0.2f, _e685))), smoothstep(0.2f, 0.9f, _e886))) * _e352);
phi_5187_ = (mix(_e772, _e891, _e892) + _e896);
phi_5185_ = (mix(_e859, _e891, _e892) + _e896);
}
let _e900 = phi_5187_;
let _e902 = phi_5185_;
phi_5188_ = _e902;
if ((_e775 > 0f) && !(_e611)) {
let _e906 = n_1;
let _e908 = q_3[0u];
let _e910 = q_3[1u];
param_53 = _e640;
let _e915 = hash21_f((&param_53));
param_54 = (_e640 + vec2<f32>(3f, 3f));
let _e918 = hash21_f((&param_54));
let _e923 = normalize(((_e906 + ((vec3<f32>(_e908, 0f, _e910) * 0.35f) * _e688)) + (vec3<f32>((_e915 - 0.5f), 0f, (_e918 - 0.5f)) * 0.02f)));
let _e924 = (*rd_3);
let _e926 = hit.hue;
let _e927 = hit.loud;
param_55 = reflect(_e924, _e923);
param_56 = (_e926 * _e927);
let _e929 = prRoom_f((&param_55), (&param_56));
let _e930 = hit.hue;
let _e932 = hit.loud;
let _e942 = (*rd_3);
let _e951 = hit.ring;
phi_5188_ = mix(_e902, (((((_e929 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.25f, 0.25f, 0.25f) + _e930), vec3((0.75f * smoothstep(0.02f, 0.4f, _e932))))) * (0.45f + (0.55f * _e651))) * _e806) * (0.85f + (0.6f * pow((1f - clamp(-(dot(_e923, _e942)), 0f, 1f)), 3f)))) + ((_e842 * _e951) * 0.5f)), vec3((_e775 * (1f - (0.35f * _e352)))));
}
let _e961 = phi_5188_;
let _e962 = abs(_e775);
let _e971 = mix(_e900, _e961, vec3((max(max(_e962, _e350), select(0f, 1f, _e611)) * (1f - (_e352 * (1f - _e962))))));
phi_5190_ = _e971;
if _e611 {
phi_5190_ = (_e971 * _e350);
}
let _e974 = phi_5190_;
phi_5189_ = _e974;
}
let _e976 = phi_5189_;
phi_5229_ = _e976;
if _e396 {
let _e980 = prG;
let _e983 = max((_e642 - (8f * _e980)), 0f);
let _e986 = prG;
phi_5229_ = mix(_e976, (_e429 / vec3(max(_e350, 0.01f))), vec3((_e350 * (1f - exp(((_e983 * -0.018f) / _e986))))));
}
let _e994 = phi_5229_;
if _e396 {
phi_5227_ = mix(exp((_e642 * -0.012f)), 1.9f, _e350);
} else {
let _e999 = prOther;
if _e999 {
let _e1002 = prG;
phi_5226_ = exp(((_e642 * -0.012f) / _e1002));
} else {
phi_5226_ = exp((_e642 * -0.012f));
}
let _e1009 = phi_5226_;
phi_5227_ = _e1009;
}
let _e1011 = phi_5227_;
return (_e994 * _e1011);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e299 = (*a);
let _e300 = cos(_e299);
let _e301 = (*a);
let _e302 = sin(_e301);
return mat2x2<f32>(vec2<f32>(_e300, -(_e302)), vec2<f32>(_e302, _e300));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var ta_1: vec3<f32>;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var phi_5445_: f32;
var phi_4192_: bool;
var phi_4199_: bool;
var phi_4206_: bool;
var phi_4218_: bool;
var phi_5446_: vec3<f32>;
var phi_5447_: vec3<f32>;
var phi_5448_: vec3<f32>;
let _e308 = given.uVar;
let _e309 = step(0.5f, _e308);
let _e312 = given.uOwn[0i];
if (_e312 == 0f) {
phi_5445_ = 1f;
} else {
phi_5445_ = (floor(((48f * exp2((_e312 * select(1.1f, 0.62f, (_e312 > 0f))))) + 0.5f)) * 0.020833334f);
}
let _e323 = phi_5445_;
prG = _e323;
let _e324 = prG;
prN = (vec2<f32>(48f, 24f) * _e324);
let _e326 = (_e312 != 0f);
if _e326 {
let _e327 = prN;
prN = floor((_e327 + vec2<f32>(0.5f, 0.5f)));
}
phi_4192_ = _e326;
if !(_e326) {
let _e333 = given.uOwn[1i];
phi_4192_ = (_e333 != 0f);
}
let _e336 = phi_4192_;
phi_4199_ = _e336;
if !(_e336) {
let _e340 = given.uOwn[3i];
phi_4199_ = (_e340 != 0f);
}
let _e343 = phi_4199_;
phi_4206_ = _e343;
if !(_e343) {
let _e347 = given.uOwn[5i];
phi_4206_ = (_e347 != 0f);
}
let _e350 = phi_4206_;
prOther = _e350;
let _e351 = (_e309 > 0.5f);
prSteps = select(22i, 12i, _e351);
let _e353 = prOther;
phi_4218_ = _e353;
if !(_e353) {
let _e357 = given.uOwn[4i];
phi_4218_ = (_e357 != 0f);
}
let _e360 = phi_4218_;
if _e360 {
let _e362 = prG;
let _e371 = given.uOwn[4i];
let _e380 = given.uOwn[5i];
let _e385 = prSteps;
prSteps = (_e385 + (((select(4i, 2i, _e351) + i32((12f * max((_e362 - 1f), 0f)))) + i32((select(16f, 9f, _e351) * max(-(_e371), 0f)))) + i32(((_e309 * 24f) * abs(_e380)))));
}
let _e389 = given.uOwn[7i];
phi_5446_ = vec3<f32>(-0.66f, 0.36f, 0.52f);
if (_e389 > 0f) {
phi_5446_ = mix(vec3<f32>(-0.66f, 0.36f, 0.52f), vec3<f32>(0.16f, 0.2f, 0.95f), vec3(_e389));
}
let _e394 = phi_5446_;
phi_5447_ = _e394;
if (_e389 < 0f) {
phi_5447_ = mix(_e394, vec3<f32>(-0.3f, 1.5f, -0.35f), vec3(-(_e389)));
}
let _e400 = phi_5447_;
prSun = normalize(_e400);
let _e402 = prSun;
let _e406 = prSun;
prSun = (_e406 + (step(abs(_e402), vec3<f32>(0.001f, 0.001f, 0.001f)) * 0.002f));
let _e409 = given.uLoop;
let _e410 = (_e409 * 48f);
let _e413 = given.uTime;
let _e415 = sin((_e413 * 0.08f));
ro_3 = vec3<f32>(((_e410 + 1.5f) + (4f * _e415)), (mix(8.6f, 4.6f, _e309) + (0.6f * sin((_e413 * 0.06f)))), mix(-1f, 0.5f, _e309));
let _e425 = (_e410 + 1f);
ta_1 = vec3<f32>((_e425 - (2f * _e415)), 0.8f, mix(10.5f, 8f, _e309));
let _e432 = given.uOwn[4i];
if (_e432 > 0f) {
let _e434 = ro_3;
let _e439 = vec3(_e432);
ro_3 = mix(_e434, vec3<f32>((_e425 + (1.5f * _e415)), mix(17f, 11f, _e309), 10f), _e439);
let _e441 = ta_1;
ta_1 = mix(_e441, vec3<f32>((_e425 + (1.2f * _e415)), 0f, 11.6f), _e439);
}
if (_e432 < 0f) {
let _e447 = ro_3;
let _e449 = ro_3[0u];
let _e454 = vec3(-(_e432));
ro_3 = mix(_e447, vec3<f32>(_e449, mix(3.1f, 1.75f, _e309), mix(-3.4f, -1.6f, _e309)), _e454);
let _e456 = ta_1;
let _e458 = ta_1[0u];
ta_1 = mix(_e456, vec3<f32>(_e458, mix(2.3f, 1.15f, _e309), 10f), _e454);
}
if _e326 {
let _e462 = prG;
let _e465 = ro_3[0u];
let _e467 = prG;
let _e471 = ro_3[1u];
let _e472 = prG;
let _e475 = ro_3[2u];
let _e476 = prG;
ro_3 = vec3<f32>(((_e410 * _e462) + ((_e465 - _e410) * _e467)), (_e471 * _e472), (_e475 * _e476));
let _e479 = prG;
let _e482 = ta_1[0u];
let _e484 = prG;
let _e488 = ta_1[1u];
let _e489 = prG;
let _e492 = ta_1[2u];
let _e493 = prG;
ta_1 = vec3<f32>(((_e410 * _e479) + ((_e482 - _e410) * _e484)), (_e488 * _e489), (_e492 * _e493));
}
let _e496 = ta_1;
let _e497 = ro_3;
let _e499 = normalize((_e496 - _e497));
let _e501 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e499));
param_57 = (0.05f * sin((_e413 * 0.05f)));
let _e506 = rot_f((&param_57));
let _e507 = (*p_4);
(*p_4) = (_e506 * _e507);
let _e512 = (*p_4)[0u];
let _e516 = (*p_4)[1u];
let _e519 = normalize((((_e499 * mix(1.05f, 1f, _e309)) + (_e501 * _e512)) + (cross(_e499, _e501) * _e516)));
if (_e308 < 0.5f) {
let _e521 = ro_3;
param_58 = _e521;
param_59 = _e519;
let _e522 = ivoryBed_f((&param_58), (&param_59));
phi_5448_ = _e522;
} else {
let _e523 = ro_3;
param_60 = _e523;
param_61 = _e519;
let _e524 = beadBed_f((&param_60), (&param_61));
phi_5448_ = _e524;
}
let _e526 = phi_5448_;
param_62 = (_e526 * 1.15f);
let _e528 = tone_f((&param_62));
return _e528;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_63: f32;
var phi_5449_: f32;
let _e302 = given.uStand[0u];
param_63 = _e302;
let _e303 = rot_f((&param_63));
let _e304 = (*p_5);
(*p_5) = (_e303 * _e304);
let _e308 = given.uBend[0u];
if (_e308 > 1.5f) {
let _e310 = (6.2831855f / _e308);
let _e311 = (*p_5);
let _e312 = length(_e311);
if (_e312 > 0.00001f) {
let _e315 = (*p_5)[1u];
let _e317 = (*p_5)[0u];
phi_5449_ = atan2(_e315, _e317);
} else {
phi_5449_ = 0f;
}
let _e320 = phi_5449_;
let _e327 = abs(((_e320 - (floor((_e320 / _e310)) * _e310)) - (3.1415927f / _e308)));
(*p_5) = (vec2<f32>(cos(_e327), sin(_e327)) * _e312);
}
let _e334 = given.uBend[1u];
let _e336 = (*p_5);
let _e337 = (*p_5);
let _e342 = (*p_5);
(*p_5) = (_e342 * max(0.2f, (1f + ((0.55f * _e334) * dot(_e336, _e337)))));
let _e346 = given.uBend[2u];
let _e349 = (*p_5)[1u];
let _e352 = given.uTime;
let _e356 = (*p_5)[1u];
let _e364 = (*p_5)[0u];
let _e369 = (*p_5)[0u];
let _e378 = (*p_5);
(*p_5) = (_e378 + (vec2<f32>((sin(((_e349 * 9f) + (_e352 * 0.53f))) + (0.6f * sin(((_e356 * 21f) - (_e352 * 0.71f))))), (sin(((_e364 * 8f) - (_e352 * 0.47f))) + (0.6f * sin(((_e369 * 19f) + (_e352 * 0.67f)))))) * (0.02f * _e346)));
let _e380 = (*p_5);
let _e383 = given.uStand[3u];
let _e387 = given.uStand;
return ((_e380 / vec2(_e383)) + _e387.yz);
}
fn main_1() {
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec2<f32>;
var phi_5090_: vec2<f32>;
var phi_5091_: vec3<f32>;
let _e307 = gl_FragCoord_1[0u];
let _e310 = given.uRes[1u];
let _e312 = gl_FragCoord_1[1u];
let _e314 = gl_FragCoord_1;
let _e319 = vec4<f32>(_e307, (_e310 - _e312), _e314.z, _e314.w).xy;
let _e321 = given.uRes;
let _e325 = ((_e319 - (_e321 * 0.5f)) / vec2(_e310));
let _e327 = given.uSize;
let _e330 = (_e325 / vec2((0.5f + _e327)));
let _e332 = given.uWorld;
let _e333 = (_e332 > 0.5f);
phi_5090_ = _e330;
if _e333 {
param_64 = _e330;
let _e334 = worldStand_f((&param_64));
phi_5090_ = _e334;
}
let _e336 = phi_5090_;
param_65 = _e336;
let _e337 = render_f((&param_65));
let _e338 = max(_e337, vec3<f32>(0f, 0f, 0f));
phi_5091_ = _e338;
if _e333 {
param_66 = _e338;
param_67 = _e325;
let _e339 = worldColour_f((&param_66), (&param_67));
phi_5091_ = _e339;
}
let _e341 = phi_5091_;
param_68 = _e341;
let _e343 = given.uHue;
param_69 = _e343;
let _e344 = hueShift_f((&param_68), (&param_69));
param_70 = _e344;
let _e345 = grade_f((&param_70));
let _e347 = given.uTime;
param_71 = (_e319 + vec2((fract(_e347) * 91.7f)));
let _e352 = hash21_f((&param_71));
let _e357 = clamp((_e345 + vec3(((_e352 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e357.x, _e357.y, _e357.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
