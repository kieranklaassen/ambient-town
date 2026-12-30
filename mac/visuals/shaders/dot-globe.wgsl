struct Dot {
c: vec3<f32>,
r: f32,
hue: vec3<f32>,
loud: f32,
ring: f32,
}
struct Lamp {
c: vec3<f32>,
r: f32,
hue: vec3<f32>,
loud: f32,
ring: f32,
dir: vec3<f32>,
h: f32,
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
var<private> gOff: f32;
var<private> gSgn: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> gNow: vec3<f32>;
var<private> gNR: f32;
var<private> own6_: f32;
var<private> gRest: f32;
var<private> own1_: f32;
var<private> own2_: f32;
var<private> gMany: f32;
var<private> gR: f32;
var<private> gLong: f32;
var<private> gPx: vec3<f32>;
var<private> gPy: vec3<f32>;
var<private> own4_: f32;
var<private> own5_: f32;
var<private> gStep: f32;
var<private> gTwo: f32;
var<private> gNE: f32;
var<private> gAt: f32;
var<private> gBack: vec3<f32>;
var<private> own7_: f32;
var<private> own0_: f32;
var<private> own3_: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e301 = (*p);
(*p) = fract((_e301 * vec2<f32>(105.354f, 406.228f)));
let _e304 = (*p);
let _e305 = (*p);
let _e308 = (*p);
(*p) = (_e308 + vec2(dot(_e304, (_e305 + vec2<f32>(47.04f, 47.04f)))));
let _e312 = (*p)[0u];
let _e314 = (*p)[1u];
return fract((_e312 * _e314));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e301 = (*c);
let _e309 = (*c)[2u];
let _e313 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e301.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e313)) * _e309);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e303 = (*c_1);
let _e308 = (*c_1);
let _e314 = (*c_1)[2u];
let _e316 = (*c_1)[1u];
let _e319 = mix(vec4<f32>(_e303.z, _e303.y, -1f, 0.6666667f), vec4<f32>(_e308.y, _e308.z, 0f, -0.33333334f), vec4(step(_e314, _e316)));
q = _e319;
let _e322 = (*c_1)[0u];
let _e327 = (*c_1)[0u];
let _e332 = q[0u];
let _e333 = (*c_1)[0u];
r = mix(vec4<f32>(_e319.x, _e319.y, _e319.w, _e322), vec4<f32>(_e327, _e319.y, _e319.z, _e319.x), vec4(step(_e332, _e333)));
let _e338 = r[0u];
let _e340 = r[3u];
let _e342 = r[1u];
let _e344 = (_e338 - min(_e340, _e342));
let _e346 = r[2u];
let _e347 = r[3u];
let _e348 = r[1u];
let _e355 = r[0u];
let _e358 = r[0u];
return vec3<f32>(abs((_e346 + ((_e347 - _e348) / ((6f * _e344) + 0.000001f)))), (_e344 / (_e355 + 0.000001f)), _e358);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5150_: bool;
let _e305 = given.uCalm;
let _e306 = (_e305 <= 0f);
phi_5150_ = _e306;
if _e306 {
let _e308 = given.uPull;
phi_5150_ = (_e308 <= 0f);
}
let _e311 = phi_5150_;
if _e311 {
let _e312 = (*c_2);
return _e312;
}
let _e313 = (*c_2);
param = _e313;
let _e314 = gradeToHsv_f((&param));
h = _e314;
let _e316 = given.uArcMid;
let _e318 = given.uArcWide;
let _e320 = h[0u];
let _e328 = h[1u];
let _e331 = h[2u];
param_1 = vec3<f32>(fract((_e316 + (_e318 * sin((6.2831855f * (_e320 - 0.32f)))))), (_e328 * 0.9f), _e331);
let _e333 = gradeToRgb_f((&param_1));
let _e334 = (*c_2);
let _e336 = given.uPull;
(*c_2) = mix(_e334, _e333, vec3(_e336));
let _e339 = (*c_2);
let _e341 = (*c_2);
(*c_2) = mix(_e341, vec3(dot(_e339, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e305));
let _e345 = min(_e305, 0.5f);
let _e346 = (*c_2);
return ((_e346 * (1f - (0.2f * _e345))) + vec3((0.024f * _e345)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e302 = (*turn);
let _e303 = (_e302 * 6.2831855f);
let _e304 = cos(_e303);
let _e305 = (*c_3);
let _e307 = (*c_3);
let _e312 = (*c_3);
return (((_e305 * _e304) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e307) * sin(_e303))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e312)) * (1f - _e304)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e301 = (*c_4);
return dot(_e301, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5939_: f32;
var phi_5940_: vec3<f32>;
var phi_5941_: f32;
let _e305 = (*c_5);
let _e309 = given.uTouch[0u];
(*c_5) = (min(_e305, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e309)));
let _e313 = (*c_5);
let _e316 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e313, vec3((1f + (select(1.1f, 0.7f, (_e316 < 0f)) * _e316)))), vec3<f32>(0f, 0f, 0f));
let _e324 = (*c_5);
param_2 = _e324;
let _e325 = worldLight_f((&param_2));
let _e328 = given.uTouch[3u];
phi_5939_ = _e325;
if (_e328 > 0f) {
let _e330 = (*c_5);
(*c_5) = max((_e330 + vec3((_e328 * (1f - (2f * min(_e325, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e338 = (*c_5);
param_3 = _e338;
let _e339 = worldLight_f((&param_3));
phi_5939_ = _e339;
}
let _e341 = phi_5939_;
let _e343 = given.uToned;
if (_e343 > 0f) {
let _e345 = clamp(_e341, 0f, 1f);
if (_e345 < 0.5f) {
let _e349 = given.uTones[0i];
let _e352 = given.uTones[1i];
phi_5940_ = mix(_e349, _e352, vec3(smoothstep(0f, 0.5f, _e345)));
} else {
let _e358 = given.uTones[1i];
let _e361 = given.uTones[2i];
phi_5940_ = mix(_e358, _e361, vec3(smoothstep(0.5f, 1f, _e345)));
}
let _e366 = phi_5940_;
let _e367 = (*c_5);
(*c_5) = mix(_e367, _e366, vec3(_e343));
}
let _e370 = (*c_5);
param_4 = _e370;
let _e371 = worldLight_f((&param_4));
let _e373 = (*c_5);
let _e376 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e371), _e373, vec3((1f + (select(1.2f, 1f, (_e376 < 0f)) * _e376)))), vec3<f32>(0f, 0f, 0f));
let _e386 = given.uMist[3u];
if (_e386 > 0f) {
let _e389 = (*p_1)[1u];
let _e391 = clamp((0.5f + _e389), 0f, 1f);
let _e393 = given.uMistFrom;
if (_e393 < 0f) {
phi_5941_ = mix(1f, (1f - _e391), -(_e393));
} else {
phi_5941_ = mix(1f, _e391, _e393);
}
let _e400 = phi_5941_;
let _e401 = (*c_5);
let _e403 = given.uMist;
(*c_5) = mix(_e401, _e403.xyz, vec3(clamp((_e386 * mix(1f, (1.4f * _e400), abs(_e393))), 0f, 1f)));
}
let _e412 = (*c_5);
let _e414 = given.uEdge;
let _e415 = (*p_1);
return (_e412 * (1f - (_e414 * smoothstep(0.3f, 1.05f, length((_e415 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e301 = (*c_6);
(*c_6) = max(_e301, vec3<f32>(0f, 0f, 0f));
let _e304 = (*c_6)[0u];
let _e306 = (*c_6)[1u];
let _e308 = (*c_6)[2u];
let _e310 = max(_e304, max(_e306, _e308));
let _e313 = (1f + _e310);
let _e315 = (*c_6);
(*c_6) = (_e315 * ((1f + (_e310 * 0.1f)) / _e313));
let _e317 = (*c_6);
(*c_6) = mix(_e317, vec3((_e310 / _e313)), vec3(clamp(((_e310 * 0.12f) - 0.1f), 0f, 1f)));
let _e325 = (*c_6);
return pow(_e325, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn shown_f(col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e302 = (*col);
param_5 = (_e302 * 1.25f);
let _e304 = tone_f((&param_5));
let _e305 = own4_;
let _e306 = own5_;
let _e309 = max(_e305, (0.75f * max(_e306, 0f)));
if (_e309 <= 0f) {
return _e304;
}
let _e311 = (*col);
return mix(_e304, pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e311, vec3<f32>(0f, 0f, 0f)) * -1.75f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f)), vec3(clamp(_e309, 0f, 1f)));
}
fn sun_f() -> vec3<f32> {
var phi_5366_: f32;
let _e300 = gPx;
let _e302 = gPy;
let _e305 = gPx;
let _e306 = gPy;
let _e308 = gSgn;
if (_e308 > 0f) {
let _e310 = own4_;
phi_5366_ = (-0.08f - (0.5f * max(_e310, 0f)));
} else {
phi_5366_ = -0.65f;
}
let _e315 = phi_5366_;
return normalize((((_e300 * -0.8f) + (_e302 * 0.45f)) + (cross(_e305, _e306) * _e315)));
}
fn dayAt_f(dir: ptr<function, vec3<f32>>) -> f32 {
let _e301 = gSgn;
if (_e301 < 0f) {
let _e303 = (*dir);
return (0.75f + (0.25f * _e303.y));
}
let _e307 = (*dir);
let _e308 = sun_f();
return smoothstep(-0.15f, 0.8f, dot(_e307, _e308));
}
fn stuff_f(was: ptr<function, vec3<f32>>, back: ptr<function, vec3<f32>>, d: ptr<function, Lamp>, n: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_6: vec3<f32>;
var phi_5367_: vec3<f32>;
var phi_5368_: vec3<f32>;
let _e306 = own4_;
let _e307 = max(_e306, 0f);
let _e308 = own5_;
let _e310 = max(-(_e308), 0f);
let _e311 = own5_;
let _e315 = max(max(_e311, 0f), (_e307 * (1f - _e310)));
let _e316 = (*n);
let _e317 = (*v);
let _e320 = clamp(-(dot(_e316, _e317)), 0f, 1f);
let _e321 = sun_f();
let _e322 = (*was);
let _e324 = (*d).hue;
let _e325 = (*d).hue;
let _e328 = (_e324 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e325 * 0.65f)));
phi_5367_ = _e322;
if (_e315 > 0f) {
let _e330 = (*n);
let _e334 = clamp(((dot(_e330, _e321) * 0.7f) + 0.3f), 0f, 1f);
let _e336 = (*d).dir;
param_6 = _e336;
let _e337 = dayAt_f((&param_6));
let _e338 = own5_;
let _e340 = mix(1f, _e337, max(_e338, 0f));
let _e351 = (*d).loud;
let _e356 = (*d).h;
let _e360 = (*v);
let _e361 = (*n);
let _e370 = (*d).hue;
let _e371 = (*d).loud;
let _e373 = (*d).loud;
let _e386 = (*d).hue;
let _e389 = (*d).ring;
phi_5367_ = mix(_e322, (((((((_e328 * ((0.14f + (0.1f * _e307)) + ((1.3f * _e334) * _e334))) * (0.03f + (0.97f * _e340))) * (0.75f + (0.5f * _e351))) * (0.9f + (0.2f * _e356))) + vec3(((pow(clamp(dot(reflect(_e360, _e361), _e321), 0f, 1f), 18f) * 0.16f) * _e340))) + (((((_e370 * _e371) * _e373) * (0.05f + (0.04f * (1f - _e340)))) * (0.15f + (0.6f * _e320))) * (1f - (0.7f * _e307)))) + ((mix(_e386, vec3<f32>(1f, 0.92f, 0.82f), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e389) * 1.3f)), vec3(_e315));
}
let _e396 = phi_5367_;
phi_5368_ = _e396;
if (_e310 > 0f) {
let _e398 = (1f - _e320);
let _e399 = (_e398 * _e398);
let _e400 = (*back);
let _e401 = (*d).hue;
let _e413 = (*d).hue;
let _e415 = (*d).loud;
let _e419 = (*d).loud;
let _e433 = (*v);
let _e434 = (*n);
let _e440 = (*n);
let _e442 = (*v);
let _e454 = (*d).loud;
let _e460 = (*d).h;
let _e467 = (*d).hue;
let _e469 = (*d).ring;
phi_5368_ = mix(_e396, (mix((mix((((_e400 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e401 * 0.6f)), vec3((0.35f + (0.5f * _e307))))) * (1f - ((0.55f * _e307) * _e399))) + ((_e413 * ((_e399 * (0.4f + (1.3f * _e415))) + (0.1f * _e419))) * (1f - (0.6f * _e307)))), (_e328 * 0.4f), vec3(((_e307 * sqrt(_e399)) * 0.7f))) + (vec3<f32>(1f, 0.97f, 0.92f) * ((pow(clamp(dot(reflect(_e433, _e434), _e321), 0f, 1f), 50f) * 0.9f) + ((0.25f * smoothstep(0.75f, 0.8f, clamp(dot(_e440, normalize((-(_e321) + (_e442 * -0.6f)))), 0f, 1f))) * _e399)))), (_e328 * (0.12f + (0.5f * _e454))), vec3(((smoothstep(0.8f, 0.97f, _e320) * (0.35f + (0.65f * _e460))) * 0.85f))) + ((_e467 * _e469) * (0.2f + _e399))), vec3(_e310));
}
let _e477 = phi_5368_;
return _e477;
}
fn shadeDot_f(d_1: ptr<function, Dot>, ndv: ptr<function, f32>) -> vec3<f32> {
let _e303 = (*d_1).hue;
let _e305 = (*d_1).loud;
let _e307 = (*ndv);
let _e309 = (*ndv);
let _e311 = (*ndv);
let _e316 = (*ndv);
let _e317 = (*ndv);
let _e318 = (_e316 * _e317);
let _e319 = (_e318 * _e318);
let _e320 = (*d_1).hue;
let _e325 = (*d_1).loud;
let _e327 = (*d_1).loud;
let _e330 = (*ndv);
let _e331 = (1f - _e330);
let _e332 = (*d_1).hue;
let _e335 = (*d_1).loud;
let _e340 = (*ndv);
let _e344 = (*d_1).hue;
let _e347 = (*d_1).ring;
let _e349 = (*ndv);
let _e351 = (*ndv);
return ((((((_e303 * _e305) * (0.06f + (((1.2f * _e307) * _e309) * sqrt(_e311)))) + (((((mix(_e320, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e319) * _e319) * _e319) * _e325) * _e327)) + (((_e332 * _e331) * _e331) * (0.03f + (0.5f * _e335)))) + (vec3<f32>(0.03f, 0.04f, 0.06f) * (0.4f + _e340))) + ((mix(_e344, vec3<f32>(1f, 0.92f, 0.82f), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e347) * (0.15f + ((0.85f * _e349) * _e351))));
}
fn bump_f(x: ptr<function, f32>) -> f32 {
let _e301 = (*x);
let _e302 = (*x);
(*x) = clamp((1f - (_e301 * _e302)), 0f, 1f);
let _e306 = (*x);
let _e307 = (*x);
return (_e306 * _e307);
}
fn stemDist_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> f32 {
let _e305 = (*b);
let _e306 = (*a);
let _e307 = (_e305 - _e306);
let _e308 = (*ro);
let _e309 = (*a);
let _e310 = (_e308 - _e309);
let _e312 = (*rd);
let _e313 = dot(_e307, _e312);
let _e315 = (*rd);
let _e324 = (*a);
let _e326 = (_e324 + (_e307 * clamp(((dot(_e307, _e310) - (dot(_e315, _e310) * _e313)) / max((dot(_e307, _e307) - (_e313 * _e313)), 0.00001f)), 0f, 1f)));
let _e327 = (*ro);
let _e329 = (*rd);
(*t) = dot((_e326 - _e327), _e329);
let _e331 = (*ro);
let _e332 = (*rd);
let _e333 = (*t);
return length(((_e331 + (_e332 * _e333)) - _e326));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_274_: bool;
var phi_281_: bool;
var phi_288_: bool;
let _e302 = (*uv)[0u];
let _e303 = (_e302 < 0f);
phi_274_ = _e303;
if !(_e303) {
let _e305 = (*uv)[0u];
phi_274_ = (_e305 > 1f);
}
let _e308 = phi_274_;
phi_281_ = _e308;
if !(_e308) {
let _e311 = (*uv)[1u];
phi_281_ = (_e311 < 0f);
}
let _e314 = phi_281_;
phi_288_ = _e314;
if !(_e314) {
let _e317 = (*uv)[1u];
phi_288_ = (_e317 > 1f);
}
let _e320 = phi_288_;
if _e320 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e321 = (*uv);
let _e322 = textureSample(uMapT, uMapS, _e321);
return _e322;
}
fn lampAt_f(row: ptr<function, f32>, k: ptr<function, f32>, n_1: ptr<function, f32>, slide: ptr<function, f32>, st: ptr<function, f32>, ct: ptr<function, f32>) -> Lamp {
var uv_1: vec2<f32>;
var param_7: vec2<f32>;
var m: vec4<f32>;
var param_8: vec2<f32>;
var d_2: Lamp;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var phi_5356_: vec3<f32>;
var phi_5354_: f32;
var phi_5357_: f32;
var phi_5359_: f32;
var phi_5365_: f32;
let _e314 = (*k);
let _e316 = (*n_1);
let _e318 = (*row);
let _e320 = gNR;
uv_1 = vec2<f32>(((_e314 + 0.5f) / _e316), ((_e318 + 0.5f) / _e320));
let _e324 = uv_1[0u];
let _e326 = gOff;
let _e328 = (*slide);
let _e329 = (((_e324 * 6.2831855f) - _e326) - _e328);
let _e330 = (*k);
let _e331 = (*row);
param_7 = vec2<f32>(_e330, _e331);
let _e333 = hash21_f((&param_7));
let _e336 = fract(((_e333 * 57.31f) + 0.37f));
let _e337 = own6_;
let _e338 = max(_e337, 0f);
let _e339 = own6_;
let _e341 = max(-(_e339), 0f);
let _e342 = (*st);
let _e343 = (*ct);
let _e344 = (*st);
let _e346 = own6_;
phi_5356_ = vec3<f32>(_e342, _e343, _e344);
phi_5354_ = _e329;
if (_e346 > 0f) {
let _e348 = own6_;
let _e353 = gNR;
let _e354 = ((((_e348 * 0.75f) * (_e336 - 0.5f)) * 3.1415927f) / _e353);
let _e355 = (*st);
let _e356 = (*ct);
let _e359 = (*ct);
let _e360 = (*st);
let _e363 = (*st);
let _e364 = (*ct);
let _e368 = own6_;
let _e372 = (*n_1);
phi_5356_ = vec3<f32>((_e355 + (_e356 * _e354)), (_e359 - (_e360 * _e354)), (_e363 + (_e364 * _e354)));
phi_5354_ = (_e329 + ((((_e368 * 0.75f) * (_e333 - 0.5f)) / _e372) * 6.2831855f));
}
let _e377 = phi_5356_;
let _e379 = phi_5354_;
let _e380 = gSgn;
if (_e380 < 0f) {
let _e383 = uv_1[1u];
uv_1[1u] = (_e383 * 1.62f);
}
let _e385 = uv_1;
param_8 = _e385;
let _e386 = piece_f((&param_8));
m = _e386;
let _e390 = (_e377 * vec3<f32>(cos(_e379), 1f, sin(_e379)));
let _e392 = m[3u];
let _e394 = given.uEnergy;
let _e398 = clamp((_e392 * (0.6f + (0.6f * _e394))), 0f, 1f);
let _e400 = m[3u];
d_2.hue = (_e386.xyz / vec3(max(_e400, 0.001f)));
let _e405 = d_2.hue;
let _e408 = d_2.hue;
d_2.hue = max(mix(vec3(dot(_e405, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e408, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e411 = uv_1[0u];
let _e413 = given.uLoop;
let _e419 = (*st);
param_9 = (((fract(((_e411 - _e413) + 0.5f)) - 0.5f) * 6.4f) * _e419);
let _e421 = bump_f((&param_9));
let _e422 = gNow;
let _e425 = (10.186f * length((_e390 - _e422)));
let _e427 = given.uHits;
if (_e427 > 0.01f) {
param_10 = ((_e425 - ((1f - _e427) * 15f)) * 0.45f);
let _e433 = bump_f((&param_10));
let _e436 = given.uCue;
param_11 = ((_e425 - ((1f - _e436) * 21f)) * 0.3f);
let _e442 = bump_f((&param_11));
phi_5357_ = ((_e427 * _e433) + ((0.7f * _e436) * _e442));
} else {
phi_5357_ = 0f;
}
let _e446 = phi_5357_;
d_2.ring = _e446;
let _e451 = d_2.ring;
d_2.ring = (_e451 + ((0.3f * _e427) * step(0.72f, _e336)));
let _e454 = sqrt(_e398);
let _e459 = d_2.ring;
d_2.dir = _e390;
d_2.h = _e333;
let _e464 = (*row);
let _e465 = gNR;
let _e471 = (0.5f + (0.5f * sin((((_e464 / _e465) * 37f) + 1f))));
let _e474 = given.uKind[1i];
let _e477 = given.uKind[0i];
let _e479 = uv_1[1u];
let _e485 = given.uKind[2i];
let _e495 = given.uKind[3i];
let _e501 = d_2.hue;
let _e502 = m[3u];
d_2.hue = mix(mix(mix(mix(_e474, _e477, vec3(smoothstep(0.2f, 0.8f, _e479))), _e485, vec3((((0.7f * step(0.62f, _e336)) * _e338) + (0.25f * _e336)))), mix(_e485, _e495, vec3(_e333)), vec3((_e341 * _e471))), _e501, vec3(smoothstep(0f, 0.25f, _e502)));
let _e507 = gRest;
let _e508 = gRest;
d_2.loud = sqrt(((_e398 * _e398) + ((_e507 * _e508) * 0.06f)));
let _e516 = d_2.ring;
let _e518 = ((0.08f + (0.28f * _e454)) + (0.14f * _e516));
let _e520 = gRest;
let _e521 = gRest;
let _e531 = mix(1f, smoothstep(0.3f, 0.42f, fract(((_e333 * 31.7f) + _e336))), _e338);
let _e541 = (min(0.37f, sqrt(((_e518 * _e518) + ((_e520 * _e521) * 0.028f)))) * ((_e531 * mix(1f, (0.4f + ((1.25f * _e336) * _e336)), _e338)) * mix(1f, (0.45f + (0.75f * _e471)), _e341)));
let _e542 = d_2.loud;
d_2.loud = (_e542 * _e531);
let _e544 = own1_;
if (_e544 < 0f) {
let _e549 = own1_;
phi_5359_ = mix(_e541, (_e531 * (0.52f + (0.4f * _e541))), -(_e549));
} else {
let _e552 = own1_;
phi_5359_ = (_e541 * mix(1f, 0.36f, _e552));
}
let _e556 = phi_5359_;
d_2.r = max(0.004f, _e556);
let _e559 = own2_;
let _e564 = d_2.loud;
let _e568 = gMany;
let _e572 = own1_;
let _e578 = (((((1.3f * _e398) * _e454) * (0.25f + (0.75f * _e421))) + (0.8f * _e459)) + (((max(_e559, 0f) * ((0.7f + ((1.9f * _e336) * _e336)) + (0.9f * _e564))) * (0.6f + (0.4f * _e568))) + ((max(-(_e572), 0f) * 0.16f) * _e333)));
let _e579 = own2_;
phi_5365_ = _e578;
if (_e579 < 0f) {
let _e581 = gOff;
let _e584 = (*ct);
let _e589 = (0.5f + (0.5f * cos((((_e379 + _e581) * 9f) + (2.6f * _e584)))));
let _e590 = own2_;
let _e593 = gMany;
let _e597 = (*st);
phi_5365_ = (_e578 + (((((_e590 * -2.1f) * _e593) * _e589) * _e589) * clamp((_e597 * 1.6f), 0f, 1f)));
}
let _e603 = phi_5365_;
let _e604 = gR;
let _e605 = gSgn;
let _e606 = d_2.r;
let _e607 = gLong;
d_2.c = (_e390 * (_e604 + (_e605 * ((0.03f + (_e606 * _e607)) + _e603))));
let _e615 = d_2;
return _e615;
}
fn slid_f(row_1: ptr<function, f32>) -> f32 {
let _e301 = (*row_1);
let _e302 = gNR;
let _e303 = (_e301 / _e302);
let _e304 = own6_;
let _e309 = given.uTime;
return (max(-(_e304), 0f) * ((0.55f * sin(((_e303 * 17f) + (_e309 * 0.11f)))) + (0.4f * sin(((_e303 * 41f) - (_e309 * 0.16f))))));
}
fn lamps_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, tA: ptr<function, f32>, tB: ptr<function, f32>, wall: ptr<function, f32>, blur: ptr<function, f32>) -> vec4<f32> {
var bd: Lamp;
var P: vec3<f32>;
var param_12: f32;
var d_3: Lamp;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var Q: vec3<f32>;
var param_24: f32;
var d_4: Lamp;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var e: Lamp;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var was_1: Dot;
var param_39: Dot;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: Lamp;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var phi_5395_: f32;
var phi_5387_: vec3<f32>;
var phi_5378_: f32;
var phi_5371_: f32;
var phi_5370_: f32;
var phi_5369_: i32;
var phi_5439_: vec3<f32>;
var phi_5401_: f32;
var phi_5394_: f32;
var phi_5386_: vec3<f32>;
var phi_5377_: f32;
var phi_5372_: i32;
var phi_5473_: f32;
var phi_5441_: vec3<f32>;
var phi_5373_: f32;
var phi_5399_: f32;
var phi_5392_: f32;
var phi_5384_: vec3<f32>;
var phi_5375_: f32;
var phi_5374_: i32;
var phi_5475_: f32;
var phi_5443_: vec3<f32>;
var phi_2227_: bool;
var phi_5487_: f32;
var phi_5479_: f32;
var phi_5397_: f32;
var phi_5388_: f32;
var phi_2344_: bool;
var phi_5499_: f32;
var phi_5449_: vec3<f32>;
var phi_5498_: f32;
var phi_5445_: vec3<f32>;
var local: f32;
var phi_2555_: bool;
var phi_5431_: vec3<f32>;
var phi_5427_: i32;
var phi_5429_: vec3<f32>;
var phi_5428_: vec3<f32>;
var local_1: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var phi_5468_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
let _e347 = (*tB);
let _e348 = (*tA);
let _e349 = (_e347 - _e348);
let _e350 = gStep;
let _e353 = gTwo;
let _e357 = i32(min(ceil((_e349 / _e350)), select(18f, 12f, (_e353 > 1f))));
let _e358 = gTwo;
let _e359 = i32(_e358);
let _e362 = gTwo;
let _e364 = select(0f, 0.5f, (_e362 > 1f));
bd.r = 1f;
bd.loud = 0f;
bd.ring = 0f;
bd.hue = vec3<f32>(0f, 0f, 0f);
bd.c = vec3<f32>(0f, 0f, 0f);
bd.dir = vec3<f32>(0f, 1f, 0f);
bd.h = 0f;
let _e372 = gLong;
let _e374 = ((1f / _e372) - 1f);
let _e375 = gLong;
phi_5395_ = 0f;
phi_5387_ = vec3<f32>(0f, 0f, 0f);
phi_5378_ = 1000000000f;
phi_5371_ = 0f;
phi_5370_ = 1000000000f;
phi_5369_ = 0i;
phi_5439_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e379 = phi_5395_;
let _e381 = phi_5387_;
let _e383 = phi_5378_;
let _e385 = phi_5371_;
let _e387 = phi_5370_;
let _e389 = phi_5369_;
let _e391 = phi_5439_;
local = _e387;
local_1 = _e381;
local_2 = _e379;
local_3 = _e391;
local_4 = _e387;
local_5 = _e385;
local_6 = _e385;
local_7 = _e385;
local_8 = _e385;
local_9 = _e379;
local_10 = _e385;
if (_e389 < 18i) {
if (_e389 >= _e357) {
break;
}
let _e394 = (*tA);
let _e398 = (_e394 + ((f32(_e389) + 0.5f) * (_e349 / f32(_e357))));
if ((_e398 > (_e387 + max((_e375 * 0.3f), 0.6f))) && (_e385 > 0.95f)) {
break;
}
let _e403 = (*ro_1);
let _e404 = (*rd_1);
let _e406 = (_e403 + (_e404 * _e398));
P = _e406;
let _e408 = P[1u];
let _e414 = P[2u];
let _e416 = P[0u];
let _e418 = gOff;
let _e419 = (atan2(_e414, _e416) + _e418);
let _e421 = (acos(clamp((_e408 / length(_e406)), -1f, 1f)) * 0.31830987f);
let _e422 = gNR;
phi_5401_ = _e387;
phi_5394_ = _e379;
phi_5386_ = _e381;
phi_5377_ = _e383;
phi_5372_ = 0i;
phi_5473_ = _e385;
phi_5441_ = _e391;
loop {
let _e427 = phi_5401_;
let _e429 = phi_5394_;
let _e431 = phi_5386_;
let _e433 = phi_5377_;
let _e435 = phi_5372_;
let _e437 = phi_5473_;
let _e439 = phi_5441_;
local_11 = _e429;
local_12 = _e431;
local_13 = _e433;
local_14 = _e437;
local_15 = _e427;
local_16 = _e439;
if (_e435 < 2i) {
if (_e435 >= _e359) {
break;
}
let _e444 = gNR;
let _e446 = clamp((floor(((_e421 * _e422) - _e364)) + f32(_e435)), 0f, (_e444 - 1f));
let _e448 = gNR;
let _e450 = (((_e446 + 0.5f) / _e448) * 3.1415927f);
let _e451 = sin(_e450);
let _e453 = gNE;
let _e457 = max(3f, floor(((_e453 * _e451) + 0.5f)));
param_12 = _e446;
let _e458 = slid_f((&param_12));
let _e463 = (fract((0.15915494f * (_e419 + _e458))) * _e457);
let _e465 = floor((_e463 - _e364));
let _e466 = gTwo;
if (_e466 > 1f) {
let _e468 = gNR;
phi_5373_ = smoothstep(1f, 0.55f, abs((((_e421 * _e468) - _e446) - 0.5f)));
} else {
phi_5373_ = 1f;
}
let _e475 = phi_5373_;
phi_5399_ = _e427;
phi_5392_ = _e429;
phi_5384_ = _e431;
phi_5375_ = _e433;
phi_5374_ = 0i;
phi_5475_ = _e437;
phi_5443_ = _e439;
loop {
let _e477 = phi_5399_;
let _e479 = phi_5392_;
let _e481 = phi_5384_;
let _e483 = phi_5375_;
let _e485 = phi_5374_;
let _e487 = phi_5475_;
let _e489 = phi_5443_;
local_17 = _e477;
local_18 = _e479;
local_19 = _e481;
local_20 = _e483;
local_21 = _e487;
local_22 = _e489;
if (_e485 < 2i) {
if (_e485 >= _e359) {
break;
}
let _e492 = f32(_e485);
let _e493 = (_e465 + _e492);
param_13 = _e446;
param_14 = (_e493 - (floor((_e493 / _e457)) * _e457));
param_15 = _e457;
param_16 = _e458;
param_17 = _e451;
param_18 = cos(_e450);
let _e498 = lampAt_f((&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
d_3 = _e498;
let _e500 = d_3.c;
let _e501 = (*ro_1);
let _e502 = (_e500 - _e501);
let _e504 = d_3.dir;
let _e505 = d_3.dir;
let _e509 = (_e502 + ((_e504 * dot(_e502, _e505)) * _e374));
let _e510 = (*rd_1);
let _e511 = d_3.dir;
let _e512 = (*rd_1);
let _e513 = d_3.dir;
let _e517 = (_e510 + ((_e511 * dot(_e512, _e513)) * _e374));
let _e519 = max(dot(_e517, _e517), 0.0001f);
let _e521 = (dot(_e509, _e517) / _e519);
let _e527 = sqrt(max((dot(_e509, _e509) - ((_e521 * _e521) * _e519)), 0f));
let _e531 = given.uRes[1u];
let _e534 = (*blur);
let _e537 = d_3.r;
let _e541 = d_3.r;
let _e543 = min(clamp(((0.012f + ((_e521 * 1.2f) / _e531)) + _e534), 0.004f, max((0.49f - _e537), 0.012f)), max(_e541, 0.02f));
let _e544 = d_3.r;
let _e546 = d_3.r;
let _e548 = smoothstep((_e544 + _e543), (_e546 - _e543), _e527);
let _e549 = (_e548 > 0f);
phi_2227_ = _e549;
if _e549 {
phi_2227_ = ((_e521 + (6f * (1f - _e548))) < _e483);
}
let _e555 = phi_2227_;
phi_5487_ = _e483;
phi_5479_ = _e487;
phi_5397_ = _e477;
if _e555 {
bd = _e498;
phi_5487_ = (_e521 + (6f * (1f - _e548)));
phi_5479_ = _e548;
phi_5397_ = _e521;
}
let _e560 = phi_5487_;
let _e562 = phi_5479_;
let _e564 = phi_5397_;
let _e565 = own6_;
let _e570 = d_3.r;
let _e574 = clamp((((0.5f - (0.22f * max(_e565, 0f))) - _e527) / max((0.5f - _e570), 0.05f)), 0f, 1f);
let _e575 = gTwo;
local_23 = _e564;
local_26 = _e560;
local_27 = _e562;
phi_5388_ = _e574;
if (_e575 > 1f) {
phi_5388_ = (_e574 * (_e475 * smoothstep(1f, 0.55f, abs((((_e463 - _e465) - _e492) - 0.5f)))));
}
let _e585 = phi_5388_;
let _e587 = d_3.hue;
let _e589 = d_3.loud;
let _e590 = d_3.loud;
let _e591 = (_e589 * _e590);
let _e594 = d_3.ring;
let _e602 = own2_;
local_25 = max(_e481, (((_e587 * (0.4f * (_e591 + _e594))) * _e585) * _e585));
phi_5498_ = _e479;
phi_5445_ = _e489;
if (_e602 > 0f) {
let _e604 = d_3.dir;
let _e605 = gR;
let _e607 = (*ro_1);
param_19 = _e607;
let _e608 = (*rd_1);
param_20 = _e608;
param_21 = (_e604 * _e605);
let _e609 = d_3.c;
param_22 = _e609;
let _e610 = stemDist_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
let _e611 = param_23;
let _e613 = ((_e611 * 0.9f) / _e531);
let _e622 = d_3.r;
let _e624 = ((smoothstep((_e613 + 0.034f), max((_e613 + 0.0019999985f), 0f), _e610) * min(1f, (0.03f / (0.018f + _e613)))) * step(0.02f, _e622));
let _e625 = (_e624 > _e479);
phi_2344_ = _e625;
if _e625 {
phi_2344_ = (_e611 < (_e564 + 0.3f));
}
let _e629 = phi_2344_;
phi_5499_ = _e479;
phi_5449_ = _e489;
if _e629 {
let _e630 = d_3.hue;
let _e631 = d_3.loud;
let _e634 = own4_;
phi_5499_ = _e624;
phi_5449_ = (_e630 * mix((0.18f + (0.6f * _e631)), 0.4f, max(_e634, 0f)));
}
let _e639 = phi_5499_;
let _e641 = phi_5449_;
phi_5498_ = _e639;
phi_5445_ = _e641;
}
let _e643 = phi_5498_;
let _e645 = phi_5445_;
local_24 = _e643;
local_28 = _e645;
continue;
} else {
break;
}
continuing {
let _e1021 = local_23;
phi_5399_ = _e1021;
let _e1024 = local_24;
phi_5392_ = _e1024;
let _e1027 = local_25;
phi_5384_ = _e1027;
let _e1030 = local_26;
phi_5375_ = _e1030;
phi_5374_ = (_e485 + 1i);
let _e1034 = local_27;
phi_5475_ = _e1034;
let _e1037 = local_28;
phi_5443_ = _e1037;
}
}
continue;
} else {
break;
}
continuing {
let _e1001 = local_17;
phi_5401_ = _e1001;
let _e1004 = local_18;
phi_5394_ = _e1004;
let _e1007 = local_19;
phi_5386_ = _e1007;
let _e1010 = local_20;
phi_5377_ = _e1010;
phi_5372_ = (_e435 + 1i);
let _e1014 = local_21;
phi_5473_ = _e1014;
let _e1017 = local_22;
phi_5441_ = _e1017;
}
}
continue;
} else {
break;
}
continuing {
let _e982 = local_11;
phi_5395_ = _e982;
let _e985 = local_12;
phi_5387_ = _e985;
let _e988 = local_13;
phi_5378_ = _e988;
let _e991 = local_14;
phi_5371_ = _e991;
let _e994 = local_15;
phi_5370_ = _e994;
phi_5369_ = (_e389 + 1i);
let _e998 = local_16;
phi_5439_ = _e998;
}
}
let _e650 = local;
gAt = _e650;
let _e651 = gBack;
let _e652 = own4_;
let _e653 = max(_e652, 0f);
let _e654 = (*wall);
phi_5428_ = _e651;
if (_e654 > 0.5f) {
let _e656 = (*ro_1);
let _e657 = (*rd_1);
let _e658 = (*tB);
let _e660 = (_e656 + (_e657 * _e658));
Q = _e660;
let _e662 = Q[1u];
let _e667 = (acos(clamp((_e662 / length(_e660)), -1f, 1f)) * 0.31830987f);
let _e668 = gNR;
let _e671 = gNR;
let _e673 = clamp(floor((_e667 * _e668)), 0f, (_e671 - 1f));
param_24 = _e673;
let _e674 = slid_f((&param_24));
let _e675 = own6_;
let _e676 = max(_e675, 0f);
let _e678 = gNR;
let _e680 = (((_e673 + 0.5f) / _e678) * 3.1415927f);
let _e681 = sin(_e680);
let _e683 = gNE;
let _e687 = max(3f, floor(((_e683 * _e681) + 0.5f)));
let _e689 = Q[2u];
let _e691 = Q[0u];
let _e693 = gOff;
param_25 = _e673;
param_26 = min(floor((fract((((atan2(_e689, _e691) + _e693) + _e674) * 0.15915494f)) * _e687)), (_e687 - 1f));
param_27 = _e687;
param_28 = _e674;
param_29 = _e681;
param_30 = cos(_e680);
let _e702 = lampAt_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
d_4 = _e702;
let _e704 = d_4.c;
let _e705 = (_e704 - _e660);
let _e706 = dot(_e705, _e705);
let _e709 = gR;
let _e710 = (abs(dot(_e705, _e660)) / _e709);
let _e714 = sqrt(max((_e706 - (_e710 * _e710)), 0f));
let _e715 = own6_;
let _e720 = d_4.r;
let _e721 = gLong;
let _e728 = d_4.r;
let _e731 = d_4.r;
let _e738 = d_4.hue;
let _e740 = d_4.loud;
let _e742 = d_4.r;
let _e744 = d_4.r;
param_31 = (_e714 * 1.8f);
let _e754 = bump_f((&param_31));
let _e756 = (1f - _e653);
let _e758 = own5_;
let _e764 = ((_e651 * (1f - (((0.5f * (1f - max(_e715, 0f))) * exp((-1.2f * max((_e710 - (_e720 * _e721)), 0f)))) * smoothstep(((_e728 * 1.9f) + 0.1f), (_e731 * 0.5f), _e714)))) + ((((((((((_e738 * _e740) * _e742) * _e744) * 2f) * _e710) / vec3(((_e706 * sqrt(_e706)) + 0.02f))) * _e754) * _e756) * (1f - max(_e758, 0f))) * (1f - _e676)));
let _e765 = (_e676 > 0f);
phi_2555_ = _e765;
if _e765 {
let _e766 = own5_;
phi_2555_ = ((_e653 + max(_e766, 0f)) < 1f);
}
let _e771 = phi_2555_;
phi_5429_ = _e764;
if _e771 {
phi_5431_ = _e764;
phi_5427_ = 0i;
loop {
let _e773 = phi_5431_;
let _e775 = phi_5427_;
local_30 = _e773;
if (_e775 < 4i) {
let _e777 = gNR;
let _e781 = (_e775 / 2i);
let _e784 = gNR;
let _e786 = clamp((floor(((_e667 * _e777) - 0.5f)) + f32(_e781)), 0f, (_e784 - 1f));
let _e788 = gNR;
let _e790 = (((_e786 + 0.5f) / _e788) * 3.1415927f);
let _e791 = sin(_e790);
let _e792 = gNE;
let _e796 = max(3f, floor(((_e792 * _e791) + 0.5f)));
let _e797 = Q[2u];
let _e798 = Q[0u];
let _e800 = gOff;
let _e804 = (fract(((atan2(_e797, _e798) + _e800) * 0.15915494f)) * _e796);
let _e810 = (floor((_e804 - 0.5f)) + f32((_e775 - (_e781 * 2i))));
param_32 = _e786;
param_33 = (_e810 - (floor((_e810 / _e796)) * _e796));
param_34 = _e796;
param_35 = 0f;
param_36 = _e791;
param_37 = cos(_e790);
let _e816 = lampAt_f((&param_32), (&param_33), (&param_34), (&param_35), (&param_36), (&param_37));
e = _e816;
let _e818 = e.c;
let _e819 = (_e818 - _e660);
let _e820 = dot(_e819, _e819);
let _e823 = gR;
let _e824 = (abs(dot(_e819, _e660)) / _e823);
let _e826 = e.hue;
let _e829 = e.loud;
let _e832 = e.r;
let _e834 = e.r;
param_38 = (sqrt(max((_e820 - (_e824 * _e824)), 0f)) * 1.8f);
let _e848 = bump_f((&param_38));
let _e855 = gNR;
let _e863 = own5_;
local_29 = (_e773 + ((((((((((((_e826 * _e676) * _e829) * _e832) * _e834) * 2f) * _e824) / vec3(((_e820 * sqrt(_e820)) + 0.02f))) * _e848) * smoothstep(1f, 0.7f, abs(((_e804 - _e810) - 0.5f)))) * smoothstep(1f, 0.7f, abs((((_e667 * _e855) - _e786) - 0.5f)))) * _e756) * (1f - max(_e863, 0f))));
continue;
} else {
break;
}
continuing {
let _e1052 = local_29;
phi_5431_ = _e1052;
phi_5427_ = (_e775 + 1i);
}
}
let _e1056 = local_30;
phi_5429_ = _e1056;
}
let _e870 = phi_5429_;
phi_5428_ = _e870;
}
let _e872 = phi_5428_;
let _e873 = own5_;
let _e879 = local_1;
let _e882 = own2_;
let _e885 = local_2;
let _e889 = local_3;
let _e890 = mix((_e872 + (_e879 * (1f - max(_e653, (0.8f * max(_e873, 0f)))))), _e889, vec3((_e885 * max(_e882, 0f))));
let _e891 = (*ro_1);
let _e892 = (*rd_1);
let _e894 = local_4;
let _e897 = bd.c;
let _e898 = ((_e891 + (_e892 * _e894)) - _e897);
let _e899 = bd.dir;
let _e900 = bd.dir;
let _e904 = (_e898 + ((_e899 * dot(_e898, _e900)) * _e374));
let _e905 = (*rd_1);
let _e906 = bd.dir;
let _e907 = (*rd_1);
let _e908 = bd.dir;
let _e912 = (_e905 + ((_e906 * dot(_e907, _e908)) * _e374));
let _e917 = bd.r;
let _e918 = bd.r;
let _e925 = (_e904 - ((_e912 / vec3(max(length(_e912), 0.001f))) * sqrt(max(((_e917 * _e918) - dot(_e904, _e904)), 0f))));
let _e926 = bd.dir;
let _e927 = bd.dir;
let _e931 = (_e925 + ((_e926 * dot(_e925, _e927)) * _e374));
let _e935 = (_e931 / vec3(max(length(_e931), 0.0001f)));
let _e936 = bd.hue;
was_1.hue = _e936;
let _e938 = bd.loud;
was_1.loud = _e938;
let _e940 = bd.ring;
was_1.ring = _e940;
let _e942 = bd.c;
was_1.c = _e942;
let _e944 = bd.r;
was_1.r = _e944;
let _e946 = (*rd_1);
let _e950 = was_1;
param_39 = _e950;
param_40 = clamp(-(dot(_e935, _e946)), 0f, 1f);
let _e951 = shadeDot_f((&param_39), (&param_40));
param_41 = _e951;
param_42 = _e890;
let _e952 = bd;
param_43 = _e952;
param_44 = _e935;
let _e953 = (*rd_1);
param_45 = _e953;
let _e954 = stuff_f((&param_41), (&param_42), (&param_43), (&param_44), (&param_45));
let _e956 = local_5;
if (_e956 > 0f) {
let _e959 = local_6;
let _e961 = local_7;
let _e963 = local_8;
phi_5468_ = mix(_e890, _e954, vec3<f32>(_e959, _e961, _e963));
} else {
phi_5468_ = _e890;
}
let _e967 = phi_5468_;
let _e968 = own2_;
let _e971 = local_9;
let _e974 = local_10;
return vec4<f32>(_e967.x, _e967.y, _e967.z, max(_e974, (_e971 * max(_e968, 0f))));
}
fn dotAt_f(row_2: ptr<function, f32>, k_1: ptr<function, f32>, n_2: ptr<function, f32>, st_1: ptr<function, f32>, ct_1: ptr<function, f32>) -> Dot {
var uv_2: vec2<f32>;
var m_1: vec4<f32>;
var param_46: vec2<f32>;
var d_5: Dot;
var param_47: f32;
var param_48: f32;
var param_49: f32;
let _e312 = (*k_1);
let _e314 = (*n_2);
let _e316 = (*row_2);
uv_2 = vec2<f32>(((_e312 + 0.5f) / _e314), ((_e316 + 0.5f) * 0.03125f));
let _e321 = uv_2[0u];
let _e323 = gOff;
let _e324 = ((_e321 * 6.2831855f) - _e323);
let _e325 = gSgn;
if (_e325 < 0f) {
let _e328 = uv_2[1u];
uv_2[1u] = (_e328 * 1.62f);
}
let _e330 = uv_2;
param_46 = _e330;
let _e331 = piece_f((&param_46));
m_1 = _e331;
let _e332 = (*st_1);
let _e335 = (*ct_1);
let _e336 = (*st_1);
let _e339 = vec3<f32>((_e332 * cos(_e324)), _e335, (_e336 * sin(_e324)));
let _e341 = m_1[3u];
let _e343 = given.uEnergy;
d_5.loud = clamp((_e341 * (0.6f + (0.6f * _e343))), 0f, 1f);
let _e350 = m_1[3u];
d_5.hue = (_e331.xyz / vec3(max(_e350, 0.001f)));
let _e355 = d_5.hue;
let _e358 = d_5.hue;
d_5.hue = max(mix(vec3(dot(_e355, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e358, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e361 = uv_2[0u];
let _e363 = given.uLoop;
let _e369 = (*st_1);
param_47 = ((((fract(((_e361 - _e363) + 0.5f)) - 0.5f) * 64f) * _e369) * 0.1f);
let _e372 = bump_f((&param_47));
let _e373 = gNow;
let _e376 = (10.186f * length((_e339 - _e373)));
d_5.ring = 0f;
let _e379 = given.uHits;
if (_e379 > 0.01f) {
param_48 = ((_e376 - ((1f - _e379) * 15f)) * 0.45f);
let _e385 = bump_f((&param_48));
let _e388 = given.uCue;
param_49 = ((_e376 - ((1f - _e388) * 21f)) * 0.3f);
let _e394 = bump_f((&param_49));
d_5.ring = ((_e379 * _e385) + ((0.7f * _e388) * _e394));
}
let _e397 = d_5.loud;
let _e401 = d_5.ring;
d_5.r = min(0.37f, ((0.08f + (0.28f * sqrt(_e397))) + (0.14f * _e401)));
let _e406 = d_5.loud;
let _e408 = d_5.loud;
let _e414 = d_5.ring;
let _e417 = gSgn;
let _e418 = d_5.r;
d_5.c = (_e339 * (10.186f + (_e417 * ((0.03f + _e418) + ((((1.3f * _e406) * sqrt(_e408)) * (0.25f + (0.75f * _e372))) + (0.8f * _e414))))));
let _e425 = d_5;
return _e425;
}
fn shell_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, tA_1: ptr<function, f32>, tB_1: ptr<function, f32>, wall_1: ptr<function, f32>, blur_1: ptr<function, f32>) -> vec4<f32> {
var bd_1: Dot;
var P_1: vec3<f32>;
var d_6: Dot;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var Q_1: vec3<f32>;
var d_7: Dot;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: Dot;
var param_62: f32;
var phi_5323_: f32;
var phi_5322_: i32;
var phi_5345_: f32;
var phi_5338_: f32;
var phi_5333_: vec3<f32>;
var phi_5324_: i32;
var phi_5346_: f32;
var phi_5339_: f32;
var phi_5332_: vec3<f32>;
var phi_5329_: f32;
var phi_5331_: vec3<f32>;
var phi_5328_: f32;
var phi_5326_: i32;
var phi_5347_: f32;
var phi_5340_: f32;
var phi_5352_: f32;
var phi_5348_: f32;
var phi_5341_: f32;
var local_31: vec3<f32>;
var phi_5342_: vec3<f32>;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: vec3<f32>;
var local_41: f32;
var local_42: f32;
var local_43: vec3<f32>;
var local_44: f32;
var local_45: vec3<f32>;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: vec3<f32>;
let _e324 = (*tB_1);
let _e325 = (*tA_1);
let _e326 = (_e324 - _e325);
let _e330 = i32(min(ceil((_e326 * 1.4705882f)), 20f));
bd_1.r = 1f;
bd_1.loud = 0f;
bd_1.ring = 0f;
bd_1.hue = vec3<f32>(0f, 0f, 0f);
bd_1.c = vec3<f32>(0f, 0f, 0f);
phi_5323_ = 1000000000f;
phi_5322_ = 0i;
phi_5345_ = 0f;
phi_5338_ = 0f;
phi_5333_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e339 = phi_5323_;
let _e341 = phi_5322_;
let _e343 = phi_5345_;
let _e345 = phi_5338_;
let _e347 = phi_5333_;
local_31 = _e347;
local_49 = _e347;
local_32 = _e345;
local_33 = _e343;
local_34 = _e343;
local_35 = _e343;
local_36 = _e343;
if (_e341 < 20i) {
if (_e341 >= _e330) {
break;
}
let _e350 = (*tA_1);
let _e354 = (_e350 + ((f32(_e341) + 0.5f) * (_e326 / f32(_e330))));
if (_e354 > (_e339 + 0.6f)) {
break;
}
let _e357 = (*ro_2);
let _e358 = (*rd_2);
let _e360 = (_e357 + (_e358 * _e354));
P_1 = _e360;
let _e362 = P_1[1u];
let _e366 = acos(clamp((_e362 / length(_e360)), -1f, 1f));
let _e368 = P_1[2u];
let _e370 = P_1[0u];
let _e372 = gOff;
phi_5324_ = 0i;
phi_5346_ = _e343;
phi_5339_ = _e345;
phi_5332_ = _e347;
phi_5329_ = _e339;
loop {
let _e381 = phi_5324_;
let _e383 = phi_5346_;
let _e385 = phi_5339_;
let _e387 = phi_5332_;
let _e389 = phi_5329_;
local_37 = _e389;
local_38 = _e383;
local_39 = _e385;
local_40 = _e387;
if (_e381 < 2i) {
let _e393 = clamp((floor(((_e366 * 10.185916f) - 0.5f)) + f32(_e381)), 0f, 31f);
let _e394 = (_e393 + 0.5f);
let _e396 = (_e394 * 0.09817477f);
let _e397 = sin(_e396);
let _e402 = max(3f, floor(((64f * _e397) + 0.5f)));
phi_5331_ = _e387;
phi_5328_ = _e389;
phi_5326_ = 0i;
phi_5347_ = _e383;
phi_5340_ = _e385;
loop {
let _e407 = phi_5331_;
let _e409 = phi_5328_;
let _e411 = phi_5326_;
let _e413 = phi_5347_;
let _e415 = phi_5340_;
local_41 = _e413;
local_42 = _e415;
local_43 = _e407;
local_44 = _e409;
if (_e411 < 2i) {
let _e418 = (floor(((fract(((atan2(_e368, _e370) + _e372) * 0.15915494f)) * _e402) - 0.5f)) + f32(_e411));
param_50 = _e393;
param_51 = (_e418 - (floor((_e418 / _e402)) * _e402));
param_52 = _e402;
param_53 = _e397;
param_54 = cos(_e396);
let _e423 = dotAt_f((&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
d_6 = _e423;
let _e425 = d_6.c;
let _e426 = (*ro_2);
let _e427 = (_e425 - _e426);
let _e428 = (*rd_2);
let _e429 = dot(_e427, _e428);
let _e432 = (dot(_e427, _e427) - (_e429 * _e429));
let _e434 = sqrt(max(_e432, 0f));
let _e438 = given.uRes[1u];
let _e441 = (*blur_1);
let _e444 = d_6.r;
let _e446 = clamp(((0.012f + ((_e429 * 1.2f) / _e438)) + _e441), 0.004f, (0.49f - _e444));
let _e447 = d_6.r;
let _e449 = d_6.r;
let _e451 = smoothstep((_e447 + _e446), (_e449 - _e446), _e434);
phi_5352_ = _e409;
phi_5348_ = _e413;
phi_5341_ = _e415;
if ((_e451 > 0f) && (_e429 < _e409)) {
bd_1 = _e423;
phi_5352_ = _e429;
phi_5348_ = _e451;
phi_5341_ = _e432;
}
let _e456 = phi_5352_;
let _e458 = phi_5348_;
let _e460 = phi_5341_;
let _e462 = d_6.r;
let _e465 = clamp(((0.5f - _e434) / (0.5f - _e462)), 0f, 1f);
let _e467 = d_6.hue;
let _e469 = d_6.loud;
let _e470 = d_6.loud;
let _e471 = (_e469 * _e470);
let _e474 = d_6.ring;
local_45 = max(_e407, (((_e467 * (0.4f * (_e471 + _e474))) * _e465) * _e465));
local_46 = _e456;
local_47 = _e458;
local_48 = _e460;
continue;
} else {
break;
}
continuing {
let _e613 = local_45;
phi_5331_ = _e613;
let _e616 = local_46;
phi_5328_ = _e616;
phi_5326_ = (_e411 + 1i);
let _e620 = local_47;
phi_5347_ = _e620;
let _e623 = local_48;
phi_5340_ = _e623;
}
}
continue;
} else {
break;
}
continuing {
phi_5324_ = (_e381 + 1i);
let _e601 = local_41;
phi_5346_ = _e601;
let _e604 = local_42;
phi_5339_ = _e604;
let _e607 = local_43;
phi_5332_ = _e607;
let _e610 = local_44;
phi_5329_ = _e610;
}
}
continue;
} else {
break;
}
continuing {
let _e587 = local_37;
phi_5323_ = _e587;
phi_5322_ = (_e341 + 1i);
let _e591 = local_38;
phi_5345_ = _e591;
let _e594 = local_39;
phi_5338_ = _e594;
let _e597 = local_40;
phi_5333_ = _e597;
}
}
let _e485 = (*wall_1);
let _e630 = local_49;
phi_5342_ = _e630;
if (_e485 > 0.5f) {
let _e487 = (*ro_2);
let _e488 = (*rd_2);
let _e489 = (*tB_1);
let _e491 = (_e487 + (_e488 * _e489));
Q_1 = _e491;
let _e493 = Q_1[1u];
let _e497 = acos(clamp((_e493 / length(_e491)), -1f, 1f));
let _e499 = Q_1[2u];
let _e501 = Q_1[0u];
let _e503 = gOff;
let _e510 = clamp(floor((_e497 * 10.185916f)), 0f, 31f);
let _e511 = (_e510 + 0.5f);
let _e513 = (_e511 * 0.09817477f);
let _e514 = sin(_e513);
let _e519 = max(3f, floor(((64f * _e514) + 0.5f)));
param_55 = _e510;
param_56 = min(floor((fract(((atan2(_e499, _e501) + _e503) * 0.15915494f)) * _e519)), (_e519 - 1f));
param_57 = _e519;
param_58 = _e514;
param_59 = cos(_e513);
let _e524 = dotAt_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59));
d_7 = _e524;
let _e526 = d_7.c;
let _e527 = (_e526 - _e491);
let _e528 = dot(_e527, _e527);
let _e530 = d_7.loud;
let _e532 = d_7.r;
let _e534 = d_7.r;
let _e537 = dot(_e527, _e491);
param_60 = (sqrt((_e528 - pow((_e537 * 0.09817397f), 2f))) * 1.8f);
let _e550 = bump_f((&param_60));
let _e553 = d_7.hue;
let _e556 = local_31;
phi_5342_ = (_e556 + (_e553 * (((((((_e530 * _e532) * _e534) * 2f) * abs(_e537)) * 0.09817397f) / ((_e528 * sqrt(_e528)) + 0.02f)) * _e550)));
}
let _e559 = phi_5342_;
let _e560 = bd_1.r;
let _e561 = bd_1.r;
let _e564 = local_32;
let _e569 = bd_1;
param_61 = _e569;
param_62 = sqrt(clamp((1f - (_e564 / (_e560 * _e561))), 0f, 1f));
let _e570 = shadeDot_f((&param_61), (&param_62));
let _e572 = local_33;
let _e574 = local_34;
let _e576 = local_35;
let _e578 = mix(_e559, _e570, vec3<f32>(_e572, _e574, _e576));
let _e583 = local_36;
return vec4<f32>(_e578.x, _e578.y, _e578.z, _e583);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
let _e306 = (*p_2);
let _e307 = floor(_e306);
let _e308 = (*p_2);
let _e309 = fract(_e308);
f = ((_e309 * _e309) * (vec2<f32>(3f, 3f) - (_e309 * 2f)));
param_63 = _e307;
let _e314 = hash21_f((&param_63));
param_64 = (_e307 + vec2<f32>(1f, 0f));
let _e316 = hash21_f((&param_64));
let _e318 = f[0u];
param_65 = (_e307 + vec2<f32>(0f, 1f));
let _e321 = hash21_f((&param_65));
param_66 = (_e307 + vec2<f32>(1f, 1f));
let _e323 = hash21_f((&param_66));
let _e324 = f[0u];
let _e327 = f[1u];
return mix(mix(_e314, _e316, _e318), mix(_e321, _e323, _e324), _e327);
}
fn ringAt_f(ro_3: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, t_1: ptr<function, f32>) -> vec4<f32> {
var q_1: vec3<f32>;
var param_67: vec2<f32>;
var m_2: vec4<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var phi_5505_: f32;
var phi_5507_: vec3<f32>;
(*t_1) = 1000000000f;
let _e309 = (*rd_3)[1u];
if (abs(_e309) < 0.001f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e313 = (*ro_3)[1u];
let _e315 = (*rd_3)[1u];
(*t_1) = (-(_e313) / _e315);
let _e317 = (*t_1);
if (_e317 < 0f) {
(*t_1) = 1000000000f;
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e319 = (*ro_3);
let _e320 = (*rd_3);
let _e321 = (*t_1);
let _e323 = (_e319 + (_e320 * _e321));
q_1 = _e323;
let _e324 = gMany;
let _e326 = gMany;
let _e329 = ((0.62f * _e324) / (0.4f + (0.6f * _e326)));
let _e332 = gR;
let _e334 = gR;
let _e336 = (((length(_e323.xz) / _e332) * _e334) / _e329);
let _e337 = floor(_e336);
let _e340 = gR;
let _e341 = (((_e337 + 0.5f) * _e329) / _e340);
if ((_e341 < 1.34f) || (_e341 > 1.98f)) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e345 = gOff;
let _e350 = gR;
let _e354 = floor((((_e341 * _e350) * 6.2831855f) / _e329));
let _e356 = q_1[2u];
let _e358 = q_1[0u];
let _e363 = (fract(((atan2(_e356, _e358) + (_e345 + (0.35f * sin((_e337 * 0.37f))))) * 0.15915494f)) * _e354);
let _e364 = floor(_e363);
param_67 = vec2<f32>(_e364, (_e337 + 91f));
let _e367 = hash21_f((&param_67));
param_68 = vec2<f32>(((_e364 + 0.5f) / _e354), clamp(((_e341 - 1.34f) * 1.5625f), 0f, 1f));
let _e374 = piece_f((&param_68));
m_2 = _e374;
let _e376 = m_2[3u];
let _e378 = given.uEnergy;
let _e382 = clamp((_e376 * (0.6f + (0.6f * _e378))), 0f, 1f);
param_69 = vec2<f32>((_e341 * 34f), 3f);
let _e392 = noise_f((&param_69));
let _e393 = (0.4f * _e392);
let _e394 = (0.6f + _e393);
let _e405 = (((((0.13f + ((0.2f * _e367) * _e394)) + (0.16f * sqrt(_e382))) * (smoothstep(0.02f, 0.05f, abs((_e341 - 1.72f))) * smoothstep(0f, 0.012f, abs((_e341 - 1.5f))))) * smoothstep(1.34f, 1.38f, _e341)) * smoothstep(1.98f, 1.93f, _e341));
let _e411 = (*t_1);
let _e415 = given.uRes[1u];
let _e417 = (((_e411 * 1.2f) / _e415) / _e329);
let _e419 = clamp((_e417 * 0.7f), 0.03f, 0.3f);
let _e420 = (*rd_3)[1u];
let _e434 = m_2[3u];
let _e437 = (_e374.xyz / vec3(max(_e434, 0.001f)));
let _e444 = given.uKind[2i];
let _e447 = given.uKind[3i];
let _e456 = m_2[3u];
let _e460 = mix(mix(_e444, _e447, vec3(clamp(((0.5f + (0.9f * (_e393 + -0.14999998f))) + (0.3f * _e367)), 0f, 1f))), max(mix(vec3(dot(_e437, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e437, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f)), vec3((smoothstep(0f, 0.25f, _e456) * 0.8f)));
let _e468 = given.uHits;
let _e474 = sun_f();
let _e475 = dot(_e323, _e474);
let _e476 = sun_f();
if (_e475 < 0f) {
let _e481 = gR;
let _e483 = gR;
phi_5505_ = smoothstep((_e481 * 0.93f), (_e483 * 1.07f), length((_e323 - (_e476 * _e475))));
} else {
phi_5505_ = 1f;
}
let _e487 = phi_5505_;
let _e490 = own5_;
let _e492 = own4_;
let _e499 = ((_e460 * ((((0.22f + (0.16f * _e367)) + (0.75f * _e382)) + (0.2f * _e394)) + ((1.2f * _e468) * step(0.75f, _e367)))) * mix(1f, (0.12f + (0.88f * _e487)), ((max(max(_e490, 0f), (max(_e492, 0f) * 0.6f)) * 0.95f) + 0.05f)));
let _e500 = own4_;
phi_5507_ = _e499;
if (_e500 > 0f) {
let _e508 = own4_;
phi_5507_ = mix(_e499, ((_e460 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e460 * 0.65f))) * (0.5f + (0.5f * _e487))), vec3(_e508));
}
let _e512 = phi_5507_;
let _e513 = own7_;
return vec4<f32>(_e512.x, _e512.y, _e512.z, (mix(smoothstep((_e405 + _e419), (_e405 - _e419), length(vec2<f32>((fract(_e363) - 0.5f), (fract(_e336) - 0.5f)))), clamp(((3.3f * _e405) * _e405), 0f, 1f), smoothstep(0.5f, 1.1f, (_e417 / max(abs(_e420), 0.06f)))) * _e513));
}
fn sky_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var phi_5508_: vec3<f32>;
var phi_5509_: vec3<f32>;
let _e303 = own4_;
let _e304 = max(_e303, 0f);
let _e305 = own4_;
let _e307 = max(-(_e305), 0f);
phi_5508_ = vec3<f32>(0f, 0f, 0f);
if (_e307 > 0f) {
let _e310 = (*p_3)[1u];
let _e312 = clamp((0.5f + _e310), 0f, 1f);
let _e318 = given.uKind[1i];
let _e322 = given.uKind[0i];
let _e325 = given.uKind[3i];
let _e326 = mix(_e322, _e325, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e334 = (*p_3);
let _e336 = (*p_3);
let _e338 = dot((_e334 - vec2<f32>(0.05f, -0.12f)), (_e336 - vec2<f32>(0.05f, -0.12f)));
let _e344 = given.uLevel;
let _e350 = (*p_3);
let _e353 = given.uTime;
param_70 = ((_e350 * vec2<f32>(3f, 14f)) + vec2<f32>((_e353 * 0.012f), 4f));
let _e357 = noise_f((&param_70));
phi_5508_ = (((mix(((_e318 * _e318) * 0.3f), ((_e326 * _e326) * 0.9f), vec3(exp((_e312 * -2.6f)))) + ((((_e325 * _e325) * 0.4f) * exp((_e338 * -4f))) * (0.5f + (0.5f * _e344)))) * _e307) * (0.92f + (0.12f * _e357)));
}
let _e362 = phi_5508_;
phi_5509_ = _e362;
if (_e304 > 0f) {
let _e364 = (*p_3);
let _e366 = (*p_3);
let _e373 = given.uKind[3i];
let _e379 = (*p_3);
param_71 = (_e379 * 260f);
let _e381 = noise_f((&param_71));
phi_5509_ = (_e362 + (((mix(vec3<f32>(0.86f, 0.82f, 0.76f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e373 * 0.65f)), vec3<f32>(0.22f, 0.22f, 0.22f)) * _e304) * (0.9f - (0.32f * dot((_e364 - vec2<f32>(-0.25f, 0.2f)), (_e366 - vec2<f32>(-0.25f, 0.2f)))))) * (0.97f + (0.05f * _e381))));
}
let _e387 = phi_5509_;
return _e387;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e301 = (*a_1);
let _e302 = cos(_e301);
let _e303 = (*a_1);
let _e304 = sin(_e303);
return mat2x2<f32>(vec2<f32>(_e302, -(_e304)), vec2<f32>(_e304, _e302));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var Q_2: vec3<f32>;
var ring: vec4<f32>;
var s: vec4<f32>;
var ro_4: vec3<f32>;
var rd_4: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var N: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec3<f32>;
var phi_5510_: f32;
var phi_5518_: f32;
var phi_5530_: vec3<f32>;
var phi_5837_: f32;
var phi_5701_: vec3<f32>;
var phi_5700_: vec3<f32>;
var phi_5660_: f32;
var phi_5649_: f32;
var phi_5630_: f32;
var phi_5600_: f32;
var phi_5694_: vec3<f32>;
var phi_5654_: f32;
var phi_5643_: f32;
var phi_5624_: f32;
var phi_5613_: f32;
var phi_5594_: f32;
var phi_5574_: f32;
var phi_5511_: f32;
var phi_5513_: f32;
var phi_5770_: vec3<f32>;
var phi_5746_: f32;
var phi_5688_: f32;
var phi_5765_: vec3<f32>;
var phi_5741_: f32;
var phi_5683_: f32;
var phi_5524_: f32;
var phi_5900_: f32;
var phi_5871_: f32;
var phi_5834_: f32;
var phi_5777_: f32;
var phi_5754_: vec3<f32>;
var phi_5730_: f32;
var phi_5713_: vec3<f32>;
var phi_5693_: vec3<f32>;
var phi_5672_: f32;
var phi_5653_: f32;
var phi_5642_: f32;
var phi_5623_: f32;
var phi_5612_: f32;
var phi_5593_: f32;
var phi_5573_: f32;
var phi_5559_: f32;
var phi_5546_: f32;
var phi_5591_: i32;
var phi_5807_: f32;
var phi_5806_: f32;
var phi_5811_: f32;
var phi_5805_: f32;
var phi_5828_: vec3<f32>;
var phi_5822_: f32;
var phi_5823_: f32;
var phi_5824_: f32;
var phi_5866_: f32;
var phi_5867_: f32;
var phi_5920_: vec3<f32>;
var phi_5918_: f32;
var phi_5922_: vec3<f32>;
var phi_5921_: vec3<f32>;
let _e341 = given.uOwn[0i];
own0_ = _e341;
let _e344 = given.uOwn[1i];
own1_ = _e344;
let _e347 = given.uOwn[2i];
own2_ = _e347;
let _e350 = given.uOwn[3i];
own3_ = _e350;
let _e353 = given.uOwn[4i];
own4_ = _e353;
let _e356 = given.uOwn[5i];
own5_ = _e356;
let _e359 = given.uOwn[6i];
own6_ = _e359;
let _e362 = given.uOwn[7i];
own7_ = _e362;
let _e365 = given.uKind[0i];
let _e367 = given.uDrone;
let _e371 = given.uKind[1i];
let _e373 = given.uPad;
let _e378 = given.uKind[2i];
let _e380 = given.uTexture;
let _e385 = given.uKind[3i];
let _e387 = given.uPhrase;
let _e392 = given.uKind[4i];
let _e394 = given.uHits;
let _e403 = ((((((_e365 * _e367) + (_e371 * _e373)) + (_e378 * _e380)) + (_e385 * _e387)) + (_e392 * _e394)) / vec3((((((0.4f + _e367) + _e373) + _e380) + _e387) + _e394)));
let _e407 = max(mix(vec3(dot(_e403, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e403, vec3<f32>(1.7f, 1.7f, 1.7f)), vec3<f32>(0f, 0f, 0f));
let _e409 = given.uTime;
let _e412 = (0.22f * sin((_e409 * 0.11f)));
let _e413 = own0_;
let _e414 = own0_;
gNR = floor(((32f * exp2((_e413 * select(1.55f, 0.9f, (_e414 > 0f))))) + 0.5f));
let _e422 = gNR;
gNE = (2f * _e422);
let _e424 = gNR;
gMany = (_e424 * 0.03125f);
let _e426 = gMany;
gR = (10.186f * _e426);
let _e428 = own1_;
let _e429 = own1_;
gLong = exp2((_e428 * select(2.1f, 3.1f, (_e429 > 0f))));
let _e434 = own0_;
let _e436 = own1_;
let _e439 = own2_;
let _e442 = own3_;
let _e445 = own4_;
let _e448 = own5_;
let _e451 = own6_;
let _e454 = own7_;
gRest = clamp((((((((abs(_e434) + abs(_e436)) + abs(_e439)) + abs(_e442)) + abs(_e445)) + abs(_e448)) + abs(_e451)) + abs(_e454)), 0f, 1f);
gBack = vec3<f32>(0f, 0f, 0f);
gAt = 1000000000f;
gPx = vec3<f32>(1f, 0f, 0f);
gPy = vec3<f32>(0f, 1f, 0f);
let _e458 = own6_;
let _e460 = own1_;
gTwo = select(1f, 2f, ((_e458 > 0f) || (_e460 < 0f)));
let _e464 = gTwo;
if (_e464 > 1f) {
phi_5510_ = 1.25f;
} else {
let _e466 = own2_;
phi_5510_ = (0.6f + (0.4f * max(_e466, 0f)));
}
let _e471 = phi_5510_;
gStep = _e471;
let _e472 = own3_;
let _e473 = own3_;
let _e477 = exp2((_e472 * select(0.75f, 1f, (_e473 > 0f))));
let _e478 = own4_;
let _e479 = max(_e478, 0f);
let _e481 = given.uCue;
let _e484 = (0.8f * max(_e394, (0.7f * _e481)));
let _e487 = (_e484 + 2.09f);
let _e488 = gRest;
phi_5518_ = _e487;
if (_e488 > 0f) {
let _e490 = gLong;
let _e491 = own1_;
let _e497 = own2_;
let _e500 = gMany;
let _e505 = gMany;
let _e507 = own2_;
let _e512 = own6_;
phi_5518_ = max((_e487 + ((((0.74f * ((_e490 * mix(1f, 0.36f, max(_e491, 0f))) - 1f)) + ((3.3f * max(_e497, 0f)) * (0.6f + (0.4f * _e500)))) + ((2.1f * _e505) * max(-(_e507), 0f))) + (0.35f * max(_e512, 0f)))), 0.6f);
}
let _e519 = phi_5518_;
Q_2 = vec3<f32>(0f, 0f, 0f);
ring = vec4<f32>(0f, 0f, 0f, 0f);
s = vec4<f32>(0f, 0f, 0f, 0f);
let _e521 = given.uVar;
let _e522 = (_e521 < 0.5f);
if _e522 {
gSgn = 1f;
let _e523 = own7_;
let _e525 = max(-(_e523), 0f);
let _e529 = (0.36f + (0.06f * sin((_e409 * 0.07f))));
let _e530 = own7_;
let _e534 = gMany;
ro_4 = vec3<f32>(0f, 0f, ((-26f * _e534) * (1f + (0.4f * max(_e530, 0f)))));
let _e538 = (*p_4);
let _e539 = (_e538 + vec2<f32>(0f, 0.015f));
rd_4 = normalize(vec3<f32>(_e539.x, _e539.y, 0.9f));
param_72 = _e529;
let _e544 = rot_f((&param_72));
let _e545 = ro_4;
let _e547 = (_e544 * _e545.yz);
ro_4[1u] = _e547.x;
ro_4[2u] = _e547.y;
param_73 = _e529;
let _e552 = rot_f((&param_73));
let _e553 = rd_4;
let _e555 = (_e552 * _e553.yz);
rd_4[1u] = _e555.x;
rd_4[2u] = _e555.y;
param_74 = _e529;
let _e560 = rot_f((&param_74));
let _e561 = gPx;
let _e563 = (_e560 * _e561.yz);
gPx[1u] = _e563.x;
gPx[2u] = _e563.y;
param_75 = _e529;
let _e568 = rot_f((&param_75));
let _e569 = gPy;
let _e571 = (_e568 * _e569.yz);
gPy[1u] = _e571.x;
gPy[2u] = _e571.y;
param_76 = 0.2f;
let _e576 = rot_f((&param_76));
let _e577 = ro_4;
let _e579 = (_e576 * _e577.xy);
ro_4[0u] = _e579.x;
ro_4[1u] = _e579.y;
param_77 = 0.2f;
let _e583 = rot_f((&param_77));
let _e584 = rd_4;
let _e586 = (_e583 * _e584.xy);
rd_4[0u] = _e586.x;
rd_4[1u] = _e586.y;
param_78 = 0.2f;
let _e590 = rot_f((&param_78));
let _e591 = gPx;
let _e593 = (_e590 * _e591.xy);
gPx[0u] = _e593.x;
gPx[1u] = _e593.y;
param_79 = 0.2f;
let _e597 = rot_f((&param_79));
let _e598 = gPy;
let _e600 = (_e597 * _e598.xy);
gPy[0u] = _e600.x;
gPy[1u] = _e600.y;
let _e604 = own7_;
if (_e604 > 0f) {
let _e606 = own7_;
param_80 = (0.18f * _e606);
let _e608 = rot_f((&param_80));
let _e609 = ro_4;
let _e611 = (_e608 * _e609.xy);
ro_4[0u] = _e611.x;
ro_4[1u] = _e611.y;
let _e614 = rd_4;
let _e616 = (_e608 * _e614.xy);
rd_4[0u] = _e616.x;
rd_4[1u] = _e616.y;
let _e619 = gPx;
let _e621 = (_e608 * _e619.xy);
gPx[0u] = _e621.x;
gPx[1u] = _e621.y;
let _e624 = gPy;
let _e626 = (_e608 * _e624.xy);
gPy[0u] = _e626.x;
gPy[1u] = _e626.y;
}
let _e629 = ro_4[2u];
let _e630 = ro_4[0u];
let _e631 = atan2(_e629, _e630);
let _e632 = own3_;
if (_e632 != 0f) {
let _e634 = ro_4[1u];
ro_4[1u] = (_e634 * _e477);
let _e636 = rd_4[1u];
rd_4[1u] = (_e636 * _e477);
let _e638 = rd_4;
rd_4 = normalize(_e638);
}
let _e641 = given.uLoop;
gOff = (((_e641 * 6.2831855f) - _e631) + _e412);
let _e645 = (_e631 - _e412);
gNow = vec3<f32>(cos(_e645), 0f, sin(_e645));
let _e649 = ro_4;
let _e650 = rd_4;
let _e651 = dot(_e649, _e650);
let _e652 = dot(_e649, _e649);
let _e653 = gR;
let _e654 = (_e653 + _e519);
let _e655 = (_e651 * _e651);
let _e656 = (_e655 - _e652);
let _e658 = (_e656 + (_e654 * _e654));
let _e662 = own4_;
phi_5530_ = vec3<f32>(0f, 0f, 0f);
if (_e662 != 0f) {
let _e664 = (*p_4);
let _e666 = ((_e664 - vec2<f32>(0.04f, -0.43f)) * vec2<f32>(2.173913f, 16.666668f));
let _e667 = (*p_4);
param_81 = _e667;
let _e668 = sky_f((&param_81));
phi_5530_ = (_e668 * (1f - (((0.42f * _e479) * exp(-(dot(_e666, _e666)))) * (1f - (0.5f * _e525)))));
}
let _e680 = phi_5530_;
let _e681 = own7_;
phi_5837_ = 1000000000f;
if (_e681 > 0f) {
let _e683 = ro_4;
param_82 = _e683;
let _e684 = rd_4;
param_83 = _e684;
let _e685 = ringAt_f((&param_82), (&param_83), (&param_84));
let _e686 = param_84;
ring = _e685;
phi_5837_ = _e686;
}
let _e688 = phi_5837_;
let _e689 = gRest;
if (_e689 > 0f) {
gBack = _e680;
s[0u] = _e680.x;
s[1u] = _e680.y;
s[2u] = _e680.z;
}
phi_5694_ = vec3<f32>(0f, 0f, 0f);
phi_5654_ = 1f;
phi_5643_ = 0f;
phi_5624_ = 0f;
phi_5613_ = 0f;
phi_5594_ = 0f;
phi_5574_ = 1f;
if (_e658 > 0f) {
let _e698 = -(_e651);
let _e699 = sqrt(_e658);
let _e701 = (_e698 + _e699);
let _e702 = gR;
let _e703 = gR;
let _e705 = (_e656 + (_e702 * _e703));
phi_5700_ = vec3<f32>(0f, 0f, 0f);
phi_5660_ = 0f;
phi_5649_ = _e701;
phi_5630_ = 0f;
phi_5600_ = 0f;
if (_e705 > 0f) {
let _e707 = sqrt(_e705);
let _e709 = (_e698 - _e707);
let _e710 = gRest;
phi_5701_ = vec3<f32>(0f, 0f, 0f);
if (_e710 > 0f) {
let _e712 = ro_4;
let _e713 = rd_4;
let _e716 = gR;
let _e718 = ((_e712 + (_e713 * _e709)) / vec3(_e716));
let _e719 = mix(_e371, _e365, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e720 = (_e719 * _e719);
let _e721 = sun_f();
param_85 = _e718;
let _e726 = dayAt_f((&param_85));
let _e727 = own5_;
let _e730 = (clamp(((dot(_e718, _e721) * 0.6f) + 0.4f), 0f, 1f) * mix(1f, _e726, max(_e727, 0f)));
let _e733 = own5_;
let _e746 = rd_4;
let _e755 = own4_;
let _e761 = ((((_e720 * (0.02f + (((0.28f * _e730) * _e730) * max(_e733, 0f)))) * (1f - _e479)) + (((mix(vec3<f32>(0.6f, 0.57f, 0.52f), _e720, vec3<f32>(0.75f, 0.75f, 0.75f)) * _e479) * (0.1f + ((0.95f * _e730) * _e730))) * (0.65f + (0.35f * clamp(-(dot(_e718, _e746)), 0f, 1f))))) + ((_e407 * 0.012f) + ((_e680 * max(-(_e755), 0f)) * 0.3f)));
gBack = select(_e761, _e680, vec3((_e525 > 0f)));
phi_5701_ = _e761;
}
let _e766 = phi_5701_;
phi_5700_ = _e766;
phi_5660_ = 1f;
phi_5649_ = _e709;
phi_5630_ = _e701;
phi_5600_ = (_e698 + _e707);
}
let _e768 = phi_5700_;
let _e770 = phi_5660_;
let _e772 = phi_5649_;
let _e774 = phi_5630_;
let _e776 = phi_5600_;
phi_5694_ = _e768;
phi_5654_ = _e770;
phi_5643_ = _e772;
phi_5624_ = _e774;
phi_5613_ = (_e698 - _e699);
phi_5594_ = _e776;
phi_5574_ = _e705;
}
let _e778 = phi_5694_;
let _e780 = phi_5654_;
let _e782 = phi_5643_;
let _e784 = phi_5624_;
let _e786 = phi_5613_;
let _e788 = phi_5594_;
let _e790 = phi_5574_;
phi_5900_ = _e651;
phi_5871_ = sqrt(max((_e652 - _e655), 0f));
phi_5834_ = _e688;
phi_5777_ = 0f;
phi_5754_ = vec3<f32>(0f, 0f, 0f);
phi_5730_ = 1f;
phi_5713_ = _e680;
phi_5693_ = _e778;
phi_5672_ = 0f;
phi_5653_ = _e780;
phi_5642_ = _e782;
phi_5623_ = _e784;
phi_5612_ = _e786;
phi_5593_ = _e788;
phi_5573_ = _e790;
phi_5559_ = _e525;
phi_5546_ = _e658;
} else {
gSgn = -1f;
ro_4 = (vec3<f32>(0f, -2f, 0f) + (vec3<f32>(sin((_e409 * 0.09f)), 0f, cos((_e409 * 0.07f))) * 0.8f));
let _e798 = (*p_4);
let _e799 = own7_;
rd_4 = normalize(vec3<f32>(_e798.x, _e798.y, (0.47f + (0.16f * abs(_e799)))));
param_86 = (0.05f * sin((_e409 * 0.083f)));
let _e810 = rot_f((&param_86));
let _e811 = rd_4;
let _e813 = (_e810 * _e811.xy);
rd_4[0u] = _e813.x;
rd_4[1u] = _e813.y;
param_87 = 0.46f;
let _e818 = rot_f((&param_87));
let _e819 = rd_4;
let _e821 = (_e818 * _e819.yz);
rd_4[1u] = _e821.x;
rd_4[2u] = _e821.y;
let _e825 = own7_;
if (_e825 != 0f) {
let _e827 = own7_;
if (_e827 > 0f) {
let _e829 = own7_;
phi_5511_ = (0.95f * _e829);
} else {
let _e831 = own7_;
phi_5511_ = (0.42f * _e831);
}
let _e834 = phi_5511_;
param_88 = _e834;
let _e835 = rot_f((&param_88));
let _e836 = rd_4;
let _e838 = (_e835 * _e836.yz);
rd_4[1u] = _e838.x;
rd_4[2u] = _e838.y;
}
let _e841 = gMany;
let _e842 = ro_4;
ro_4 = (_e842 * _e841);
let _e844 = own7_;
let _e848 = gMany;
let _e851 = ro_4[2u];
ro_4[2u] = (_e851 - ((max(-(_e844), 0f) * 5f) * _e848));
let _e853 = gMany;
let _e854 = (-3.4f * _e853);
let _e855 = own3_;
phi_5513_ = _e854;
if (_e855 != 0f) {
let _e857 = mix(_e477, 1f, 0.2f);
let _e859 = ro_4[1u];
ro_4[1u] = (_e859 * _e857);
let _e862 = rd_4[1u];
rd_4[1u] = (_e862 * _e857);
let _e864 = rd_4;
rd_4 = normalize(_e864);
phi_5513_ = (_e854 * _e857);
}
let _e867 = phi_5513_;
let _e869 = given.uLoop;
gOff = (((_e869 * 6.2831855f) - 1.5707964f) + _e412);
let _e873 = (1.5707964f - _e412);
gNow = vec3<f32>(cos(_e873), 0f, sin(_e873));
let _e877 = own7_;
if (_e877 > 0f) {
let _e879 = gNow;
let _e880 = own7_;
gNow = normalize(mix(_e879, vec3<f32>(0f, 1f, 0.1f), vec3((0.8f * _e880))));
}
let _e885 = rd_4[1u];
phi_5765_ = vec3<f32>(0f, 0f, 0f);
phi_5741_ = 1f;
phi_5683_ = 0f;
if (_e885 < 0f) {
let _e888 = ro_4[1u];
let _e890 = rd_4[1u];
let _e892 = ro_4;
let _e893 = rd_4;
let _e895 = (_e892 + (_e893 * ((_e867 - _e888) / _e890)));
let _e896 = _e895.xz;
let _e898 = gR;
let _e899 = gR;
phi_5770_ = vec3<f32>(0f, 0f, 0f);
phi_5746_ = 1f;
phi_5688_ = 0f;
if (dot(_e896, _e896) < ((_e898 * _e899) - (_e867 * _e867))) {
let _e904 = rd_4[1u];
let _e905 = (1f + _e904);
let _e906 = (_e905 * _e905);
let _e910 = own7_;
if (_e910 < 0f) {
let _e912 = own7_;
let _e914 = (_e896 * 2.2f);
let _e915 = gMany;
let _e919 = vec2((_e409 * 0.2f));
param_89 = ((_e914 / vec2(_e915)) + _e919);
let _e921 = noise_f((&param_89));
let _e923 = gMany;
param_90 = (((_e914 / vec2(_e923)) + vec2<f32>(31f, 31f)) - _e919);
let _e928 = noise_f((&param_90));
let _e932 = rd_4;
let _e934 = (_e932.xz - (vec2<f32>((_e921 - 0.5f), (_e928 - 0.5f)) * (_e912 * 0.02f)));
rd_4[0u] = _e934.x;
rd_4[2u] = _e934.y;
let _e937 = rd_4;
rd_4 = normalize(_e937);
}
ro_4 = _e895;
let _e943 = rd_4[1u];
rd_4[1u] = -(_e943);
phi_5770_ = ((vec3<f32>(0.52f, 0.5f, 0.46f) * _e479) * (0.6f + (0.4f * _e906)));
phi_5746_ = (0.2f + ((0.6f * _e906) * _e906));
phi_5688_ = 0.035f;
}
let _e946 = phi_5770_;
let _e948 = phi_5746_;
let _e950 = phi_5688_;
phi_5765_ = _e946;
phi_5741_ = _e948;
phi_5683_ = _e950;
}
let _e952 = phi_5765_;
let _e954 = phi_5741_;
let _e956 = phi_5683_;
let _e957 = ro_4;
let _e958 = rd_4;
let _e959 = dot(_e957, _e958);
let _e961 = gR;
let _e962 = (_e961 - _e519);
let _e963 = gRest;
phi_5524_ = _e962;
if (_e963 > 0f) {
let _e965 = gR;
phi_5524_ = max(_e962, (_e965 * 0.25f));
}
let _e969 = phi_5524_;
let _e970 = -(_e959);
let _e972 = ((_e959 * _e959) - dot(_e957, _e957));
let _e978 = gR;
let _e979 = gR;
let _e983 = (_e970 + sqrt((_e972 + (_e978 * _e979))));
let _e984 = ro_4;
let _e985 = rd_4;
Q_2 = (_e984 + (_e985 * _e983));
let _e988 = gRest;
if (_e988 > 0f) {
let _e990 = Q_2;
let _e991 = gR;
let _e993 = (_e990 / vec3(_e991));
N = _e993;
let _e995 = N[1u];
let _e999 = mix(_e371, _e365, vec3(clamp((0.6f - _e995), 0f, 1f)));
let _e1000 = (_e999 * _e999);
let _e1001 = sun_f();
let _e1007 = (0.35f + (0.65f * clamp((0.5f - (0.5f * dot(_e993, _e1001))), 0f, 1f)));
let _e1010 = own5_;
gBack = (((((_e1000 * 0.35f) * _e1007) * max(_e1010, 0f)) * (1f - _e479)) + ((mix(vec3<f32>(0.95f, 0.9f, 0.83f), _e1000, vec3<f32>(0.18f, 0.18f, 0.18f)) * _e479) * (0.3f + (0.55f * _e1007))));
let _e1021 = mix(_e365, _e385, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1022 = own4_;
let _e1029 = N[1u];
let _e1036 = (_e993.xy - vec2<f32>(0.1f, -0.05f));
let _e1037 = dot(_e1036, _e1036);
let _e1043 = N[2u];
let _e1048 = gBack;
gBack = (_e1048 + ((mix(((_e1021 * _e1021) * 0.75f), ((_e371 * _e371) * 0.16f), vec3(smoothstep(-0.3f, 0.7f, _e1029))) + ((((_e385 * 0.45f) * _e385) * exp((_e1037 * -7f))) * step(0f, _e1043))) * max(-(_e1022), 0f)));
}
phi_5900_ = _e959;
phi_5871_ = 0f;
phi_5834_ = 1000000000f;
phi_5777_ = _e867;
phi_5754_ = _e952;
phi_5730_ = _e954;
phi_5713_ = vec3<f32>(0f, 0f, 0f);
phi_5693_ = vec3<f32>(0f, 0f, 0f);
phi_5672_ = _e956;
phi_5653_ = 1f;
phi_5642_ = _e983;
phi_5623_ = 0f;
phi_5612_ = (_e970 + sqrt(max((_e972 + (_e969 * _e969)), 0f)));
phi_5593_ = 0f;
phi_5573_ = 1f;
phi_5559_ = 0f;
phi_5546_ = 1f;
}
let _e1051 = phi_5900_;
let _e1053 = phi_5871_;
let _e1055 = phi_5834_;
let _e1057 = phi_5777_;
let _e1059 = phi_5754_;
let _e1061 = phi_5730_;
let _e1063 = phi_5713_;
let _e1065 = phi_5693_;
let _e1067 = phi_5672_;
let _e1069 = phi_5653_;
let _e1071 = phi_5642_;
let _e1073 = phi_5623_;
let _e1075 = phi_5612_;
let _e1077 = phi_5593_;
let _e1079 = phi_5573_;
let _e1081 = phi_5559_;
let _e1083 = phi_5546_;
let _e1084 = (_e1083 > 0f);
phi_5811_ = 0f;
phi_5805_ = _e1069;
if _e1084 {
let _e1085 = gRest;
if (_e1085 <= 0f) {
let _e1087 = ro_4;
param_91 = _e1087;
let _e1088 = rd_4;
param_92 = _e1088;
param_93 = _e1075;
param_94 = _e1071;
param_95 = _e1069;
param_96 = _e1067;
let _e1089 = shell_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
s = _e1089;
phi_5806_ = _e1069;
} else {
let _e1092 = ((_e1081 > 0f) && (_e1079 > 0f));
phi_5591_ = select(1i, 0i, _e1092);
loop {
let _e1095 = phi_5591_;
if (_e1095 < 2i) {
let _e1097 = (_e1095 == 0i);
let _e1099 = gStep;
gStep = (_e1099 * select(1f, 1.5f, _e1097));
let _e1104 = ro_4;
param_97 = _e1104;
let _e1105 = rd_4;
param_98 = _e1105;
param_99 = select(_e1075, _e1077, _e1097);
param_100 = select(_e1071, _e1073, _e1097);
param_101 = select(_e1069, 0f, _e1092);
param_102 = _e1067;
let _e1106 = lamps_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
s = _e1106;
if _e1097 {
let _e1107 = gStep;
gStep = (_e1107 * 0.6666667f);
}
if _e1097 {
let _e1109 = s;
gBack = mix(_e1065, mix(_e1109.xyz, (_e1063 * 0.97f), vec3<f32>(0.42f, 0.42f, 0.42f)), vec3(_e1081));
}
continue;
} else {
break;
}
continuing {
phi_5591_ = (_e1095 + 1i);
}
}
phi_5807_ = _e1069;
if _e1092 {
phi_5807_ = 0f;
}
let _e1117 = phi_5807_;
phi_5806_ = _e1117;
}
let _e1119 = phi_5806_;
let _e1121 = s[3u];
phi_5811_ = _e1121;
phi_5805_ = _e1119;
}
let _e1123 = phi_5811_;
let _e1125 = phi_5805_;
let _e1126 = s;
let _e1127 = _e1126.xyz;
if _e522 {
let _e1128 = (1f - _e479);
let _e1131 = own2_;
let _e1136 = own5_;
let _e1139 = ring[3u];
phi_5828_ = _e1127;
if (_e1084 && (_e1125 > 0.5f)) {
let _e1146 = ro_4;
let _e1147 = rd_4;
let _e1150 = gR;
let _e1152 = ((_e1146 + (_e1147 * _e1071)) / vec3(_e1150));
let _e1156 = (1f - clamp(-(dot(_e1152, _e1147)), 0f, 1f));
let _e1157 = (_e1156 * _e1156);
let _e1158 = (_e1157 * _e1157);
let _e1171 = given.uLevel;
let _e1175 = own5_;
phi_5828_ = (_e1127 + (((((((_e407 * (1f - _e1123)) * _e1158) * _e1158) * (0.25f + (1.4f * clamp(((dot(_e1152, vec3<f32>(-0.5415304f, 0.81229556f, 0.21661215f)) * 0.5f) + 0.5f), 0f, 1f)))) * (0.4f + _e1171)) * _e1128) * (1f - (0.9f * max(_e1175, 0f)))));
}
let _e1182 = phi_5828_;
let _e1183 = ring[3u];
phi_5920_ = _e1182;
if (_e1183 > 0f) {
if _e1084 {
if (_e1079 > 0f) {
if (_e1123 > 0.5f) {
let _e1187 = gAt;
phi_5822_ = min(_e1071, _e1187);
} else {
phi_5822_ = _e1071;
}
let _e1190 = phi_5822_;
phi_5823_ = _e1190;
} else {
let _e1192 = gAt;
phi_5823_ = select(100000000f, _e1192, (_e1123 > 0.5f));
}
let _e1195 = phi_5823_;
phi_5824_ = _e1195;
} else {
phi_5824_ = 100000000f;
}
let _e1197 = phi_5824_;
let _e1198 = ring;
let _e1200 = ring[3u];
if (_e1055 < _e1197) {
phi_5867_ = 1f;
} else {
if ((_e1079 <= 0f) && _e1084) {
phi_5866_ = (1f - _e1123);
} else {
phi_5866_ = 0f;
}
let _e1206 = phi_5866_;
phi_5867_ = _e1206;
}
let _e1208 = phi_5867_;
phi_5920_ = mix(_e1182, _e1198.xyz, vec3((_e1200 * _e1208)));
}
let _e1213 = phi_5920_;
let _e1214 = gR;
let _e1216 = gMany;
let _e1217 = ((_e1053 - _e1214) / _e1216);
let _e1218 = ro_4;
let _e1219 = rd_4;
let _e1226 = clamp(((dot(normalize((_e1218 - (_e1219 * _e1051))), vec3<f32>(-0.5415304f, 0.81229556f, 0.21661215f)) * 0.6f) + 0.5f), 0f, 1f);
if (_e1217 > 0f) {
phi_5918_ = (exp((_e1217 * -2.2f)) * 0.03f);
} else {
phi_5918_ = 0f;
}
let _e1241 = phi_5918_;
let _e1245 = given.uLevel;
phi_5921_ = (_e1213 + ((((_e407 * (1f - _e1123)) * ((((exp(((-(_e1217) * _e1217) * 60f)) * 0.9f) * _e1226) * _e1226) + _e1241)) * (0.35f + (0.9f * _e1245))) * (((_e1128 * (1f - _e1081)) * (1f - (0.8f * max(_e1131, 0f)))) * (1f - max(max(_e1136, 0f), (0.6f * _e1139))))));
} else {
let _e1254 = Q_2[1u];
phi_5922_ = ((_e1127 * _e1061) + _e1059);
if (_e1254 < _e1057) {
phi_5922_ = _e1059;
}
let _e1257 = phi_5922_;
phi_5921_ = _e1257;
}
let _e1259 = phi_5921_;
param_103 = _e1259;
let _e1260 = shown_f((&param_103));
return _e1260;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_104: f32;
var phi_5938_: f32;
let _e304 = given.uStand[0u];
param_104 = _e304;
let _e305 = rot_f((&param_104));
let _e306 = (*p_5);
(*p_5) = (_e305 * _e306);
let _e310 = given.uBend[0u];
if (_e310 > 1.5f) {
let _e312 = (6.2831855f / _e310);
let _e313 = (*p_5);
let _e314 = length(_e313);
if (_e314 > 0.00001f) {
let _e317 = (*p_5)[1u];
let _e319 = (*p_5)[0u];
phi_5938_ = atan2(_e317, _e319);
} else {
phi_5938_ = 0f;
}
let _e322 = phi_5938_;
let _e329 = abs(((_e322 - (floor((_e322 / _e312)) * _e312)) - (3.1415927f / _e310)));
(*p_5) = (vec2<f32>(cos(_e329), sin(_e329)) * _e314);
}
let _e336 = given.uBend[1u];
let _e338 = (*p_5);
let _e339 = (*p_5);
let _e344 = (*p_5);
(*p_5) = (_e344 * max(0.2f, (1f + ((0.55f * _e336) * dot(_e338, _e339)))));
let _e348 = given.uBend[2u];
let _e351 = (*p_5)[1u];
let _e354 = given.uTime;
let _e358 = (*p_5)[1u];
let _e366 = (*p_5)[0u];
let _e371 = (*p_5)[0u];
let _e380 = (*p_5);
(*p_5) = (_e380 + (vec2<f32>((sin(((_e351 * 9f) + (_e354 * 0.53f))) + (0.6f * sin(((_e358 * 21f) - (_e354 * 0.71f))))), (sin(((_e366 * 8f) - (_e354 * 0.47f))) + (0.6f * sin(((_e371 * 19f) + (_e354 * 0.67f)))))) * (0.02f * _e348)));
let _e382 = (*p_5);
let _e385 = given.uStand[3u];
let _e389 = given.uStand;
return ((_e382 / vec2(_e385)) + _e389.yz);
}
fn main_1() {
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: vec2<f32>;
var param_109: vec3<f32>;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var phi_5320_: vec2<f32>;
var phi_5321_: vec3<f32>;
let _e309 = gl_FragCoord_1[0u];
let _e312 = given.uRes[1u];
let _e314 = gl_FragCoord_1[1u];
let _e316 = gl_FragCoord_1;
let _e321 = vec4<f32>(_e309, (_e312 - _e314), _e316.z, _e316.w).xy;
let _e323 = given.uRes;
let _e327 = ((_e321 - (_e323 * 0.5f)) / vec2(_e312));
let _e329 = given.uSize;
let _e332 = (_e327 / vec2((0.5f + _e329)));
let _e334 = given.uWorld;
let _e335 = (_e334 > 0.5f);
phi_5320_ = _e332;
if _e335 {
param_105 = _e332;
let _e336 = worldStand_f((&param_105));
phi_5320_ = _e336;
}
let _e338 = phi_5320_;
param_106 = _e338;
let _e339 = render_f((&param_106));
let _e340 = max(_e339, vec3<f32>(0f, 0f, 0f));
phi_5321_ = _e340;
if _e335 {
param_107 = _e340;
param_108 = _e327;
let _e341 = worldColour_f((&param_107), (&param_108));
phi_5321_ = _e341;
}
let _e343 = phi_5321_;
param_109 = _e343;
let _e345 = given.uHue;
param_110 = _e345;
let _e346 = hueShift_f((&param_109), (&param_110));
param_111 = _e346;
let _e347 = grade_f((&param_111));
let _e349 = given.uTime;
param_112 = (_e321 + vec2((fract(_e349) * 91.7f)));
let _e354 = hash21_f((&param_112));
let _e359 = clamp((_e347 + vec3(((_e354 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e359.x, _e359.y, _e359.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
