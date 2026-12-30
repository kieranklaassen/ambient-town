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
tall: f32,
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
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> gDisc: f32;
var<private> gSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e244 = (*p);
(*p) = fract((_e244 * vec2<f32>(105.354f, 406.228f)));
let _e247 = (*p);
let _e248 = (*p);
let _e251 = (*p);
(*p) = (_e251 + vec2(dot(_e247, (_e248 + vec2<f32>(47.04f, 47.04f)))));
let _e255 = (*p)[0u];
let _e257 = (*p)[1u];
return fract((_e255 * _e257));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e244 = (*c);
let _e252 = (*c)[2u];
let _e256 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e244.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e256)) * _e252);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e246 = (*c_1);
let _e251 = (*c_1);
let _e257 = (*c_1)[2u];
let _e259 = (*c_1)[1u];
let _e262 = mix(vec4<f32>(_e246.z, _e246.y, -1f, 0.6666667f), vec4<f32>(_e251.y, _e251.z, 0f, -0.33333334f), vec4(step(_e257, _e259)));
q = _e262;
let _e265 = (*c_1)[0u];
let _e270 = (*c_1)[0u];
let _e275 = q[0u];
let _e276 = (*c_1)[0u];
r = mix(vec4<f32>(_e262.x, _e262.y, _e262.w, _e265), vec4<f32>(_e270, _e262.y, _e262.z, _e262.x), vec4(step(_e275, _e276)));
let _e281 = r[0u];
let _e283 = r[3u];
let _e285 = r[1u];
let _e287 = (_e281 - min(_e283, _e285));
let _e289 = r[2u];
let _e290 = r[3u];
let _e291 = r[1u];
let _e298 = r[0u];
let _e301 = r[0u];
return vec3<f32>(abs((_e289 + ((_e290 - _e291) / ((6f * _e287) + 0.000001f)))), (_e287 / (_e298 + 0.000001f)), _e301);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4683_: bool;
let _e248 = given.uCalm;
let _e249 = (_e248 <= 0f);
phi_4683_ = _e249;
if _e249 {
let _e251 = given.uPull;
phi_4683_ = (_e251 <= 0f);
}
let _e254 = phi_4683_;
if _e254 {
let _e255 = (*c_2);
return _e255;
}
let _e256 = (*c_2);
param = _e256;
let _e257 = gradeToHsv_f((&param));
h = _e257;
let _e259 = given.uArcMid;
let _e261 = given.uArcWide;
let _e263 = h[0u];
let _e271 = h[1u];
let _e274 = h[2u];
param_1 = vec3<f32>(fract((_e259 + (_e261 * sin((6.2831855f * (_e263 - 0.32f)))))), (_e271 * 0.9f), _e274);
let _e276 = gradeToRgb_f((&param_1));
let _e277 = (*c_2);
let _e279 = given.uPull;
(*c_2) = mix(_e277, _e276, vec3(_e279));
let _e282 = (*c_2);
let _e284 = (*c_2);
(*c_2) = mix(_e284, vec3(dot(_e282, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e248));
let _e288 = min(_e248, 0.5f);
let _e289 = (*c_2);
return ((_e289 * (1f - (0.2f * _e288))) + vec3((0.024f * _e288)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e245 = (*turn);
let _e246 = (_e245 * 6.2831855f);
let _e247 = cos(_e246);
let _e248 = (*c_3);
let _e250 = (*c_3);
let _e255 = (*c_3);
return (((_e248 * _e247) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e250) * sin(_e246))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e255)) * (1f - _e247)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e244 = (*c_4);
return dot(_e244, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5111_: f32;
var phi_5112_: vec3<f32>;
var phi_5113_: f32;
let _e248 = (*c_5);
let _e252 = given.uTouch[0u];
(*c_5) = (min(_e248, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e252)));
let _e256 = (*c_5);
let _e259 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e256, vec3((1f + (select(1.1f, 0.7f, (_e259 < 0f)) * _e259)))), vec3<f32>(0f, 0f, 0f));
let _e267 = (*c_5);
param_2 = _e267;
let _e268 = worldLight_f((&param_2));
let _e271 = given.uTouch[3u];
phi_5111_ = _e268;
if (_e271 > 0f) {
let _e273 = (*c_5);
(*c_5) = max((_e273 + vec3((_e271 * (1f - (2f * min(_e268, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e281 = (*c_5);
param_3 = _e281;
let _e282 = worldLight_f((&param_3));
phi_5111_ = _e282;
}
let _e284 = phi_5111_;
let _e286 = given.uToned;
if (_e286 > 0f) {
let _e288 = clamp(_e284, 0f, 1f);
if (_e288 < 0.5f) {
let _e292 = given.uTones[0i];
let _e295 = given.uTones[1i];
phi_5112_ = mix(_e292, _e295, vec3(smoothstep(0f, 0.5f, _e288)));
} else {
let _e301 = given.uTones[1i];
let _e304 = given.uTones[2i];
phi_5112_ = mix(_e301, _e304, vec3(smoothstep(0.5f, 1f, _e288)));
}
let _e309 = phi_5112_;
let _e310 = (*c_5);
(*c_5) = mix(_e310, _e309, vec3(_e286));
}
let _e313 = (*c_5);
param_4 = _e313;
let _e314 = worldLight_f((&param_4));
let _e316 = (*c_5);
let _e319 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e314), _e316, vec3((1f + (select(1.2f, 1f, (_e319 < 0f)) * _e319)))), vec3<f32>(0f, 0f, 0f));
let _e329 = given.uMist[3u];
if (_e329 > 0f) {
let _e332 = (*p_1)[1u];
let _e334 = clamp((0.5f + _e332), 0f, 1f);
let _e336 = given.uMistFrom;
if (_e336 < 0f) {
phi_5113_ = mix(1f, (1f - _e334), -(_e336));
} else {
phi_5113_ = mix(1f, _e334, _e336);
}
let _e343 = phi_5113_;
let _e344 = (*c_5);
let _e346 = given.uMist;
(*c_5) = mix(_e344, _e346.xyz, vec3(clamp((_e329 * mix(1f, (1.4f * _e343), abs(_e336))), 0f, 1f)));
}
let _e355 = (*c_5);
let _e357 = given.uEdge;
let _e358 = (*p_1);
return (_e355 * (1f - (_e357 * smoothstep(0.3f, 1.05f, length((_e358 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e244 = (*c_6);
(*c_6) = max(_e244, vec3<f32>(0f, 0f, 0f));
let _e247 = (*c_6)[0u];
let _e249 = (*c_6)[1u];
let _e251 = (*c_6)[2u];
let _e253 = max(_e247, max(_e249, _e251));
let _e256 = (1f + _e253);
let _e258 = (*c_6);
(*c_6) = (_e258 * ((1f + (_e253 * 0.1f)) / _e256));
let _e260 = (*c_6);
(*c_6) = mix(_e260, vec3((_e253 / _e256)), vec3(clamp(((_e253 * 0.12f) - 0.1f), 0f, 1f)));
let _e268 = (*c_6);
return pow(_e268, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn shown_f(col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
var phi_5084_: vec3<f32>;
let _e245 = (*col);
param_5 = (_e245 * 1.25f);
let _e247 = tone_f((&param_5));
let _e250 = given.uOwn[4i];
let _e254 = given.uOwn[5i];
let _e258 = clamp(max(max(_e250, 0f), (0.8f * max(_e254, 0f))), 0f, 1f);
if (_e258 > 0f) {
let _e260 = (*col);
phi_5084_ = mix(_e247, pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e260, vec3<f32>(0f, 0f, 0f)) * -1.75f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f)), vec3(_e258));
} else {
phi_5084_ = _e247;
}
let _e269 = phi_5084_;
return _e269;
}
fn bump_f(x: ptr<function, f32>) -> f32 {
let _e244 = (*x);
let _e245 = (*x);
(*x) = clamp((1f - (_e244 * _e245)), 0f, 1f);
let _e249 = (*x);
let _e250 = (*x);
return (_e249 * _e250);
}
fn shadeDot_f(d: ptr<function, Dot>, ndv: ptr<function, f32>) -> vec3<f32> {
let _e246 = (*d).hue;
let _e248 = (*d).loud;
let _e250 = (*ndv);
let _e252 = (*ndv);
let _e254 = (*ndv);
let _e259 = (*ndv);
let _e260 = (*ndv);
let _e261 = (_e259 * _e260);
let _e262 = (_e261 * _e261);
let _e263 = (*d).hue;
let _e268 = (*d).loud;
let _e270 = (*d).loud;
let _e273 = (*ndv);
let _e274 = (1f - _e273);
let _e275 = (*d).hue;
let _e278 = (*d).loud;
let _e283 = (*ndv);
let _e287 = (*d).hue;
let _e290 = (*d).ring;
let _e292 = (*ndv);
let _e294 = (*ndv);
return ((((((_e246 * _e248) * (0.06f + (((1.2f * _e250) * _e252) * sqrt(_e254)))) + (((((mix(_e263, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e262) * _e262) * _e262) * _e268) * _e270)) + (((_e275 * _e274) * _e274) * (0.03f + (0.5f * _e278)))) + (vec3<f32>(0.03f, 0.04f, 0.06f) * (0.4f + _e283))) + ((mix(_e287, vec3<f32>(1f, 0.92f, 0.82f), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e290) * (0.15f + ((0.85f * _e292) * _e294))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e244 = (*x_1);
let _e246 = (clamp(_e244, 0f, 1f) * 15f);
let _e248 = i32(floor(_e246));
let _e251 = given.uBands[_e248];
let _e256 = given.uBands[min((_e248 + 1i), 15i)];
return mix(_e251, _e256, fract(_e246));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_291_: bool;
var phi_298_: bool;
var phi_305_: bool;
let _e245 = (*uv)[0u];
let _e246 = (_e245 < 0f);
phi_291_ = _e246;
if !(_e246) {
let _e248 = (*uv)[0u];
phi_291_ = (_e248 > 1f);
}
let _e251 = phi_291_;
phi_298_ = _e251;
if !(_e251) {
let _e254 = (*uv)[1u];
phi_298_ = (_e254 < 0f);
}
let _e257 = phi_298_;
phi_305_ = _e257;
if !(_e257) {
let _e260 = (*uv)[1u];
phi_305_ = (_e260 > 1f);
}
let _e263 = phi_305_;
if _e263 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e264 = (*uv);
let _e265 = textureSample(uMapT, uMapS, _e264);
return _e265;
}
fn dotAt_f(id: ptr<function, vec2<f32>>) -> Dot {
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_6: vec2<f32>;
var param_7: f32;
var param_8: f32;
var d_1: Dot;
var param_9: f32;
var param_10: f32;
var phi_4856_: f32;
let _e253 = (*id)[0u];
let _e254 = (_e253 + 0.5f);
let _e255 = (_e254 * 0.033333335f);
let _e263 = (*id)[1u];
let _e268 = vec2<f32>(fract(((_e263 + 0.5f) * 0.010416667f)), (1f - abs(((fract(((_e255 + 0.5f) * 0.5f)) * 2f) - 1f))));
uv_1 = _e268;
param_6 = _e268;
let _e269 = piece_f((&param_6));
m = _e269;
let _e273 = (1f / (1f + ((_e254 * 0.05333334f) * _e255)));
let _e275 = uv_1[0u];
let _e277 = given.uLoop;
let _e281 = (fract(((_e275 - _e277) + 0.5f)) - 0.5f);
param_7 = (_e281 * 13.440001f);
let _e284 = bump_f((&param_7));
if (_e284 > 0f) {
let _e287 = uv_1[1u];
param_8 = _e287;
let _e288 = band_f((&param_8));
phi_4856_ = ((_e284 * _e288) * _e273);
} else {
phi_4856_ = 0f;
}
let _e292 = phi_4856_;
let _e294 = m[3u];
let _e296 = given.uEnergy;
d_1.loud = (clamp((_e294 * (0.6f + (0.6f * _e296))), 0f, 1f) * _e273);
let _e304 = m[3u];
d_1.hue = (_e269.xyz / vec3(max(_e304, 0.001f)));
let _e309 = d_1.hue;
let _e312 = d_1.hue;
d_1.hue = max(mix(vec3(dot(_e309, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e312, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e315 = d_1.hue;
let _e316 = m[3u];
d_1.hue = mix(vec3<f32>(0.5f, 0.72f, 1f), _e315, vec3(clamp((_e316 * 5f), 0f, 1f)));
let _e321 = d_1.loud;
let _e323 = d_1.loud;
let _e331 = d_1.loud;
d_1.loud = max(_e331, (0.45f * _e292));
let _e335 = length(vec2<f32>(_e254, (_e281 * 96f)));
d_1.ring = 0f;
let _e338 = given.uHits;
if (_e338 > 0.01f) {
param_9 = ((_e335 - ((1f - _e338) * 22f)) * 0.4f);
let _e344 = bump_f((&param_9));
let _e347 = given.uCue;
param_10 = ((_e335 - ((1f - _e347) * 40f)) * 0.25f);
let _e353 = bump_f((&param_10));
d_1.ring = ((_e338 * _e344) + ((0.7f * _e347) * _e353));
}
let _e356 = d_1.loud;
let _e360 = d_1.ring;
d_1.r = min(0.42f, ((0.055f + (0.27f * sqrt(_e356))) + (0.14f * _e360)));
let _e365 = d_1.r;
let _e368 = d_1.ring;
let _e370 = (*id)[1u];
d_1.c = vec3<f32>(_e254, (((_e365 + 0.04f) + ((((2.3f * _e321) * sqrt(_e323)) * (0.16f + (0.84f * _e284))) + (1.2f * _e292))) + _e368), (_e370 + 0.5f));
let _e374 = d_1;
return _e374;
}
fn plain_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, fogK: ptr<function, f32>, nowZ: ptr<function, f32>, most: ptr<function, f32>) -> vec3<f32> {
var inv: vec3<f32>;
var id_1: vec2<f32>;
var stp: vec2<f32>;
var tMax: vec2<f32>;
var tDel: vec2<f32>;
var d_2: Dot;
var param_11: vec2<f32>;
var param_12: Dot;
var param_13: f32;
var q_1: vec3<f32>;
var param_14: f32;
var lv: vec3<f32>;
var param_15: f32;
var phi_4876_: f32;
var phi_4857_: f32;
var phi_4868_: f32;
var phi_4862_: vec3<f32>;
var phi_4861_: f32;
var phi_4860_: bool;
var phi_4859_: f32;
var phi_4858_: i32;
var phi_4864_: vec3<f32>;
var phi_4863_: f32;
var phi_4872_: vec3<f32>;
var phi_4892_: f32;
var phi_4890_: vec3<f32>;
var phi_4886_: bool;
var phi_4882_: f32;
var phi_4881_: vec3<f32>;
var local: f32;
let _e262 = (*rd)[1u];
if (_e262 > -0.0001f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e264 = (*rd);
let _e268 = (*rd);
(*rd) = (_e268 + (step(abs(_e264), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e270 = (*rd);
let _e271 = (vec3<f32>(1f, 1f, 1f) / _e270);
inv = _e271;
let _e273 = given.uHits;
let _e275 = given.uCue;
let _e277 = max(_e273, (0.7f * _e275));
let _e278 = (*most);
let _e282 = (((2.3f + (1.2f * _e278)) + _e277) + 0.95f);
let _e284 = (*ro)[1u];
let _e287 = inv[1u];
let _e289 = max(((_e282 - _e284) * _e287), 0f);
let _e290 = (*ro)[1u];
let _e292 = inv[1u];
let _e293 = (-(_e290) * _e292);
let _e295 = (*ro)[2u];
let _e297 = (*rd)[2u];
let _e300 = (*nowZ);
phi_4876_ = _e282;
phi_4857_ = _e289;
if (((_e295 + (_e297 * _e289)) - _e300) > 12f) {
let _e303 = (1.268f + _e277);
let _e304 = (*ro)[1u];
let _e306 = inv[1u];
phi_4876_ = _e303;
phi_4857_ = max(((_e303 - _e304) * _e306), 0f);
}
let _e310 = phi_4876_;
let _e312 = phi_4857_;
if (_e312 > 130f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e314 = (*ro);
let _e315 = (*rd);
let _e320 = floor((_e314 + (_e315 * (_e312 + 0.001f))).xz);
id_1 = _e320;
let _e321 = (*rd);
let _e323 = sign(_e321.xz);
stp = _e323;
let _e326 = (*ro);
let _e329 = _e271.xz;
tMax = (((_e320 + max(_e323, vec2<f32>(0f, 0f))) - _e326.xz) * _e329);
tDel = abs(_e329);
let _e332 = (*rd);
let _e334 = (*rd);
let _e336 = dot(_e332.xz, _e334.xz);
phi_4868_ = _e293;
phi_4862_ = vec3<f32>(0f, 0f, 0f);
phi_4861_ = 0f;
phi_4860_ = false;
phi_4859_ = 1f;
phi_4858_ = 0i;
loop {
let _e338 = phi_4868_;
let _e340 = phi_4862_;
let _e342 = phi_4861_;
let _e344 = phi_4860_;
let _e346 = phi_4859_;
let _e348 = phi_4858_;
phi_4881_ = _e340;
if (_e348 < 46i) {
let _e350 = id_1;
param_11 = _e350;
let _e351 = dotAt_f((&param_11));
d_2 = _e351;
let _e353 = d_2.c;
let _e354 = (*ro);
let _e355 = (_e353 - _e354);
let _e356 = (*rd);
let _e357 = dot(_e355, _e356);
let _e360 = (dot(_e355, _e355) - (_e357 * _e357));
let _e362 = sqrt(max(_e360, 0f));
let _e364 = (*fogK);
let _e369 = ((exp((-(_e357) * _e364)) * _e346) * step(0f, _e357));
let _e373 = given.uRes[1u];
let _e374 = ((_e357 * 1.2f) / _e373);
let _e379 = d_2.r;
let _e381 = clamp(((0.012f + _e374) + select(0f, 0.04f, _e344)), 0.004f, (0.49f - _e379));
let _e382 = d_2.r;
let _e384 = d_2.r;
let _e386 = smoothstep((_e382 + _e381), (_e384 - _e381), _e362);
phi_4864_ = _e340;
phi_4863_ = _e342;
if (_e386 > 0f) {
let _e388 = d_2.r;
let _e389 = d_2.r;
let _e396 = ((1f - _e342) * _e386);
param_12 = _e351;
param_13 = sqrt(clamp((1f - (_e360 / (_e388 * _e389))), 0f, 1f));
let _e397 = shadeDot_f((&param_12), (&param_13));
phi_4864_ = (_e340 + ((_e397 * _e396) * _e369));
phi_4863_ = (_e342 + _e396);
}
let _e403 = phi_4864_;
let _e405 = phi_4863_;
let _e407 = d_2.r;
let _e410 = clamp(((0.5f - _e362) / (0.5f - _e407)), 0f, 1f);
let _e411 = (_e410 * _e410);
let _e412 = (1f - _e405);
let _e414 = d_2.hue;
let _e417 = d_2.loud;
let _e418 = d_2.loud;
let _e422 = d_2.ring;
let _e429 = (_e403 + (((((_e414 * _e412) * (((_e417 * _e418) * 0.35f) + (0.4f * _e422))) * _e411) * _e411) * _e369));
let _e432 = d_2.c[1u];
let _e433 = d_2.r;
let _e434 = (_e432 - _e433);
local = _e405;
phi_4872_ = _e429;
if (_e434 > 0.12f) {
let _e436 = d_2.c;
let _e438 = (*ro);
let _e441 = (*rd);
let _e445 = (*ro);
let _e446 = (*rd);
let _e448 = (_e445 + (_e446 * (dot((_e436.xz - _e438.xz), _e441.xz) / _e336)));
q_1 = _e448;
let _e450 = d_2.c;
param_14 = (length((_e448.xz - _e450.xz)) / (_e374 + 0.049999997f));
let _e457 = bump_f((&param_14));
let _e462 = q_1[1u];
let _e465 = q_1[1u];
let _e469 = d_2.hue;
let _e471 = d_2.loud;
let _e475 = q_1[1u];
phi_4872_ = (_e429 + ((((_e469 * (_e412 * (((_e457 * min(1f, (0.045f / (0.02f + _e374)))) * step(0f, _e462)) * step(_e465, _e434)))) * (0.25f + (0.5f * _e471))) * (0.35f + ((0.65f * _e475) / _e434))) * _e369));
}
let _e483 = phi_4872_;
if (_e405 > 0.985f) {
phi_4881_ = _e483;
break;
}
let _e486 = tMax[0u];
let _e488 = tMax[1u];
if (min(_e486, _e488) > _e338) {
if (_e344 || (_e293 > 70f)) {
phi_4881_ = _e483;
break;
}
let _e493 = (*ro);
let _e494 = (*rd);
let _e496 = (_e493 + (_e494 * _e293));
let _e497 = d_2.c;
let _e498 = (_e497 - _e496);
lv = _e498;
let _e499 = dot(_e498, _e498);
let _e500 = d_2.loud;
let _e501 = d_2.r;
let _e503 = d_2.r;
let _e507 = lv[1u];
param_15 = (length((fract(_e496.xz) - vec2<f32>(0.5f, 0.5f))) * 2f);
let _e518 = bump_f((&param_15));
let _e520 = d_2.hue;
let _e524 = (*fogK);
let _e529 = (*rd)[1u];
let _e530 = (1f + _e529);
let _e531 = (_e530 * _e530);
let _e535 = (*ro)[1u];
(*ro)[1u] = -(_e535);
let _e537 = (*rd)[1u];
(*rd)[1u] = -(_e537);
let _e539 = (*rd)[1u];
phi_4892_ = (_e293 + min((_e310 / _e539), (6f / sqrt(_e336))));
phi_4890_ = (_e483 + (((_e520 * _e412) * ((((((_e500 * _e501) * _e503) * 2f) * _e507) / ((_e499 * sqrt(_e499)) + 0.02f)) * _e518)) * exp((-(_e293) * _e524))));
phi_4886_ = true;
phi_4882_ = (0.22f + ((0.6f * _e531) * _e531));
continue;
}
let _e545 = tMax[0u];
let _e546 = tMax[1u];
if (_e545 < _e546) {
let _e549 = tDel[0u];
let _e550 = tMax[0u];
tMax[0u] = (_e550 + _e549);
let _e553 = stp[0u];
let _e555 = id_1[0u];
id_1[0u] = (_e555 + _e553);
} else {
let _e558 = tDel[1u];
let _e559 = tMax[1u];
tMax[1u] = (_e559 + _e558);
let _e562 = stp[1u];
let _e564 = id_1[1u];
id_1[1u] = (_e564 + _e562);
}
phi_4892_ = _e338;
phi_4890_ = _e483;
phi_4886_ = _e344;
phi_4882_ = _e346;
continue;
} else {
break;
}
continuing {
let _e567 = phi_4892_;
let _e569 = phi_4890_;
let _e571 = phi_4886_;
let _e573 = phi_4882_;
phi_4868_ = _e567;
phi_4862_ = _e569;
let _e583 = local;
phi_4861_ = _e583;
phi_4860_ = _e571;
phi_4859_ = _e573;
phi_4858_ = (_e348 + 1i);
}
}
let _e576 = phi_4881_;
return _e576;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e249 = (*p_2);
let _e250 = floor(_e249);
let _e251 = (*p_2);
let _e252 = fract(_e251);
f = ((_e252 * _e252) * (vec2<f32>(3f, 3f) - (_e252 * 2f)));
param_16 = _e250;
let _e257 = hash21_f((&param_16));
param_17 = (_e250 + vec2<f32>(1f, 0f));
let _e259 = hash21_f((&param_17));
let _e261 = f[0u];
param_18 = (_e250 + vec2<f32>(0f, 1f));
let _e264 = hash21_f((&param_18));
param_19 = (_e250 + vec2<f32>(1f, 1f));
let _e266 = hash21_f((&param_19));
let _e267 = f[0u];
let _e270 = f[1u];
return mix(mix(_e257, _e259, _e261), mix(_e264, _e266, _e267), _e270);
}
fn stuff_f(d_3: ptr<function, Lamp>, n: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>) -> vec3<f32> {
var was: Dot;
var param_20: Dot;
var param_21: f32;
let _e250 = (*d_3).c;
was.c = _e250;
let _e253 = (*d_3).r;
was.r = _e253;
let _e256 = (*d_3).hue;
was.hue = _e256;
let _e259 = (*d_3).loud;
was.loud = _e259;
let _e262 = (*d_3).ring;
was.ring = _e262;
let _e264 = (*n);
let _e265 = (*v);
let _e268 = clamp(-(dot(_e264, _e265)), 0f, 1f);
let _e271 = given.uOwn[4i];
let _e272 = max(_e271, 0f);
let _e275 = given.uOwn[5i];
let _e277 = max(-(_e275), 0f);
let _e282 = was;
param_20 = _e282;
param_21 = _e268;
let _e283 = shadeDot_f((&param_20), (&param_21));
let _e284 = (*d_3).hue;
let _e285 = (*d_3).hue;
let _e288 = (_e284 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e285 * 0.7f)));
let _e289 = (*n);
let _e290 = gSun;
let _e294 = clamp(((dot(_e289, _e290) * 0.7f) + 0.3f), 0f, 1f);
let _e296 = (*n)[1u];
let _e307 = (*d_3).loud;
let _e312 = (*d_3).h;
let _e316 = (*v);
let _e317 = (*n);
let _e319 = gSun;
let _e324 = (*d_3).hue;
let _e326 = (*d_3).ring;
let _e331 = (*d_3).hue;
let _e332 = (*d_3).loud;
let _e334 = (*d_3).loud;
let _e343 = (1f - _e268);
let _e344 = (_e343 * _e343);
let _e345 = (*d_3).loud;
let _e347 = (*d_3).loud;
let _e351 = (*d_3).hue;
let _e354 = given.uKind[3i];
let _e358 = (*d_3).loud;
let _e362 = (*n)[1u];
let _e370 = (*d_3).hue;
let _e371 = (*d_3).ring;
return mix(mix(_e283, ((((_e288 * ((0.14f + ((0.2f * (0.5f + (0.5f * _e296))) * (0.5f + _e272))) + ((1.15f * _e294) * _e294))) * (0.7f + (0.6f * _e307))) * (0.85f + (0.3f * _e312))) + ((vec3((pow(clamp(dot(reflect(_e316, _e317), _e319), 0f, 1f), 20f) * 0.14f)) + ((mix(_e324, vec3<f32>(1f, 0.92f, 0.82f), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e326) * 0.9f)) + ((((_e331 * _e332) * _e334) * 0.12f) * (1f - _e272)))), vec3(max(max(_e275, 0f), (_e272 * (1f - _e277))))), (((_e288 * (0.006f + ((0.035f * _e345) * _e347))) + ((((mix(_e351, _e354, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e344) * _e344) * (0.35f + (0.9f * _e358))) * (0.4f + (0.6f * clamp((0.5f + (0.6f * _e362)), 0f, 1f))))) + ((_e370 * _e371) * 0.7f)), vec3(_e277));
}
fn tri_f(x_2: ptr<function, f32>) -> f32 {
let _e244 = (*x_2);
(*x_2) = (abs((fract(_e244) - 0.5f)) * 2f);
let _e249 = (*x_2);
let _e250 = (*x_2);
let _e252 = (*x_2);
return ((_e249 * _e250) * (3f - (2f * _e252)));
}
fn lampAt_f(id_2: ptr<function, vec2<f32>>) -> Lamp {
var uv_2: vec2<f32>;
var m_1: vec4<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var d_4: Lamp;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var by: vec2<f32>;
var param_30: f32;
var phi_4896_: f32;
let _e258 = (*id_2)[0u];
let _e259 = (_e258 + 0.5f);
let _e262 = given.uOwn[0i];
let _e266 = exp2((_e262 * select(1.5f, 0.6f, (_e262 > 0f))));
let _e268 = (_e259 / (30f * _e266));
let _e269 = (_e268 + 0.5f);
let _e270 = (_e269 * 0.5f);
let _e276 = (*id_2)[1u];
let _e279 = floor(((96f * _e266) + 0.5f));
let _e283 = (_e276 - (floor((_e276 / _e279)) * _e279));
let _e287 = vec2<f32>(((_e283 + 0.5f) / _e279), (1f - abs(((fract(_e270) * 2f) - 1f))));
uv_2 = _e287;
let _e288 = textureSample(uMapT, uMapS, _e287);
m_1 = _e288;
let _e292 = (1f / (1f + ((1.6f * _e268) * _e268)));
let _e293 = (*id_2)[0u];
param_22 = vec2<f32>(_e293, _e283);
let _e295 = hash21_f((&param_22));
let _e298 = fract(((_e295 * 57.31f) + 0.37f));
let _e301 = given.uOwn[6i];
let _e302 = max(_e301, 0f);
let _e304 = max(-(_e301), 0f);
let _e307 = given.uOwn[1i];
let _e308 = max(_e307, 0f);
let _e310 = uv_2[0u];
let _e312 = given.uLoop;
let _e316 = (fract(((_e310 - _e312) + 0.5f)) - 0.5f);
param_23 = (_e316 * 13.440001f);
let _e319 = bump_f((&param_23));
let _e321 = uv_2[1u];
param_24 = _e321;
let _e322 = band_f((&param_24));
let _e324 = ((_e319 * _e322) * _e292);
let _e326 = m_1[3u];
let _e328 = given.uEnergy;
let _e333 = (clamp((_e326 * (0.6f + (0.6f * _e328))), 0f, 1f) * _e292);
let _e335 = m_1[3u];
let _e338 = (_e288.xyz / vec3(max(_e335, 0.001f)));
let _e345 = given.uKind[1i];
let _e348 = given.uKind[0i];
let _e349 = uv_2[1u];
let _e355 = given.uKind[2i];
let _e356 = (0.5f * _e298);
let _e360 = m_1[3u];
d_4.hue = mix(mix(mix(_e345, _e348, vec3(smoothstep(0.15f, 0.85f, _e349))), _e355, vec3((_e356 * _e298))), max(mix(vec3(dot(_e338, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e338, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f)), vec3(smoothstep(0f, 0.25f, _e360)));
let _e375 = given.uOwn[2i];
let _e381 = uv_2[0u];
param_25 = ((3f * _e381) + (_e269 * 0.8f));
let _e385 = tri_f((&param_25));
let _e386 = uv_2[0u];
param_26 = (((2f * _e386) - _e270) + 0.16f);
let _e390 = tri_f((&param_26));
let _e401 = given.uOwn[3i];
let _e406 = given.uTime;
param_27 = ((_e406 * (0.05f + (0.05f * _e295))) + (_e295 * 7f));
let _e412 = tri_f((&param_27));
let _e423 = mix(1f, _e266, 0.6f);
let _e427 = length(vec2<f32>((_e259 / _e266), (_e316 * 96f)));
let _e429 = given.uHits;
if (_e429 > 0.01f) {
param_28 = ((_e427 - ((1f - _e429) * 22f)) * 0.4f);
let _e435 = bump_f((&param_28));
let _e438 = given.uCue;
param_29 = ((_e427 - ((1f - _e438) * 40f)) * 0.25f);
let _e444 = bump_f((&param_29));
phi_4896_ = ((_e429 * _e435) + ((0.7f * _e438) * _e444));
} else {
phi_4896_ = 0f;
}
let _e448 = phi_4896_;
d_4.ring = (_e448 + ((0.25f * _e429) * step(0.75f, _e298)));
let _e457 = (0.45f * _e324);
d_4.loud = max(sqrt(((_e333 * _e333) + 0.05f)), _e457);
let _e464 = d_4.ring;
let _e466 = ((0.055f + (0.27f * sqrt(max(_e333, _e457)))) + (0.1f * _e464));
let _e475 = (*id_2)[0u];
let _e483 = (mix(1f, smoothstep(0.36f, 0.46f, fract(((_e295 * 31.7f) + _e298))), _e302) * (1f - (_e304 * step(0.5f, (_e475 - (floor((_e475 / 3f)) * 3f))))));
let _e492 = (sqrt(((_e466 * _e466) + 0.02f)) * ((mix(1f, (0.55f + (0.7f * _e298)), _e302) * mix(1f, 0.5f, _e308)) * (1f + (0.22f * _e304))));
let _e493 = d_4.loud;
d_4.loud = (_e493 * _e483);
let _e495 = d_4.ring;
d_4.ring = (_e495 * _e483);
let _e497 = ((((((((((2.3f * _e333) * sqrt(_e333)) * (0.16f + (0.84f * _e319))) + (1.2f * _e324)) * (1f - (0.94f * max(-(_e375), 0f)))) + (max(_e375, 0f) * ((2.9f * (_e385 * (0.1f + (0.9f * _e390)))) + _e356))) + (max(_e401, 0f) * ((0.4f + (2.6f * _e298)) + (0.5f * _e412)))) + ((0.55f * max(-(_e401), 0f)) * (0.5f + _e295))) * _e423) * _e483);
d_4.r = clamp((mix(_e492, (0.3f + (0.42f * _e492)), max(-(_e307), 0f)) * _e483), 0.004f, 0.45f);
let _e506 = d_4.r;
let _e514 = ((_e506 * exp2((_e307 * select(2.7f, 2.6f, (_e307 > 0f))))) + ((0.5f * _e308) * _e497));
let _e515 = d_4.r;
d_4.tall = (_e514 / _e515);
d_4.h = _e295;
let _e523 = d_4.r;
by = ((((vec2<f32>(_e295, _e298) - vec2<f32>(0.5f, 0.5f)) * 2f) * _e302) * max((0.46f - _e523), 0f));
let _e527 = d_4.r;
let _e532 = uv_2[0u];
param_30 = ((((_e406 * 0.11f) + (9f * _e532)) + (_e259 * 0.037f)) + (0.16f * _e295));
let _e539 = tri_f((&param_30));
let _e544 = by[0u];
by[0u] = (_e544 + ((_e308 * min(0.3f, (0.46f - _e527))) * ((2f * _e539) - 1f)));
let _e546 = by[0u];
let _e547 = d_4.r;
let _e549 = d_4.r;
by[0u] = clamp(_e546, (_e547 - 0.48f), (0.48f - _e549));
let _e552 = by[0u];
let _e555 = (1f - _e308);
let _e558 = d_4.ring;
let _e563 = (*id_2)[1u];
let _e566 = by[1u];
d_4.c = vec3<f32>((_e259 + _e552), (((_e514 + 0.03f) + (_e497 * _e555)) + (((0.6f * _e558) * _e423) * _e555)), ((_e563 + 0.5f) + _e566));
let _e570 = d_4;
return _e570;
}
fn drawn_f(k: ptr<function, vec3<f32>>, ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, fogK_1: ptr<function, f32>, haze: ptr<function, vec3<f32>>) -> vec3<f32> {
var d_5: Lamp;
var param_31: vec2<f32>;
var param_32: Lamp;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
let _e254 = (*k)[2u];
if (_e254 > 0.5f) {
let _e257 = (*ro_1)[1u];
(*ro_1)[1u] = -(_e257);
let _e260 = (*rd_1)[1u];
(*rd_1)[1u] = -(_e260);
}
let _e262 = (*k);
param_31 = _e262.xy;
let _e264 = lampAt_f((&param_31));
d_5 = _e264;
let _e266 = d_5.tall;
let _e268 = vec3<f32>(1f, (1f / _e266), 1f);
let _e270 = d_5.c;
let _e271 = (*ro_1);
let _e273 = ((_e270 - _e271) * _e268);
let _e274 = (*rd_1);
let _e275 = (_e274 * _e268);
let _e276 = dot(_e275, _e275);
let _e278 = (dot(_e273, _e275) / _e276);
let _e287 = d_5.r;
let _e293 = d_5.r;
let _e294 = d_5.r;
let _e302 = (((((_e275 * _e278) - _e273) / vec3(_e287)) - ((_e275 / vec3(sqrt(_e276))) * sqrt(clamp((1f - (max((dot(_e273, _e273) - ((_e278 * _e278) * _e276)), 0f) / (_e293 * _e294))), 0f, 1f)))) * _e268);
let _e303 = (*haze);
param_32 = _e264;
param_33 = (_e302 / vec3(max(length(_e302), 0.0001f)));
let _e308 = (*rd_1);
param_34 = _e308;
let _e309 = stuff_f((&param_32), (&param_33), (&param_34));
let _e312 = (*fogK_1);
return mix(_e303, _e309, vec3(exp((-(max(_e278, 0f)) * _e312))));
}
fn sky_f(rd_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_35: vec2<f32>;
let _e246 = (*rd_2)[1u];
let _e247 = max(_e246, 0f);
let _e250 = given.uOwn[4i];
let _e253 = max(-(_e250), 0f);
let _e256 = given.uKind[1i];
let _e260 = given.uKind[2i];
let _e263 = given.uKind[3i];
let _e264 = mix(_e260, _e263, vec3<f32>(0.55f, 0.55f, 0.55f));
let _e265 = (_e264 * _e264);
let _e279 = (*rd_2);
let _e281 = dot(normalize(_e279), vec3<f32>(0.15783475f, 0.044391025f, 0.98646724f));
let _e290 = gDisc;
let _e295 = given.uLevel;
let _e301 = (*rd_2)[0u];
let _e304 = given.uTime;
param_35 = vec2<f32>(((_e301 * 5f) + (_e304 * 0.01f)), (_e247 * 26f));
let _e309 = noise_f((&param_35));
return (((((mix(((_e256 * _e256) * 0.28f), (_e265 * 0.85f), vec3(exp((_e247 * -4.5f)))) + ((_e265 * exp((_e247 * -14f))) * 0.35f)) * _e253) + ((((_e263 * _e253) * _e263) * ((0.5f * exp(((_e281 - 1f) * 60f))) + ((1.3f * smoothstep(0.99935f, 0.9996f, _e281)) * _e290))) * (0.6f + (0.5f * _e295)))) * (0.94f + (0.12f * _e309))) + (mix(vec3<f32>(0.8f, 0.79f, 0.77f), (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e256 * 0.6f)), vec3((0.15f + (0.4f * smoothstep(0f, 0.5f, _e247))))) * max(_e250, 0f)));
}
fn field_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, fogK_2: ptr<function, f32>, nowZ_1: ptr<function, f32>, most_1: ptr<function, f32>) -> vec3<f32> {
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var inv_1: vec3<f32>;
var first: vec3<f32>;
var param_38: vec3<f32>;
var id_3: vec2<f32>;
var stp_1: vec2<f32>;
var tMax_1: vec2<f32>;
var tDel_1: vec2<f32>;
var d_6: Lamp;
var param_39: vec2<f32>;
var q_2: vec3<f32>;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var qg: vec3<f32>;
var d_7: Lamp;
var param_51: vec2<f32>;
var lv_1: vec3<f32>;
var param_52: f32;
var e: Lamp;
var param_53: vec2<f32>;
var le: vec3<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var phi_4898_: vec3<f32>;
var phi_2271_: bool;
var phi_4899_: f32;
var phi_4900_: f32;
var phi_4903_: f32;
var phi_2441_: bool;
var phi_2470_: bool;
var phi_4961_: f32;
var phi_4908_: f32;
var phi_4948_: f32;
var phi_4944_: vec3<f32>;
var phi_4930_: f32;
var phi_4922_: f32;
var phi_4915_: f32;
var phi_4914_: f32;
var phi_4913_: f32;
var phi_4912_: bool;
var phi_4910_: i32;
var phi_5021_: f32;
var phi_5000_: vec3<f32>;
var phi_4978_: vec3<f32>;
var phi_5074_: f32;
var phi_5011_: vec3<f32>;
var phi_5073_: f32;
var phi_5010_: vec3<f32>;
var phi_4996_: f32;
var phi_4988_: vec3<f32>;
var phi_4974_: f32;
var phi_5072_: f32;
var phi_5009_: vec3<f32>;
var phi_4995_: f32;
var phi_4987_: vec3<f32>;
var phi_4973_: f32;
var phi_4939_: f32;
var phi_3053_: bool;
var phi_5080_: f32;
var phi_5066_: f32;
var phi_5064_: f32;
var phi_5062_: bool;
var phi_5028_: f32;
var phi_5036_: f32;
var phi_5020_: f32;
var phi_4999_: vec3<f32>;
var phi_4994_: f32;
var phi_4991_: vec3<f32>;
var phi_4977_: vec3<f32>;
var phi_4972_: f32;
var phi_5013_: vec3<f32>;
var phi_5039_: vec3<f32>;
var local_1: bool;
var phi_5049_: f32;
var phi_5037_: f32;
var phi_5041_: f32;
var phi_5040_: i32;
var local_2: f32;
var phi_5054_: vec3<f32>;
var phi_5052_: vec3<f32>;
var phi_5055_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: f32;
let _e286 = given.uOwn[4i];
let _e287 = abs(_e286);
let _e288 = max(_e286, 0f);
let _e289 = gDisc;
gDisc = 0f;
let _e290 = (_e287 > 0f);
if _e290 {
let _e292 = (*rd_3)[0u];
let _e294 = (*rd_3)[2u];
param_36 = normalize(vec3<f32>(_e292, 0.012f, max(_e294, 0.2f)));
let _e298 = sky_f((&param_36));
phi_4898_ = _e298;
} else {
phi_4898_ = vec3<f32>(0f, 0f, 0f);
}
let _e300 = phi_4898_;
gDisc = _e289;
let _e302 = (*rd_3)[1u];
let _e303 = (_e302 > -0.0001f);
phi_2271_ = _e303;
if _e303 {
let _e305 = (*ro_2)[1u];
let _e308 = given.uOwn[0i];
let _e316 = given.uOwn[2i];
let _e321 = given.uOwn[3i];
let _e333 = given.uOwn[1i];
phi_2271_ = (_e305 > (((0.95f + (mix(1f, exp2((_e308 * select(1.5f, 0.6f, (_e308 > 0f)))), 0.6f) * (((3.4f * max(_e316, 0f)) + (3.3f * max(_e321, 0f))) + (0.85f * max(-(_e321), 0f))))) + (2.6f * max(_e333, 0f))) + 0.5f));
}
let _e340 = phi_2271_;
if _e340 {
let _e341 = (*rd_3);
param_37 = _e341;
let _e342 = sky_f((&param_37));
return _e342;
}
let _e343 = (*rd_3);
let _e347 = (*rd_3);
(*rd_3) = (_e347 + (step(abs(_e343), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
let _e349 = (*rd_3);
let _e350 = (vec3<f32>(1f, 1f, 1f) / _e349);
inv_1 = _e350;
let _e351 = (*rd_3);
first = _e351;
let _e352 = (*ro_2);
let _e355 = given.uOwn[5i];
let _e356 = max(_e355, 0f);
let _e361 = max(_e288, (_e356 * (1f - max(-(_e286), 0f))));
let _e363 = given.uHits;
let _e365 = given.uCue;
let _e371 = given.uOwn[0i];
let _e375 = exp2((_e371 * select(1.5f, 0.6f, (_e371 > 0f))));
let _e376 = mix(1f, _e375, 0.6f);
let _e377 = ((0.6f * max(_e363, (0.7f * _e365))) * _e376);
let _e380 = given.uOwn[2i];
let _e381 = max(_e380, 0f);
let _e385 = given.uOwn[3i];
let _e386 = max(_e385, 0f);
let _e390 = max(-(_e385), 0f);
let _e397 = given.uOwn[1i];
let _e398 = max(_e397, 0f);
let _e400 = ((0.95f + (_e376 * (((3.4f * _e381) + (3.3f * _e386)) + (0.85f * _e390)))) + (2.6f * _e398));
let _e401 = (*most_1);
let _e411 = ((_e400 + (((2.3f + (1.2f * _e401)) * (1f - (0.94f * max(-(_e380), 0f)))) * _e376)) + _e377);
let _e412 = (*rd_3)[1u];
let _e413 = (_e412 < 0f);
if _e413 {
let _e415 = (*ro_2)[1u];
let _e418 = inv_1[1u];
phi_4899_ = max(((_e411 - _e415) * _e418), 0f);
} else {
phi_4899_ = 0f;
}
let _e422 = phi_4899_;
if _e413 {
let _e424 = (*ro_2)[1u];
let _e427 = inv_1[1u];
phi_4900_ = (-(_e424) * _e427);
} else {
phi_4900_ = 10000f;
}
let _e430 = phi_4900_;
if _e413 {
phi_4903_ = _e430;
} else {
let _e432 = (*ro_2)[1u];
let _e435 = inv_1[1u];
phi_4903_ = max(((_e411 - _e432) * _e435), 0f);
}
let _e439 = phi_4903_;
let _e440 = !(_e413);
phi_2441_ = _e440;
if _e440 {
let _e442 = (*ro_2)[1u];
phi_2441_ = (_e442 > _e411);
}
let _e445 = phi_2441_;
if _e445 {
let _e446 = (*rd_3);
param_38 = _e446;
let _e447 = sky_f((&param_38));
return _e447;
}
phi_2470_ = _e413;
if _e413 {
let _e449 = (*ro_2)[2u];
let _e451 = (*rd_3)[2u];
let _e454 = (*nowZ_1);
phi_2470_ = (((_e449 + (_e451 * _e422)) - _e454) > (12f * _e375));
}
let _e459 = phi_2470_;
phi_4961_ = _e411;
phi_4908_ = _e422;
if _e459 {
let _e462 = ((_e400 + (0.46f * _e376)) + _e377);
let _e464 = (*ro_2)[1u];
let _e467 = inv_1[1u];
phi_4961_ = _e462;
phi_4908_ = max(((_e462 - _e464) * _e467), 0f);
}
let _e471 = phi_4961_;
let _e473 = phi_4908_;
let _e474 = (*ro_2);
let _e475 = (*rd_3);
let _e480 = floor((_e474 + (_e475 * (_e473 + 0.001f))).xz);
id_3 = _e480;
let _e481 = (*rd_3);
let _e483 = sign(_e481.xz);
stp_1 = _e483;
let _e486 = (*ro_2);
let _e489 = _e350.xz;
tMax_1 = (((_e480 + max(_e483, vec2<f32>(0f, 0f))) - _e486.xz) * _e489);
tDel_1 = abs(_e489);
let _e492 = (*rd_3);
let _e494 = (*rd_3);
let _e496 = dot(_e492.xz, _e494.xz);
phi_4948_ = _e439;
phi_4944_ = vec3<f32>(0f, 0f, 0f);
phi_4930_ = 0f;
phi_4922_ = 0f;
phi_4915_ = 0f;
phi_4914_ = 1f;
phi_4913_ = 0f;
phi_4912_ = false;
phi_4910_ = 0i;
phi_5021_ = 0f;
phi_5000_ = vec3<f32>(0f, 0f, 0f);
phi_4978_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e498 = phi_4948_;
let _e500 = phi_4944_;
let _e502 = phi_4930_;
let _e504 = phi_4922_;
let _e506 = phi_4915_;
let _e508 = phi_4914_;
let _e510 = phi_4913_;
let _e512 = phi_4912_;
let _e514 = phi_4910_;
let _e516 = phi_5021_;
let _e518 = phi_5000_;
let _e520 = phi_4978_;
local_1 = _e512;
let _e532 = i32((46f - (30f * clamp((((_e386 + (0.7f * _e398)) + (0.6f * _e381)) + (0.5f * max(-(_e371), 0f))), 0f, 1f))));
phi_5036_ = _e510;
phi_5020_ = _e516;
phi_4999_ = _e518;
phi_4994_ = _e502;
phi_4991_ = _e500;
phi_4977_ = _e520;
phi_4972_ = _e506;
if (_e514 < _e532) {
if (_e473 > (130f * _e375)) {
phi_5036_ = _e510;
phi_5020_ = _e516;
phi_4999_ = _e518;
phi_4994_ = _e502;
phi_4991_ = _e500;
phi_4977_ = _e520;
phi_4972_ = _e506;
break;
}
let _e536 = id_3;
param_39 = _e536;
let _e537 = lampAt_f((&param_39));
d_6 = _e537;
let _e541 = clamp((f32((_e532 - _e514)) * 0.12f), 0f, 1f);
let _e543 = d_6.c;
let _e544 = (*ro_2);
let _e547 = d_6.tall;
let _e549 = vec3<f32>(1f, (1f / _e547), 1f);
let _e550 = ((_e543 - _e544) * _e549);
let _e551 = (*rd_3);
let _e552 = (_e551 * _e549);
let _e553 = dot(_e552, _e552);
let _e555 = (dot(_e550, _e552) / _e553);
let _e561 = sqrt(max((dot(_e550, _e550) - ((_e555 * _e555) * _e553)), 0f));
let _e564 = (*fogK_2);
let _e566 = exp((-(max(_e555, 0f)) * _e564));
let _e570 = given.uRes[1u];
let _e571 = ((_e555 * 1.2f) / _e570);
let _e572 = step(0f, _e555);
let _e577 = d_6.r;
let _e580 = d_6.r;
let _e582 = min(clamp(((0.012f + _e571) + select(0f, 0.04f, _e512)), 0.004f, (0.5f - _e577)), max(_e580, 0.02f));
let _e583 = d_6.r;
let _e585 = d_6.r;
let _e591 = d_6.r;
let _e594 = ((((smoothstep((_e583 + _e582), (_e585 - _e582), _e561) * _e572) * smoothstep(0.3f, 1.2f, _e555)) * step(0.02f, _e591)) * _e541);
phi_5072_ = _e504;
phi_5009_ = _e518;
phi_4995_ = _e502;
phi_4987_ = _e520;
phi_4973_ = _e506;
phi_4939_ = _e510;
if (_e594 > 0.004f) {
let _e597 = ((1f - _e510) * _e594);
let _e598 = (_e597 * _e508);
let _e599 = id_3;
let _e603 = vec3<f32>(_e599.x, _e599.y, select(0f, 1f, _e512));
if (_e506 <= 0f) {
phi_5073_ = _e504;
phi_5010_ = _e518;
phi_4996_ = _e502;
phi_4988_ = _e603;
phi_4974_ = _e598;
} else {
phi_5074_ = _e504;
phi_5011_ = _e518;
if (_e598 > _e504) {
phi_5074_ = _e598;
phi_5011_ = _e603;
}
let _e607 = phi_5074_;
let _e609 = phi_5011_;
phi_5073_ = _e607;
phi_5010_ = _e609;
phi_4996_ = (_e502 + _e598);
phi_4988_ = _e520;
phi_4974_ = _e506;
}
let _e612 = phi_5073_;
let _e614 = phi_5010_;
let _e616 = phi_4996_;
let _e618 = phi_4988_;
let _e620 = phi_4974_;
phi_5072_ = _e612;
phi_5009_ = _e614;
phi_4995_ = _e616;
phi_4987_ = _e618;
phi_4973_ = _e620;
phi_4939_ = (_e510 + _e597);
}
let _e623 = phi_5072_;
let _e625 = phi_5009_;
let _e627 = phi_4995_;
let _e629 = phi_4987_;
let _e631 = phi_4973_;
let _e633 = phi_4939_;
let _e635 = d_6.r;
let _e638 = clamp(((0.5f - _e561) / (0.5f - _e635)), 0f, 1f);
let _e639 = (_e638 * _e638);
let _e640 = (1f - _e633);
let _e642 = d_6.hue;
let _e645 = d_6.loud;
let _e646 = d_6.loud;
let _e650 = d_6.ring;
let _e659 = abs(_e355);
let _e666 = d_6.c[1u];
let _e667 = d_6.r;
let _e668 = d_6.tall;
let _e671 = (_e666 - ((_e667 * _e668) * 0.6f));
let _e672 = d_6.c;
let _e674 = (*ro_2);
let _e677 = (*rd_3);
let _e680 = (dot((_e672.xz - _e674.xz), _e677.xz) / _e496);
let _e681 = (*ro_2);
let _e682 = (*rd_3);
let _e684 = (_e681 + (_e682 * _e680));
q_2 = _e684;
let _e685 = _e684.xz;
let _e686 = d_6.c;
let _e691 = d_6.r;
let _e696 = ((0.2f * _e390) * (0.5f + (0.5f * clamp((1.6f * _e691), 0f, 1f))));
let _e699 = ((0.02f + _e696) + max(_e571, 0f));
param_40 = (length((_e685 - _e686.xz)) / (0.03f + _e699));
let _e702 = bump_f((&param_40));
let _e709 = q_2[1u];
let _e712 = q_2[1u];
let _e717 = d_6.r;
let _e722 = (((((((_e702 * min(1f, ((0.045f + (_e696 * 1.2f)) / _e699))) * step(0f, _e709)) * step(_e712, _e671)) * step(0.12f, _e671)) * step(0.02f, _e717)) * smoothstep(0.3f, 1.2f, _e680)) * _e541);
let _e728 = d_6.hue;
let _e729 = d_6.loud;
let _e733 = q_2[1u];
let _e739 = d_6.c;
let _e742 = gSun;
let _e750 = d_6.hue;
let _e751 = d_6.hue;
let _e766 = (_e640 * (mix(_e722, min(1f, (_e722 * 3f)), _e390) * (1f - _e386)));
let _e771 = ((_e500 + ((((((((_e642 * _e640) * (((_e645 * _e646) * 0.35f) + (0.4f * _e650))) * _e639) * _e639) * _e566) * _e508) * _e572) * (1f - max(_e288, _e659)))) + ((mix(_e300, (mix(((_e728 * (0.25f + (0.5f * _e729))) * (0.35f + ((0.65f * _e733) / max(_e671, 0.1f)))), ((_e750 * _e751) * mix((0.08f + (0.5f * clamp((0.5f + ((0.45f * dot((_e685 - _e739.xz), _e742.xz)) / max(_e699, 0.02f))), 0f, 1f))), 0.3f, (0.3f * _e288))), vec3(max(_e288, _e356))) * (1f - (0.85f * max(-(_e355), 0f)))), vec3(_e566)) * _e766) * _e508));
let _e775 = (_e633 + (_e766 * max(_e287, max(_e659, _e390))));
local_3 = _e771;
local_4 = _e627;
local_5 = _e623;
local_6 = _e631;
local_7 = _e625;
local_8 = _e629;
if (_e775 > 0.985f) {
phi_5036_ = _e775;
phi_5020_ = _e516;
phi_4999_ = _e625;
phi_4994_ = _e627;
phi_4991_ = _e771;
phi_4977_ = _e629;
phi_4972_ = _e631;
break;
}
let _e778 = tMax_1[0u];
let _e780 = tMax_1[1u];
if (min(_e778, _e780) > _e498) {
phi_3053_ = _e512;
if !(_e512) {
phi_3053_ = (_e430 > (70f * _e375));
}
let _e787 = phi_3053_;
if _e787 {
phi_5036_ = _e775;
phi_5020_ = _e516;
phi_4999_ = _e625;
phi_4994_ = _e627;
phi_4991_ = _e771;
phi_4977_ = _e629;
phi_4972_ = _e631;
break;
}
let _e788 = (*rd_3)[1u];
let _e789 = (1f + _e788);
let _e790 = (_e789 * _e789);
let _e791 = (1f - _e775);
let _e793 = (_e775 + (_e791 * _e361));
if (_e793 > 0.985f) {
phi_5036_ = _e793;
phi_5020_ = _e791;
phi_4999_ = _e625;
phi_4994_ = _e627;
phi_4991_ = _e771;
phi_4977_ = _e629;
phi_4972_ = _e631;
break;
}
let _e799 = (*ro_2)[1u];
(*ro_2)[1u] = -(_e799);
let _e801 = (*rd_3)[1u];
(*rd_3)[1u] = -(_e801);
let _e803 = (*rd_3)[1u];
phi_5080_ = (_e430 + min((_e471 / _e803), (6f / sqrt(_e496))));
phi_5066_ = (0.22f + ((0.6f * _e790) * _e790));
phi_5064_ = _e793;
phi_5062_ = true;
phi_5028_ = _e791;
continue;
}
let _e809 = tMax_1[0u];
let _e810 = tMax_1[1u];
if (_e809 < _e810) {
let _e813 = tDel_1[0u];
let _e814 = tMax_1[0u];
tMax_1[0u] = (_e814 + _e813);
let _e817 = stp_1[0u];
let _e819 = id_3[0u];
id_3[0u] = (_e819 + _e817);
} else {
let _e822 = tDel_1[1u];
let _e823 = tMax_1[1u];
tMax_1[1u] = (_e823 + _e822);
let _e826 = stp_1[1u];
let _e828 = id_3[1u];
id_3[1u] = (_e828 + _e826);
}
phi_5080_ = _e498;
phi_5066_ = _e508;
phi_5064_ = _e775;
phi_5062_ = _e512;
phi_5028_ = _e516;
continue;
} else {
break;
}
continuing {
let _e831 = phi_5080_;
let _e833 = phi_5066_;
let _e835 = phi_5064_;
let _e837 = phi_5062_;
let _e839 = phi_5028_;
phi_4948_ = _e831;
let _e1160 = local_3;
phi_4944_ = _e1160;
let _e1163 = local_4;
phi_4930_ = _e1163;
let _e1166 = local_5;
phi_4922_ = _e1166;
let _e1169 = local_6;
phi_4915_ = _e1169;
phi_4914_ = _e833;
phi_4913_ = _e835;
phi_4912_ = _e837;
phi_4910_ = (_e514 + 1i);
phi_5021_ = _e839;
let _e1177 = local_7;
phi_5000_ = _e1177;
let _e1180 = local_8;
phi_4978_ = _e1180;
}
}
let _e842 = phi_5036_;
let _e844 = phi_5020_;
let _e846 = phi_4999_;
let _e848 = phi_4994_;
let _e850 = phi_4991_;
let _e852 = phi_4977_;
let _e854 = phi_4972_;
phi_5013_ = _e850;
if (_e854 > 0f) {
param_41 = _e852;
param_42 = _e352;
param_43 = _e351;
let _e856 = (*fogK_2);
param_44 = _e856;
param_45 = _e300;
let _e857 = drawn_f((&param_41), (&param_42), (&param_43), (&param_44), (&param_45));
phi_5013_ = (_e850 + (_e857 * _e854));
}
let _e861 = phi_5013_;
phi_5039_ = _e861;
if (_e848 > 0f) {
param_46 = _e846;
param_47 = _e352;
param_48 = _e351;
let _e863 = (*fogK_2);
param_49 = _e863;
param_50 = _e300;
let _e864 = drawn_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
phi_5039_ = (_e861 + (_e864 * _e848));
}
let _e868 = phi_5039_;
let _e870 = local_1;
phi_5049_ = _e842;
phi_5037_ = _e844;
if ((_e413 && !(_e870)) && (_e844 <= 0f)) {
let _e875 = (1f - _e842);
phi_5049_ = (_e842 + (_e875 * _e361));
phi_5037_ = _e875;
}
let _e879 = phi_5049_;
let _e881 = phi_5037_;
phi_5054_ = _e868;
if (_e881 > 0f) {
let _e884 = (_e352 + (_e351 * _e430));
qg = _e884;
let _e885 = _e884.xz;
param_51 = floor(_e885);
let _e887 = lampAt_f((&param_51));
d_7 = _e887;
let _e889 = (*fogK_2);
let _e891 = exp((-(_e430) * _e889));
let _e893 = d_7.c;
let _e894 = (_e893 - _e884);
lv_1 = _e894;
let _e895 = dot(_e894, _e894);
let _e897 = d_7.loud;
let _e899 = d_7.r;
let _e901 = d_7.r;
let _e905 = lv_1[1u];
param_52 = (length((fract(_e885) - vec2<f32>(0.5f, 0.5f))) * 2f);
let _e915 = bump_f((&param_52));
let _e918 = d_7.hue;
let _e928 = _e894.xz;
let _e929 = dot(_e928, _e928);
let _e932 = d_7.r;
let _e937 = d_7.r;
let _e943 = d_7.c[1u];
let _e944 = d_7.r;
let _e946 = d_7.tall;
phi_5041_ = (((exp(((_e929 * -5f) / (_e932 + 0.1f))) * 0.45f) * clamp((_e937 * 4f), 0f, 1f)) / (1f + max((_e943 - (_e944 * _e946)), 0f)));
phi_5040_ = 1i;
loop {
let _e953 = phi_5041_;
let _e955 = phi_5040_;
local_2 = _e953;
if (_e955 < 4i) {
if (_e361 <= 0f) {
break;
}
let _e958 = gSun;
let _e963 = gSun;
param_53 = floor((_e884 + ((_e958 * ((f32(_e955) * 1.15f) - 0.4f)) / vec3(length(_e963.xz)))).xz);
let _e971 = lampAt_f((&param_53));
e = _e971;
let _e973 = e.c;
let _e974 = (_e973 - _e884);
le = _e974;
let _e975 = gSun;
let _e976 = dot(_e974, _e975);
let _e977 = _e974.xz;
let _e978 = gSun;
let _e984 = le[1u];
let _e986 = gSun[1u];
let _e990 = e.tall;
let _e997 = e.r;
let _e999 = e.r;
let _e1003 = e.r;
let _e1009 = gSun;
let _e1012 = gSun;
let _e1014 = gSun;
let _e1017 = (dot(_e977, _e1009.xz) / dot(_e1012.xz, _e1014.xz));
let _e1018 = gSun;
let _e1027 = gSun[1u];
let _e1031 = e.c[1u];
let _e1034 = e.r;
local_9 = max(max(_e953, (((smoothstep((_e997 + 0.12f), (_e999 - 0.08f), length(vec2<f32>(length((_e977 - (_e978.xz * _e976))), ((_e984 - (_e986 * _e976)) / max((_e990 * 0.8f), 0.6f))))) * 0.6f) * step(0.02f, _e1003)) * max(_e355, 0.35f))), ((((((smoothstep((0.1f + (0.2f * _e390)), 0f, length((_e977 - (_e1018.xz * _e1017)))) * 0.4f) * step((_e1027 * _e1017), _e1031)) * step(0.02f, _e1034)) * (1f - _e386)) * max(_e355, 0.2f)) * step(0f, _e1017)));
continue;
} else {
break;
}
continuing {
let _e1214 = local_9;
phi_5041_ = _e1214;
phi_5040_ = (_e955 + 1i);
}
}
let _e1046 = qg[0u];
let _e1048 = qg[2u];
let _e1051 = floor(((96f * _e375) + 0.5f));
let _e1056 = vec2<f32>(_e1046, (_e1048 - (floor((_e1048 / _e1051)) * _e1051)));
let _e1059 = given.uKind[0i];
let _e1063 = vec3(_e288);
param_54 = ((_e1056 * vec2<f32>(0.6f, 0.9f)) / vec2(_e375));
let _e1068 = noise_f((&param_54));
param_55 = (_e1056 * 6f);
let _e1072 = noise_f((&param_55));
let _e1079 = (mix((((_e1059 * _e1059) * 0.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3<f32>(0.9f, 0.9f, 0.91f), _e1063) * (((0.9f + (0.2f * _e1068)) + ((0.1f * (_e1072 - 0.5f)) * _e891)) * mix(0.7f, 0.92f, _e288)));
let _e1082 = given.uKind[1i];
let _e1088 = local_2;
phi_5054_ = ((_e868 + (((((_e918 * _e881) * ((((((_e897 * _e899) * _e901) * 2f) * _e905) / ((_e895 * sqrt(_e895)) + 0.02f)) * _e915)) * _e891) * (1f - _e288)) * (1f - abs(_e355)))) + (mix(_e300, mix(_e1079, (_e1079 * mix(vec3<f32>(0.25f, 0.25f, 0.25f), (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1082 * 0.5f)), _e1063)), vec3((_e1088 * 1.2f))), vec3(_e891)) * (_e881 * _e361)));
}
let _e1098 = phi_5054_;
phi_5055_ = _e1098;
if _e290 {
if _e413 {
let _e1100 = first[1u];
let _e1101 = (1f + _e1100);
let _e1102 = (_e1101 * _e1101);
let _e1104 = first[0u];
let _e1105 = first[0u];
let _e1108 = given.uTime;
let _e1111 = first[1u];
param_56 = vec2<f32>(((_e1105 * 8f) + (_e1108 * 0.05f)), ((1.3f / max(-(_e1111), 0.02f)) + (_e1108 * 0.4f)));
let _e1118 = noise_f((&param_56));
let _e1122 = first[1u];
let _e1125 = first[2u];
gDisc = 0f;
param_57 = vec3<f32>((_e1104 + (0.02f * (_e1118 - 0.5f))), -(_e1122), _e1125);
let _e1127 = sky_f((&param_57));
let _e1134 = (*fogK_2);
phi_5052_ = mix(_e300, ((_e1127 * (0.22f + ((0.6f * _e1102) * _e1102))) * 0.92f), vec3(exp(((-(_e430) * _e1134) * 0.7f))));
} else {
param_58 = _e351;
let _e1140 = sky_f((&param_58));
phi_5052_ = _e1140;
}
let _e1142 = phi_5052_;
phi_5055_ = (_e1098 + (_e1142 * (1f - _e879)));
}
let _e1147 = phi_5055_;
return _e1147;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e244 = (*a);
let _e245 = cos(_e244);
let _e246 = (*a);
let _e247 = sin(_e246);
return mat2x2<f32>(vec2<f32>(_e245, -(_e247)), vec2<f32>(_e247, _e245));
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var param_59: f32;
var rd_4: vec3<f32>;
var param_60: f32;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec3<f32>;
var phi_5085_: f32;
var phi_5103_: f32;
var phi_5094_: f32;
var phi_5090_: f32;
var phi_5089_: f32;
var phi_5106_: f32;
var phi_5091_: i32;
var phi_3999_: bool;
var phi_5098_: vec3<f32>;
var phi_5096_: vec3<f32>;
var local_10: f32;
var local_11: f32;
var phi_5109_: vec3<f32>;
var phi_5107_: f32;
var local_12: f32;
let _e261 = given.uVar;
gDisc = (1f - _e261);
gSun = normalize(vec3<f32>(-0.72f, 0.46f, mix(0.1f, 0.5f, _e261)));
let _e266 = step(0.5f, _e261);
let _e269 = given.uTime;
let _e273 = (1f - _e266);
let _e275 = (mix(7f, 5.2f, _e266) + ((0.5f * sin((_e269 * 0.13f))) * _e273));
let _e277 = given.uLoop;
let _e278 = (_e277 * 96f);
let _e282 = mix(15f, 11.25f, _e266);
ro_3 = vec3<f32>((4f * sin((_e269 * 0.07f))), _e275, (_e278 - _e282));
let _e285 = mix(-0.26f, 0f, _e266);
let _e293 = (mix(0.04f, 0.1f, _e266) * sin((_e269 * 0.083f)));
let _e296 = given.uOwn[0i];
let _e300 = given.uOwn[1i];
let _e305 = given.uOwn[2i];
let _e310 = given.uOwn[3i];
let _e315 = given.uOwn[4i];
let _e316 = abs(_e315);
let _e320 = given.uOwn[5i];
let _e321 = abs(_e320);
let _e325 = given.uOwn[6i];
let _e330 = given.uOwn[7i];
let _e333 = ((((((((abs(_e296) + abs(_e300)) + abs(_e305)) + abs(_e310)) + _e316) + _e321) + abs(_e325)) + abs(_e330)) > 0f);
phi_5103_ = _e278;
phi_5094_ = 5.2f;
phi_5090_ = _e285;
phi_5089_ = _e293;
if _e333 {
let _e334 = max(_e330, 0f);
let _e336 = max(-(_e330), 0f);
let _e340 = exp2((_e296 * select(1.5f, 0.6f, (_e296 > 0f))));
let _e341 = mix(1f, _e340, 0.6f);
let _e345 = (_e277 * floor(((96f * _e340) + 0.5f)));
let _e362 = ((0.95f + (_e341 * (((3.4f * max(_e305, 0f)) + (3.3f * max(_e310, 0f))) + (0.85f * max(-(_e310), 0f))))) + (2.6f * max(_e300, 0f)));
let _e364 = (1f - _e336);
let _e367 = ((mix(mix(5.2f, 8.5f, _e334), 2.6f, _e336) * _e341) + (((0.55f * _e362) * _e364) * _e266));
let _e371 = ro_3[0u];
ro_3[0u] = (_e371 * (mix(1f, 0.5f, _e336) * _e341));
if (_e266 > 0.5f) {
phi_5085_ = _e367;
} else {
phi_5085_ = ((mix(mix(_e275, 17f, _e334), 1.7f, _e336) * _e341) + ((0.35f * _e362) * _e364));
}
let _e381 = phi_5085_;
ro_3[1u] = _e381;
ro_3[2u] = (_e345 - ((_e282 * _e340) * mix(mix(1f, 0.75f, _e334), 0.8f, _e336)));
phi_5103_ = _e345;
phi_5094_ = _e367;
phi_5090_ = (_e285 + (_e273 * ((-0.5f * _e334) + (0.2f * _e336))));
phi_5089_ = (_e293 * (1f - (0.6f * max(_e316, _e321))));
}
let _e399 = phi_5103_;
let _e401 = phi_5094_;
let _e403 = phi_5090_;
let _e405 = phi_5089_;
param_59 = _e405;
let _e406 = rot_f((&param_59));
let _e407 = (*p_3);
(*p_3) = (_e406 * _e407);
let _e410 = (*p_3)[0u];
let _e412 = (*p_3)[1u];
rd_4 = normalize(vec3<f32>(_e410, _e412, mix(0.85f, 0.62f, _e266)));
param_60 = _e403;
let _e416 = rot_f((&param_60));
let _e417 = rd_4;
let _e419 = (_e416 * _e417.yz);
rd_4[1u] = _e419.x;
rd_4[2u] = _e419.y;
param_61 = (0.07f * sin(((_e269 * 0.05f) + 1f)));
let _e424 = rot_f((&param_61));
let _e425 = rd_4;
let _e427 = (_e424 * _e425.xz);
rd_4[0u] = _e427.x;
rd_4[2u] = _e427.y;
phi_5106_ = 0f;
phi_5091_ = 0i;
loop {
let _e432 = phi_5106_;
let _e434 = phi_5091_;
local_10 = _e432;
local_11 = _e432;
if (_e434 < 16i) {
let _e438 = given.uBands[_e434];
local_12 = max(_e432, _e438);
continue;
} else {
break;
}
continuing {
let _e580 = local_12;
phi_5106_ = _e580;
phi_5091_ = (_e434 + 1i);
}
}
let _e441 = ro_3;
let _e442 = rd_4;
let _e443 = (_e266 > 0.5f);
phi_3999_ = _e443;
if _e443 {
let _e444 = rd_4[1u];
phi_3999_ = (_e444 > 0f);
}
let _e447 = phi_3999_;
phi_5098_ = _e442;
phi_5096_ = _e441;
if _e447 {
let _e449 = ro_3[0u];
let _e453 = ro_3[1u];
let _e456 = ro_3[2u];
let _e458 = rd_4[0u];
let _e460 = rd_4[1u];
let _e462 = rd_4[2u];
phi_5098_ = vec3<f32>(-(_e458), -(_e460), _e462);
phi_5096_ = vec3<f32>(-(_e449), ((2f * _e401) - _e453), _e456);
}
let _e465 = phi_5098_;
let _e467 = phi_5096_;
if _e333 {
param_62 = _e467;
param_63 = _e465;
param_64 = ((0.024f / exp2((_e296 * select(1.5f, 0.6f, (_e296 > 0f))))) * ((1f - (0.3f * max(_e315, 0f))) - (0.5f * max(-(_e320), 0f))));
param_65 = _e399;
let _e482 = local_10;
param_66 = _e482;
let _e483 = field_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
phi_5109_ = _e483;
} else {
param_67 = _e467;
param_68 = _e465;
param_69 = 0.024f;
param_70 = _e399;
let _e485 = local_11;
param_71 = _e485;
let _e486 = plain_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
phi_5109_ = _e486;
}
let _e488 = phi_5109_;
let _e491 = given.uKind[0i];
let _e493 = given.uDrone;
let _e497 = given.uKind[1i];
let _e499 = given.uPad;
let _e504 = given.uKind[2i];
let _e506 = given.uTexture;
let _e511 = given.uKind[3i];
let _e513 = given.uPhrase;
let _e518 = given.uKind[4i];
let _e520 = given.uHits;
let _e529 = ((((((_e491 * _e493) + (_e497 * _e499)) + (_e504 * _e506)) + (_e511 * _e513)) + (_e518 * _e520)) / vec3((((((0.4f + _e493) + _e499) + _e506) + _e513) + _e520)));
let _e534 = rd_4[1u];
let _e535 = abs(_e534);
let _e536 = rd_4[0u];
let _e539 = (_e536 * _e536);
let _e544 = given.uLevel;
let _e545 = (0.8f * _e544);
let _e554 = ((exp(((_e535 * -40f) - (_e539 * 5f))) * (0.15f + _e545)) + (exp(((_e535 * -220f) - (_e539 * 2f))) * (0.3f + _e545)));
phi_5107_ = _e554;
if _e333 {
phi_5107_ = (_e554 * (((1f - max(_e315, 0f)) * clamp((1f - (1.3f * max(-(_e315), 0f))), 0f, 1f)) * (1f - (0.6f * max(_e320, 0f)))));
}
let _e569 = phi_5107_;
param_72 = (_e488 + (max(mix(vec3(dot(_e529, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e529, vec3<f32>(1.6f, 1.6f, 1.6f)), vec3<f32>(0f, 0f, 0f)) * _e569));
let _e572 = shown_f((&param_72));
return _e572;
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_73: f32;
var phi_5110_: f32;
let _e247 = given.uStand[0u];
param_73 = _e247;
let _e248 = rot_f((&param_73));
let _e249 = (*p_4);
(*p_4) = (_e248 * _e249);
let _e253 = given.uBend[0u];
if (_e253 > 1.5f) {
let _e255 = (6.2831855f / _e253);
let _e256 = (*p_4);
let _e257 = length(_e256);
if (_e257 > 0.00001f) {
let _e260 = (*p_4)[1u];
let _e262 = (*p_4)[0u];
phi_5110_ = atan2(_e260, _e262);
} else {
phi_5110_ = 0f;
}
let _e265 = phi_5110_;
let _e272 = abs(((_e265 - (floor((_e265 / _e255)) * _e255)) - (3.1415927f / _e253)));
(*p_4) = (vec2<f32>(cos(_e272), sin(_e272)) * _e257);
}
let _e279 = given.uBend[1u];
let _e281 = (*p_4);
let _e282 = (*p_4);
let _e287 = (*p_4);
(*p_4) = (_e287 * max(0.2f, (1f + ((0.55f * _e279) * dot(_e281, _e282)))));
let _e291 = given.uBend[2u];
let _e294 = (*p_4)[1u];
let _e297 = given.uTime;
let _e301 = (*p_4)[1u];
let _e309 = (*p_4)[0u];
let _e314 = (*p_4)[0u];
let _e323 = (*p_4);
(*p_4) = (_e323 + (vec2<f32>((sin(((_e294 * 9f) + (_e297 * 0.53f))) + (0.6f * sin(((_e301 * 21f) - (_e297 * 0.71f))))), (sin(((_e309 * 8f) - (_e297 * 0.47f))) + (0.6f * sin(((_e314 * 19f) + (_e297 * 0.67f)))))) * (0.02f * _e291)));
let _e325 = (*p_4);
let _e328 = given.uStand[3u];
let _e332 = given.uStand;
return ((_e325 / vec2(_e328)) + _e332.yz);
}
fn main_1() {
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec3<f32>;
var param_77: vec2<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec2<f32>;
var phi_4854_: vec2<f32>;
var phi_4855_: vec3<f32>;
let _e252 = gl_FragCoord_1[0u];
let _e255 = given.uRes[1u];
let _e257 = gl_FragCoord_1[1u];
let _e259 = gl_FragCoord_1;
let _e264 = vec4<f32>(_e252, (_e255 - _e257), _e259.z, _e259.w).xy;
let _e266 = given.uRes;
let _e270 = ((_e264 - (_e266 * 0.5f)) / vec2(_e255));
let _e272 = given.uSize;
let _e275 = (_e270 / vec2((0.5f + _e272)));
let _e277 = given.uWorld;
let _e278 = (_e277 > 0.5f);
phi_4854_ = _e275;
if _e278 {
param_74 = _e275;
let _e279 = worldStand_f((&param_74));
phi_4854_ = _e279;
}
let _e281 = phi_4854_;
param_75 = _e281;
let _e282 = render_f((&param_75));
let _e283 = max(_e282, vec3<f32>(0f, 0f, 0f));
phi_4855_ = _e283;
if _e278 {
param_76 = _e283;
param_77 = _e270;
let _e284 = worldColour_f((&param_76), (&param_77));
phi_4855_ = _e284;
}
let _e286 = phi_4855_;
param_78 = _e286;
let _e288 = given.uHue;
param_79 = _e288;
let _e289 = hueShift_f((&param_78), (&param_79));
param_80 = _e289;
let _e290 = grade_f((&param_80));
let _e292 = given.uTime;
param_81 = (_e264 + vec2((fract(_e292) * 91.7f)));
let _e297 = hash21_f((&param_81));
let _e302 = clamp((_e290 + vec3(((_e297 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e302.x, _e302.y, _e302.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
