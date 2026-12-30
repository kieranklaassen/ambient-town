struct Lamp {
c: vec3<f32>,
r: f32,
hue: vec3<f32>,
light: vec3<f32>,
loud: f32,
h: f32,
kept: f32,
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
var<private> gMid: vec3<f32>;
var<private> gSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e210 = (*p);
(*p) = fract((_e210 * vec2<f32>(105.354f, 406.228f)));
let _e213 = (*p);
let _e214 = (*p);
let _e217 = (*p);
(*p) = (_e217 + vec2(dot(_e213, (_e214 + vec2<f32>(47.04f, 47.04f)))));
let _e221 = (*p)[0u];
let _e223 = (*p)[1u];
return fract((_e221 * _e223));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e210 = (*c);
let _e218 = (*c)[2u];
let _e222 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e210.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e222)) * _e218);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e212 = (*c_1);
let _e217 = (*c_1);
let _e223 = (*c_1)[2u];
let _e225 = (*c_1)[1u];
let _e228 = mix(vec4<f32>(_e212.z, _e212.y, -1f, 0.6666667f), vec4<f32>(_e217.y, _e217.z, 0f, -0.33333334f), vec4(step(_e223, _e225)));
q = _e228;
let _e231 = (*c_1)[0u];
let _e236 = (*c_1)[0u];
let _e241 = q[0u];
let _e242 = (*c_1)[0u];
r = mix(vec4<f32>(_e228.x, _e228.y, _e228.w, _e231), vec4<f32>(_e236, _e228.y, _e228.z, _e228.x), vec4(step(_e241, _e242)));
let _e247 = r[0u];
let _e249 = r[3u];
let _e251 = r[1u];
let _e253 = (_e247 - min(_e249, _e251));
let _e255 = r[2u];
let _e256 = r[3u];
let _e257 = r[1u];
let _e264 = r[0u];
let _e267 = r[0u];
return vec3<f32>(abs((_e255 + ((_e256 - _e257) / ((6f * _e253) + 0.000001f)))), (_e253 / (_e264 + 0.000001f)), _e267);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3373_: bool;
let _e214 = given.uCalm;
let _e215 = (_e214 <= 0f);
phi_3373_ = _e215;
if _e215 {
let _e217 = given.uPull;
phi_3373_ = (_e217 <= 0f);
}
let _e220 = phi_3373_;
if _e220 {
let _e221 = (*c_2);
return _e221;
}
let _e222 = (*c_2);
param = _e222;
let _e223 = gradeToHsv_f((&param));
h = _e223;
let _e225 = given.uArcMid;
let _e227 = given.uArcWide;
let _e229 = h[0u];
let _e237 = h[1u];
let _e240 = h[2u];
param_1 = vec3<f32>(fract((_e225 + (_e227 * sin((6.2831855f * (_e229 - 0.32f)))))), (_e237 * 0.9f), _e240);
let _e242 = gradeToRgb_f((&param_1));
let _e243 = (*c_2);
let _e245 = given.uPull;
(*c_2) = mix(_e243, _e242, vec3(_e245));
let _e248 = (*c_2);
let _e250 = (*c_2);
(*c_2) = mix(_e250, vec3(dot(_e248, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e214));
let _e254 = min(_e214, 0.5f);
let _e255 = (*c_2);
return ((_e255 * (1f - (0.2f * _e254))) + vec3((0.024f * _e254)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e211 = (*turn);
let _e212 = (_e211 * 6.2831855f);
let _e213 = cos(_e212);
let _e214 = (*c_3);
let _e216 = (*c_3);
let _e221 = (*c_3);
return (((_e214 * _e213) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e216) * sin(_e212))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e221)) * (1f - _e213)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e210 = (*c_4);
return dot(_e210, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_3622_: f32;
var phi_3623_: vec3<f32>;
var phi_3624_: f32;
let _e214 = (*c_5);
let _e218 = given.uTouch[0u];
(*c_5) = (min(_e214, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e218)));
let _e222 = (*c_5);
let _e225 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e222, vec3((1f + (select(1.1f, 0.7f, (_e225 < 0f)) * _e225)))), vec3<f32>(0f, 0f, 0f));
let _e233 = (*c_5);
param_2 = _e233;
let _e234 = worldLight_f((&param_2));
let _e237 = given.uTouch[3u];
phi_3622_ = _e234;
if (_e237 > 0f) {
let _e239 = (*c_5);
(*c_5) = max((_e239 + vec3((_e237 * (1f - (2f * min(_e234, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e247 = (*c_5);
param_3 = _e247;
let _e248 = worldLight_f((&param_3));
phi_3622_ = _e248;
}
let _e250 = phi_3622_;
let _e252 = given.uToned;
if (_e252 > 0f) {
let _e254 = clamp(_e250, 0f, 1f);
if (_e254 < 0.5f) {
let _e258 = given.uTones[0i];
let _e261 = given.uTones[1i];
phi_3623_ = mix(_e258, _e261, vec3(smoothstep(0f, 0.5f, _e254)));
} else {
let _e267 = given.uTones[1i];
let _e270 = given.uTones[2i];
phi_3623_ = mix(_e267, _e270, vec3(smoothstep(0.5f, 1f, _e254)));
}
let _e275 = phi_3623_;
let _e276 = (*c_5);
(*c_5) = mix(_e276, _e275, vec3(_e252));
}
let _e279 = (*c_5);
param_4 = _e279;
let _e280 = worldLight_f((&param_4));
let _e282 = (*c_5);
let _e285 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e280), _e282, vec3((1f + (select(1.2f, 1f, (_e285 < 0f)) * _e285)))), vec3<f32>(0f, 0f, 0f));
let _e295 = given.uMist[3u];
if (_e295 > 0f) {
let _e298 = (*p_1)[1u];
let _e300 = clamp((0.5f + _e298), 0f, 1f);
let _e302 = given.uMistFrom;
if (_e302 < 0f) {
phi_3624_ = mix(1f, (1f - _e300), -(_e302));
} else {
phi_3624_ = mix(1f, _e300, _e302);
}
let _e309 = phi_3624_;
let _e310 = (*c_5);
let _e312 = given.uMist;
(*c_5) = mix(_e310, _e312.xyz, vec3(clamp((_e295 * mix(1f, (1.4f * _e309), abs(_e302))), 0f, 1f)));
}
let _e321 = (*c_5);
let _e323 = given.uEdge;
let _e324 = (*p_1);
return (_e321 * (1f - (_e323 * smoothstep(0.3f, 1.05f, length((_e324 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tone_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e210 = (*c_6);
(*c_6) = max(_e210, vec3<f32>(0f, 0f, 0f));
let _e213 = (*c_6)[0u];
let _e215 = (*c_6)[1u];
let _e217 = (*c_6)[2u];
let _e219 = max(_e213, max(_e215, _e217));
let _e222 = (1f + _e219);
let _e224 = (*c_6);
(*c_6) = (_e224 * ((1f + (_e219 * 0.1f)) / _e222));
let _e226 = (*c_6);
(*c_6) = mix(_e226, vec3((_e219 / _e222)), vec3(clamp(((_e219 * 0.12f) - 0.1f), 0f, 1f)));
let _e234 = (*c_6);
return pow(_e234, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn shown_f(col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
var phi_3618_: vec3<f32>;
let _e211 = (*col);
param_5 = (_e211 * 1.2f);
let _e213 = tone_f((&param_5));
let _e216 = given.uOwn[4i];
let _e220 = given.uOwn[5i];
let _e224 = clamp(max(max(_e216, 0f), (0.8f * max(_e220, 0f))), 0f, 1f);
if (_e224 > 0f) {
let _e226 = (*col);
phi_3618_ = mix(_e213, pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e226, vec3<f32>(0f, 0f, 0f)) * -1.75f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f)), vec3(_e224));
} else {
phi_3618_ = _e213;
}
let _e235 = phi_3618_;
return _e235;
}
fn lay_f(L: ptr<function, vec4<f32>>, r_1: ptr<function, f32>, dd: ptr<function, f32>, t: ptr<function, f32>, col_1: ptr<function, vec3<f32>>, alpha: ptr<function, f32>) {
let _e215 = (*t);
let _e219 = (*t);
let _e221 = (exp((_e215 * -0.17f)) * step(0.05f, _e219));
let _e222 = (*t);
let _e226 = given.uRes[1u];
let _e229 = (*t);
let _e233 = (*t);
let _e237 = ((0.006f + ((_e222 * 1.2f) / _e226)) + ((0.012f * abs((_e229 - 5f))) / (1f + (0.4f * _e233))));
let _e238 = (*r_1);
let _e240 = (*r_1);
let _e244 = (*dd);
let _e246 = (*r_1);
let _e248 = (*r_1);
let _e253 = (smoothstep((_e238 + _e237), (max((_e240 - _e237), 0f) - 0.0001f), _e244) * min(1f, (((2f * _e246) * _e248) / (_e237 * _e237))));
let _e254 = (*dd);
let _e255 = (*r_1);
let _e259 = clamp((1f - (_e254 / (_e255 + _e237))), 0f, 1f);
let _e260 = (*alpha);
let _e263 = (*L);
let _e272 = (*col_1);
(*col_1) = (_e272 + ((((_e263.xyz * ((1f - _e260) * _e253)) * (0.5f + ((1.6f * _e259) * _e259))) * _e221) * 1.5f));
let _e274 = (*alpha);
let _e278 = (*t);
let _e281 = (*alpha);
(*alpha) = (_e281 + ((((1f - _e274) * _e253) * 0.9f) * step(0.05f, _e278)));
let _e283 = (*dd);
let _e284 = (*r_1);
let _e286 = (*r_1);
let _e291 = clamp((1f - ((_e283 - _e284) / (0.02f + (1.6f * _e286)))), 0f, 1f);
let _e292 = (*alpha);
let _e294 = (*L);
let _e302 = (*col_1);
(*col_1) = (_e302 + ((((((_e294.xyz * (1f - _e292)) * _e291) * _e291) * _e291) * 0.3f) * _e221));
return;
}
fn rodDist_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, t_1: ptr<function, f32>) -> f32 {
let _e214 = (*b);
let _e215 = (*a);
let _e216 = (_e214 - _e215);
let _e217 = (*ro);
let _e218 = (*a);
let _e219 = (_e217 - _e218);
let _e221 = (*rd);
let _e222 = dot(_e216, _e221);
let _e224 = (*rd);
let _e233 = (*a);
let _e235 = (_e233 + (_e216 * clamp(((dot(_e216, _e219) - (dot(_e224, _e219) * _e222)) / max((dot(_e216, _e216) - (_e222 * _e222)), 0.00001f)), 0f, 1f)));
let _e236 = (*ro);
let _e238 = (*rd);
(*t_1) = dot((_e235 - _e236), _e238);
let _e240 = (*ro);
let _e241 = (*rd);
let _e242 = (*t_1);
return length(((_e240 + (_e241 * _e242)) - _e235));
}
fn wave_f(x: ptr<function, f32>) -> f32 {
let _e210 = (*x);
(*x) = (abs((fract(_e210) - 0.5f)) * 2f);
let _e215 = (*x);
let _e216 = (*x);
let _e218 = (*x);
return ((_e215 * _e216) * (3f - (2f * _e218)));
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e210 = (*p_2);
(*p_2) = fract((_e210 * 0.1031f));
let _e213 = (*p_2);
let _e214 = (*p_2);
let _e218 = (*p_2);
(*p_2) = (_e218 + vec3(dot(_e213, (_e214.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e222 = (*p_2)[0u];
let _e224 = (*p_2)[1u];
let _e227 = (*p_2)[2u];
return fract(((_e222 + _e224) * _e227));
}
fn bump_f(x_1: ptr<function, f32>) -> f32 {
let _e210 = (*x_1);
let _e211 = (*x_1);
(*x_1) = clamp((1f - (_e210 * _e211)), 0f, 1f);
let _e215 = (*x_1);
let _e216 = (*x_1);
return (_e215 * _e216);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_224_: bool;
var phi_231_: bool;
var phi_238_: bool;
let _e211 = (*uv)[0u];
let _e212 = (_e211 < 0f);
phi_224_ = _e212;
if !(_e212) {
let _e214 = (*uv)[0u];
phi_224_ = (_e214 > 1f);
}
let _e217 = phi_224_;
phi_231_ = _e217;
if !(_e217) {
let _e220 = (*uv)[1u];
phi_231_ = (_e220 < 0f);
}
let _e223 = phi_231_;
phi_238_ = _e223;
if !(_e223) {
let _e226 = (*uv)[1u];
phi_238_ = (_e226 > 1f);
}
let _e229 = phi_238_;
if _e229 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e230 = (*uv);
let _e231 = textureSample(uMapT, uMapS, _e230);
return _e231;
}
fn lampAt_f(id: ptr<function, vec3<f32>>) -> vec4<f32> {
var w: vec3<f32>;
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_6: vec2<f32>;
var param_7: f32;
var light: vec3<f32>;
var k: vec3<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
let _e224 = (*id);
let _e225 = (_e224 + vec3<f32>(0.5f, 0.5f, 0.5f));
let _e229 = (_e225 - (floor((_e225 / vec3<f32>(32f, 8f, 48f))) * vec3<f32>(32f, 8f, 48f)));
w = _e229;
let _e231 = w[1u];
let _e232 = (_e231 - 4f);
let _e235 = (1f + ((0.35f * _e232) * _e232));
let _e238 = w[2u];
let _e244 = w[0u];
let _e248 = vec2<f32>(fract(((_e238 * 0.020833334f) - (_e232 * 0.03f))), abs(((_e244 * 0.0625f) - 1f)));
uv_1 = _e248;
param_6 = _e248;
let _e249 = piece_f((&param_6));
m = _e249;
let _e251 = m[3u];
let _e253 = given.uEnergy;
let _e262 = m[3u];
let _e265 = (_e249.xyz / vec3(max(_e262, 0.001f)));
let _e271 = uv_1[0u];
let _e273 = given.uLoop;
let _e277 = (fract(((_e271 - _e273) + 0.5f)) - 0.5f);
param_7 = (_e277 * 16.8f);
let _e280 = bump_f((&param_7));
light = ((max(mix(vec3(dot(_e265, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e265, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f)) * (clamp((_e251 * (0.6f + (0.6f * _e253))), 0f, 1f) * (0.3f + (0.7f / _e235)))) * (0.75f + (1.3f * _e280)));
k = (_e229 * vec3<f32>(0.03125f, 0.125f, 0.020833334f));
let _e287 = k[0u];
let _e289 = k[2u];
let _e293 = given.uTime;
param_8 = ((_e287 + (_e289 * 2f)) - (_e293 * 0.09f));
let _e296 = wave_f((&param_8));
let _e297 = k[0u];
let _e300 = k[1u];
let _e302 = k[2u];
param_9 = ((((_e297 * 3f) + _e300) - (_e302 * 3f)) - (_e293 * 0.2f));
let _e307 = wave_f((&param_9));
let _e308 = (_e296 * _e296);
let _e309 = (_e307 * _e307);
let _e312 = given.uKind[0i];
let _e314 = given.uLow;
let _e321 = given.uKind[1i];
let _e324 = given.uKind[2i];
let _e325 = k[2u];
param_10 = (_e325 + 0.3f);
let _e327 = wave_f((&param_10));
let _e331 = given.uMid;
let _e338 = light;
light = (_e338 + (((((_e312 * _e314) * _e308) * _e308) * 0.3f) + (((((mix(_e321, _e324, vec3(_e327)) * _e331) * _e309) * _e309) * _e309) * 0.3f)));
param_11 = _e229;
let _e340 = hash31_f((&param_11));
param_12 = ((_e293 * (0.3f + (0.5f * _e340))) + (_e340 * 9f));
let _e346 = wave_f((&param_12));
let _e347 = (_e346 * _e346);
let _e348 = (_e347 * _e347);
let _e350 = given.uHigh;
let _e359 = light;
light = (_e359 + (((((vec3<f32>(1f, 0.9f, 0.75f) * _e350) * _e348) * _e348) * step(0.75f, fract((_e340 * 7.3f)))) * 1.6f));
let _e362 = given.uHits;
if (_e362 > 0.01f) {
let _e364 = gMid;
let _e367 = (length((_e225 - _e364)) - 0.5f);
param_13 = ((_e367 - ((1f - _e362) * 12f)) * 1.3f);
let _e372 = bump_f((&param_13));
let _e375 = given.uCue;
param_14 = ((_e367 - ((1f - _e375) * 17f)) * 0.9f);
let _e381 = bump_f((&param_14));
let _e386 = given.uKind[4i];
let _e394 = light;
light = (_e394 + ((mix(max(mix(vec3(dot(_e386, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e386, vec3<f32>(1.8f, 1.8f, 1.8f)), vec3<f32>(0f, 0f, 0f)), vec3<f32>(1f, 0.9f, 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f)) * ((_e362 * _e372) + ((0.7f * _e375) * _e381))) * 1.6f));
}
let _e396 = light;
let _e397 = (_e396 + vec3<f32>(0.012f, 0.018f, 0.03f));
light = _e397;
let _e399 = light[0u];
let _e401 = light[1u];
let _e403 = light[2u];
return vec4<f32>(_e397.x, _e397.y, _e397.z, (0.014f + (0.09f * sqrt(clamp((max(_e399, max(_e401, _e403)) * 0.8f), 0f, 1f)))));
}
fn rods_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var id_1: vec3<f32>;
var stp: vec3<f32>;
var tMax: vec3<f32>;
var tDel: vec3<f32>;
var L_1: vec4<f32>;
var param_15: vec3<f32>;
var k_1: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: f32;
var param_22: vec4<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec3<f32>;
var param_27: f32;
var phi_3563_: f32;
var phi_3562_: vec3<f32>;
var phi_3561_: i32;
var phi_3575_: f32;
var phi_3571_: vec3<f32>;
var phi_1166_: bool;
var phi_3568_: vec3<f32>;
var local: f32;
var local_1: vec3<f32>;
let _e230 = (*rd_1);
let _e231 = (vec3<f32>(1f, 1f, 1f) / _e230);
let _e232 = (*ro_1);
let _e233 = floor(_e232);
id_1 = _e233;
let _e234 = (*rd_1);
let _e235 = sign(_e234);
stp = _e235;
let _e238 = (*ro_1);
tMax = (((_e233 + max(_e235, vec3<f32>(0f, 0f, 0f))) - _e238) * _e231);
tDel = abs(_e231);
phi_3563_ = 0f;
phi_3562_ = vec3<f32>(0f, 0f, 0f);
phi_3561_ = 0i;
loop {
let _e243 = phi_3563_;
let _e245 = phi_3562_;
let _e247 = phi_3561_;
phi_3568_ = _e245;
if (_e247 < 24i) {
let _e249 = id_1;
let _e251 = (*ro_1);
let _e252 = ((_e249 + vec3<f32>(0.5f, 0.5f, 0.5f)) - _e251);
let _e253 = (*rd_1);
let _e254 = dot(_e252, _e253);
phi_3575_ = _e243;
phi_3571_ = _e245;
if (((dot(_e252, _e252) - (_e254 * _e254)) < 0.2f) && (_e254 > -0.5f)) {
let _e261 = id_1;
param_15 = _e261;
let _e262 = lampAt_f((&param_15));
L_1 = _e262;
let _e263 = id_1;
let _e264 = (_e263 + vec3<f32>(0.5f, 0.5f, 0.5f));
k_1 = ((_e264 - (floor((_e264 / vec3<f32>(32f, 8f, 48f))) * vec3<f32>(32f, 8f, 48f))) * vec3<f32>(0.03125f, 0.125f, 0.020833334f));
let _e271 = k_1[2u];
let _e274 = k_1[0u];
let _e278 = given.uTime;
let _e280 = ((((_e271 * 2f) + _e274) * 6.2831855f) + (_e278 * 0.17f));
let _e282 = k_1[1u];
let _e283 = k_1[2u];
param_16 = ((_e282 + (_e283 * 3f)) - (_e278 * 0.02f));
let _e288 = wave_f((&param_16));
let _e291 = (0.7f * ((_e288 * 2f) - 1f));
let _e293 = cos(_e291);
let _e300 = L_1[3u];
let _e303 = (vec3<f32>((cos(_e280) * _e293), sin(_e291), (sin(_e280) * _e293)) * (0.1f + (2.2f * _e300)));
let _e304 = id_1;
let _e305 = (_e304 + vec3<f32>(0.5f, 0.5f, 0.5f));
let _e308 = (*ro_1);
param_17 = _e308;
let _e309 = (*rd_1);
param_18 = _e309;
param_19 = (_e305 - _e303);
param_20 = (_e305 + _e303);
let _e310 = rodDist_f((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
let _e311 = param_21;
let _e312 = L_1[3u];
param_22 = _e262;
param_23 = (0.01f + (_e312 * 0.3f));
param_24 = _e310;
param_25 = _e311;
param_26 = _e245;
param_27 = _e243;
lay_f((&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27));
let _e315 = param_26;
let _e316 = param_27;
if (_e316 > 0.98f) {
phi_3568_ = _e315;
break;
}
phi_3575_ = _e316;
phi_3571_ = _e315;
}
let _e319 = phi_3575_;
let _e321 = phi_3571_;
let _e323 = tMax[0u];
let _e325 = tMax[1u];
let _e326 = (_e323 < _e325);
local = _e319;
local_1 = _e321;
phi_1166_ = _e326;
if _e326 {
let _e327 = tMax[0u];
let _e329 = tMax[2u];
phi_1166_ = (_e327 < _e329);
}
let _e332 = phi_1166_;
if _e332 {
let _e334 = tDel[0u];
let _e335 = tMax[0u];
tMax[0u] = (_e335 + _e334);
let _e338 = stp[0u];
let _e340 = id_1[0u];
id_1[0u] = (_e340 + _e338);
} else {
let _e342 = tMax[1u];
let _e344 = tMax[2u];
if (_e342 < _e344) {
let _e347 = tDel[1u];
let _e348 = tMax[1u];
tMax[1u] = (_e348 + _e347);
let _e351 = stp[1u];
let _e353 = id_1[1u];
id_1[1u] = (_e353 + _e351);
} else {
let _e356 = tDel[2u];
let _e357 = tMax[2u];
tMax[2u] = (_e357 + _e356);
let _e360 = stp[2u];
let _e362 = id_1[2u];
id_1[2u] = (_e362 + _e360);
}
}
continue;
} else {
break;
}
continuing {
let _e369 = local;
phi_3563_ = _e369;
let _e372 = local_1;
phi_3562_ = _e372;
phi_3561_ = (_e247 + 1i);
}
}
let _e366 = phi_3568_;
return _e366;
}
fn points_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var id_2: vec3<f32>;
var stp_1: vec3<f32>;
var tMax_1: vec3<f32>;
var tDel_1: vec3<f32>;
var L_2: vec4<f32>;
var param_28: vec3<f32>;
var param_29: vec4<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: f32;
var phi_3547_: f32;
var phi_3546_: vec3<f32>;
var phi_3545_: i32;
var phi_3559_: f32;
var phi_3555_: vec3<f32>;
var phi_940_: bool;
var phi_3552_: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
let _e223 = (*rd_2);
let _e224 = (vec3<f32>(1f, 1f, 1f) / _e223);
let _e225 = (*ro_2);
let _e226 = floor(_e225);
id_2 = _e226;
let _e227 = (*rd_2);
let _e228 = sign(_e227);
stp_1 = _e228;
let _e231 = (*ro_2);
tMax_1 = (((_e226 + max(_e228, vec3<f32>(0f, 0f, 0f))) - _e231) * _e224);
tDel_1 = abs(_e224);
phi_3547_ = 0f;
phi_3546_ = vec3<f32>(0f, 0f, 0f);
phi_3545_ = 0i;
loop {
let _e236 = phi_3547_;
let _e238 = phi_3546_;
let _e240 = phi_3545_;
phi_3552_ = _e238;
if (_e240 < 24i) {
let _e242 = id_2;
let _e244 = (*ro_2);
let _e245 = ((_e242 + vec3<f32>(0.5f, 0.5f, 0.5f)) - _e244);
let _e246 = (*rd_2);
let _e247 = dot(_e245, _e246);
let _e250 = (dot(_e245, _e245) - (_e247 * _e247));
phi_3559_ = _e236;
phi_3555_ = _e238;
if (_e250 < 0.085f) {
let _e252 = id_2;
param_28 = _e252;
let _e253 = lampAt_f((&param_28));
L_2 = _e253;
param_29 = _e253;
let _e257 = L_2[3u];
param_30 = _e257;
param_31 = sqrt(max(_e250, 0f));
param_32 = _e247;
param_33 = _e238;
param_34 = _e236;
lay_f((&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34));
let _e258 = param_33;
let _e259 = param_34;
if (_e259 > 0.98f) {
phi_3552_ = _e258;
break;
}
phi_3559_ = _e259;
phi_3555_ = _e258;
}
let _e262 = phi_3559_;
let _e264 = phi_3555_;
let _e266 = tMax_1[0u];
let _e268 = tMax_1[1u];
let _e269 = (_e266 < _e268);
local_2 = _e262;
local_3 = _e264;
phi_940_ = _e269;
if _e269 {
let _e270 = tMax_1[0u];
let _e272 = tMax_1[2u];
phi_940_ = (_e270 < _e272);
}
let _e275 = phi_940_;
if _e275 {
let _e277 = tDel_1[0u];
let _e278 = tMax_1[0u];
tMax_1[0u] = (_e278 + _e277);
let _e281 = stp_1[0u];
let _e283 = id_2[0u];
id_2[0u] = (_e283 + _e281);
} else {
let _e285 = tMax_1[1u];
let _e287 = tMax_1[2u];
if (_e285 < _e287) {
let _e290 = tDel_1[1u];
let _e291 = tMax_1[1u];
tMax_1[1u] = (_e291 + _e290);
let _e294 = stp_1[1u];
let _e296 = id_2[1u];
id_2[1u] = (_e296 + _e294);
} else {
let _e299 = tDel_1[2u];
let _e300 = tMax_1[2u];
tMax_1[2u] = (_e300 + _e299);
let _e303 = stp_1[2u];
let _e305 = id_2[2u];
id_2[2u] = (_e305 + _e303);
}
}
continue;
} else {
break;
}
continuing {
let _e312 = local_2;
phi_3547_ = _e312;
let _e315 = local_3;
phi_3546_ = _e315;
phi_3545_ = (_e240 + 1i);
}
}
let _e309 = phi_3552_;
return _e309;
}
fn lampOf_f(id_3: ptr<function, vec3<f32>>) -> Lamp {
var w_1: vec3<f32>;
var k_2: vec3<f32>;
var param_35: vec3<f32>;
var L_3: vec4<f32>;
var param_36: vec3<f32>;
var d: Lamp;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var phi_3577_: f32;
let _e220 = (*id_3);
let _e221 = (_e220 + vec3<f32>(0.5f, 0.5f, 0.5f));
let _e225 = (_e221 - (floor((_e221 / vec3<f32>(32f, 8f, 48f))) * vec3<f32>(32f, 8f, 48f)));
w_1 = _e225;
k_2 = (_e225 * vec3<f32>(0.03125f, 0.125f, 0.020833334f));
param_35 = _e225;
let _e227 = hash31_f((&param_35));
let _e230 = fract(((_e227 * 57.31f) + 0.37f));
let _e233 = fract(((_e227 * 173.7f) + 0.11f));
let _e236 = given.uOwn[3i];
let _e237 = max(_e236, 0f);
let _e240 = (*id_3);
param_36 = _e240;
let _e241 = lampAt_f((&param_36));
L_3 = _e241;
let _e243 = L_3[0u];
let _e245 = L_3[1u];
let _e247 = L_3[2u];
let _e249 = max(_e243, max(_e245, _e247));
d.h = _e227;
let _e251 = _e241.xyz;
d.light = _e251;
d.loud = clamp((_e249 * 0.9f), 0f, 1f);
let _e258 = given.uKind[0i];
let _e261 = given.uKind[1i];
let _e263 = k_2[0u];
let _e265 = k_2[2u];
param_37 = (_e263 + (_e265 * 2f));
let _e268 = wave_f((&param_37));
let _e273 = given.uKind[2i];
let _e276 = given.uKind[3i];
let _e282 = max(_e249, 0.001f);
let _e286 = L_3[0u];
let _e287 = L_3[1u];
let _e288 = L_3[2u];
let _e296 = given.uOwn[4i];
let _e300 = given.uOwn[5i];
d.hue = mix(mix(mix(_e258, _e261, vec3(_e268)), mix(_e273, _e276, vec3(_e230)), vec3(step(0.7f, _e233))), (_e251 / vec3(_e282)), vec3((smoothstep(0.08f, 0.4f, _e249) * mix(1f, smoothstep(0.2f, 0.45f, (1f - (min(_e286, min(_e287, _e288)) / _e282))), clamp((abs(_e296) + abs(_e300)), 0f, 1f)))));
let _e310 = w_1[1u];
let _e319 = w_1[0u];
let _e328 = w_1[2u];
let _e339 = given.uOwn[2i];
let _e348 = ((mix(1f, step(abs(((_e310 - (floor((_e310 / 4f)) * 4f)) - 2.5f)), 0.1f), max(_e339, 0f)) * mix(1f, (step(abs(((_e319 - (floor((_e319 / 4f)) * 4f)) - 2.5f)), 0.1f) * step(abs(((_e328 - (floor((_e328 / 4f)) * 4f)) - 2.5f)), 0.1f)), max(-(_e339), 0f))) * mix(1f, smoothstep(0.4f, 0.5f, _e233), _e237));
d.kept = smoothstep(0.02f, 0.1f, _e348);
let _e352 = given.uHits;
let _e354 = (_e352 * step(0.76f, _e230));
let _e357 = given.uKind[4i];
let _e360 = d.light;
d.light = (_e360 + ((_e357 * _e354) * 0.8f));
let _e362 = d.hue;
let _e363 = (0.8f * _e354);
d.hue = mix(_e362, _e357, vec3(_e363));
let _e366 = d.loud;
d.loud = max(_e366, _e363);
let _e369 = L_3[3u];
let _e370 = L_3[3u];
let _e379 = given.uOwn[0i];
d.r = clamp((((((sqrt(((_e369 * _e370) + 0.0016f)) * (1f + (0.3f * _e354))) * exp2((_e379 * select(1f, 2.1f, (_e379 > 0f))))) * mix(1f, (0.5f + ((1.3f * _e230) * _e230)), _e237)) * (1f + (0.7f * abs(_e339)))) * _e348), 0.003f, 0.4f);
let _e403 = k_2[1u];
let _e405 = k_2[2u];
let _e410 = given.uTime;
param_38 = ((2f * (_e403 + _e405)) + (_e410 * 0.02f));
let _e413 = wave_f((&param_38));
let _e414 = k_2[0u];
let _e416 = k_2[2u];
param_39 = (((_e414 * 2f) + (_e416 * 3f)) - (_e410 * 0.03f));
let _e421 = wave_f((&param_39));
let _e422 = k_2[0u];
let _e424 = k_2[1u];
param_40 = (((_e422 * 3f) + _e424) + (_e410 * 0.025f));
let _e428 = wave_f((&param_40));
let _e435 = given.uVar;
if (_e435 > 0.5f) {
let _e437 = d.r;
let _e442 = given.uOwn[1i];
phi_3577_ = min(((0.1f + (2.2f * _e437)) + (0.15f * abs(_e442))), 0.44f);
} else {
let _e447 = d.r;
phi_3577_ = _e447;
}
let _e449 = phi_3577_;
let _e451 = (*id_3);
d.c = ((_e451 + vec3<f32>(0.5f, 0.5f, 0.5f)) + clamp(((((vec3<f32>(_e227, _e230, _e233) - vec3<f32>(0.5f, 0.5f, 0.5f)) * _e237) * 0.9f) + (((vec3<f32>(_e413, _e421, _e428) * 2f) - vec3<f32>(1f, 1f, 1f)) * (max(-(_e236), 0f) * 0.4f))), vec3((_e449 - 0.47f)), vec3((0.47f - _e449))));
let _e459 = d;
return _e459;
}
fn sky_f(rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e212 = given.uOwn[4i];
let _e217 = (*rd_3)[1u];
let _e220 = clamp(((_e217 * 0.75f) + 0.5f), 0f, 1f);
let _e223 = given.uKind[1i];
let _e224 = (_e223 * _e223);
let _e227 = given.uKind[0i];
let _e239 = given.uLevel;
return (((mix(((_e227 * _e227) * 0.12f), (_e224 * 0.75f), vec3((_e220 * _e220))) + (((mix(_e224, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)) * 0.9f) * pow(_e220, 5f)) * (0.7f + (0.5f * _e239)))) * max(-(_e212), 0f)) + ((mix(vec3<f32>(0.8f, 0.78f, 0.75f), (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e223 * 0.75f)), vec3((0.35f + (0.35f * (1f - _e220))))) * max(_e212, 0f)) * (0.6f + (0.4f * _e220))));
}
fn field_f(ro_3: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var id_4: vec3<f32>;
var stp_2: vec3<f32>;
var tMax_2: vec3<f32>;
var tDel_2: vec3<f32>;
var param_41: vec3<f32>;
var d_1: Lamp;
var param_42: vec3<f32>;
var sq: vec3<f32>;
var k_3: vec3<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: f32;
var aside: vec3<f32>;
var tb: vec3<f32>;
var px: vec3<f32>;
var py: vec3<f32>;
var pz: vec3<f32>;
var cb: vec3<f32>;
var phi_3598_: vec3<f32>;
var phi_3594_: f32;
var phi_3578_: i32;
var phi_3579_: f32;
var phi_3591_: vec3<f32>;
var phi_3588_: f32;
var phi_3582_: f32;
var phi_3581_: f32;
var phi_3589_: f32;
var phi_3586_: f32;
var phi_3585_: f32;
var phi_3608_: vec3<f32>;
var phi_3600_: f32;
var phi_3616_: vec3<f32>;
var phi_3612_: f32;
var phi_2673_: bool;
var phi_3609_: f32;
var phi_3607_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
let _e234 = (*rd_4);
let _e235 = (vec3<f32>(1f, 1f, 1f) / _e234);
let _e236 = (*ro_3);
let _e237 = floor(_e236);
id_4 = _e237;
let _e238 = (*rd_4);
let _e239 = sign(_e238);
stp_2 = _e239;
let _e242 = (*ro_3);
tMax_2 = (((_e237 + max(_e239, vec3<f32>(0f, 0f, 0f))) - _e242) * _e235);
tDel_2 = abs(_e235);
let _e248 = given.uOwn[4i];
let _e249 = max(_e248, 0f);
let _e252 = given.uOwn[5i];
let _e254 = max(-(_e252), 0f);
let _e255 = max(_e252, 0f);
let _e258 = max(_e255, (_e249 * (1f - _e254)));
let _e261 = given.uOwn[7i];
let _e263 = max(-(_e261), 0f);
let _e264 = max(_e261, 0f);
let _e265 = max(_e258, _e254);
let _e267 = given.uVar;
let _e269 = (*rd_4);
param_41 = _e269;
let _e270 = sky_f((&param_41));
let _e273 = given.uOwn[1i];
let _e278 = given.uOwn[2i];
let _e280 = max(-(_e278), 0f);
let _e284 = given.uOwn[0i];
let _e286 = abs(_e273);
let _e292 = given.uOwn[3i];
let _e295 = abs(_e248);
let _e305 = i32((24f - ((11f - _e280) * clamp((2f * ((((((abs(_e284) + _e286) + abs(_e278)) + abs(_e292)) + _e295) + abs(_e252)) + abs(_e261))), 0f, 1f))));
phi_3598_ = vec3<f32>(0f, 0f, 0f);
phi_3594_ = 0f;
phi_3578_ = 0i;
loop {
let _e307 = phi_3598_;
let _e309 = phi_3594_;
let _e311 = phi_3578_;
phi_3609_ = _e309;
phi_3607_ = _e307;
if (_e311 < 24i) {
if (_e311 >= _e305) {
phi_3609_ = _e309;
phi_3607_ = _e307;
break;
}
let _e314 = id_4;
let _e316 = (*ro_3);
let _e317 = ((_e314 + vec3<f32>(0.5f, 0.5f, 0.5f)) - _e316);
let _e318 = (*rd_4);
let _e319 = dot(_e317, _e318);
phi_3616_ = _e307;
phi_3612_ = _e309;
if (((dot(_e317, _e317) - (_e319 * _e319)) < 0.5f) && (_e319 > -0.5f)) {
let _e326 = id_4;
param_42 = _e326;
let _e327 = lampOf_f((&param_42));
d_1 = _e327;
let _e329 = d_1.c;
let _e330 = (*ro_3);
sq = vec3<f32>(1f, 1f, 1f);
let _e333 = d_1.r;
let _e334 = (step(0.5f, _e267) > 0.5f);
if _e334 {
let _e335 = id_4;
let _e336 = (_e335 + vec3<f32>(0.5f, 0.5f, 0.5f));
k_3 = ((_e336 - (floor((_e336 / vec3<f32>(32f, 8f, 48f))) * vec3<f32>(32f, 8f, 48f))) * vec3<f32>(0.03125f, 0.125f, 0.020833334f));
let _e343 = k_3[2u];
let _e346 = k_3[0u];
let _e349 = given.uTime;
let _e351 = (((_e343 * 2f) + _e346) + (_e349 * 0.02706f));
let _e353 = k_3[1u];
let _e354 = k_3[2u];
param_43 = ((_e353 + (_e354 * 3f)) - (_e349 * 0.02f));
let _e359 = wave_f((&param_43));
let _e362 = (0.7f * ((_e359 * 2f) - 1f));
let _e366 = (_e362 - (((_e362 * _e362) * _e362) * 0.16666667f));
let _e369 = sqrt((1f - (_e366 * _e366)));
param_44 = _e351;
let _e373 = wave_f((&param_44));
param_45 = (_e351 - 0.25f);
let _e378 = wave_f((&param_45));
let _e386 = d_1.h;
let _e392 = mix(mix(vec3<f32>((((2f * _e373) - 1f) * _e369), _e366, (((2f * _e378) - 1f) * _e369)), vec3<f32>(0.08f, 1f, 0f), vec3(max(_e273, 0f))), vec3<f32>(1f, 0f, (0.12f + (0.25f * (_e386 - 0.5f)))), vec3(max(-(_e273), 0f)));
let _e397 = d_1.r;
let _e400 = min((0.012f + (0.34f * _e397)), 0.2f);
let _e401 = d_1.r;
let _e409 = d_1.kept;
let _e411 = ((_e392 / vec3(max(length(_e392), 0.05f))) * (min(((0.1f + (2.2f * _e401)) + (0.15f * _e286)), (0.48f - _e400)) * _e409));
let _e412 = d_1.c;
let _e414 = d_1.c;
let _e416 = (*ro_3);
param_46 = _e416;
let _e417 = (*rd_4);
param_47 = _e417;
param_48 = (_e412 - _e411);
param_49 = (_e414 + _e411);
let _e418 = rodDist_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
let _e419 = param_50;
let _e420 = d_1.c;
let _e421 = (*ro_3);
let _e422 = (*rd_4);
let _e425 = d_1.c;
let _e434 = (*ro_3);
let _e435 = (*rd_4);
let _e439 = d_1.kept;
phi_3591_ = ((_e434 + (_e435 * _e419)) - (_e420 + (_e411 * clamp((dot(((_e421 + (_e422 * _e419)) - _e425), _e411) / max(dot(_e411, _e411), 0.00001f)), -1f, 1f))));
phi_3588_ = _e418;
phi_3582_ = (_e400 * _e439);
phi_3581_ = _e419;
} else {
if (_e273 > 0f) {
phi_3579_ = mix(1f, 0.55f, _e273);
} else {
phi_3579_ = mix(1f, 1.3f, -(_e273));
}
let _e446 = phi_3579_;
let _e448 = min((_e333 * _e446), 0.44f);
sq[1u] = (1f / (min((exp2((1.9f * _e273)) * _e448), 0.47f) / _e448));
let _e454 = sq;
let _e455 = ((_e329 - _e330) * _e454);
let _e456 = (*rd_4);
let _e457 = (_e456 * _e454);
let _e460 = (dot(_e455, _e457) / dot(_e457, _e457));
let _e462 = ((_e457 * _e460) - _e455);
phi_3591_ = _e462;
phi_3588_ = length(_e462);
phi_3582_ = _e448;
phi_3581_ = _e460;
}
let _e465 = phi_3591_;
let _e467 = phi_3588_;
let _e469 = phi_3582_;
let _e471 = phi_3581_;
let _e474 = given.uOwn[6i];
let _e487 = (smoothstep(0.1f, (0.9f + ((2.6f * max(_e474, 0f)) * (1f - (0.8f * _e255)))), (_e471 - _e469)) * clamp((f32((_e305 - _e311)) * 0.25f), 0f, 1f));
let _e494 = (exp((-(max(_e471, 0f)) * (0.17f - (0.1f * _e249)))) * _e487);
let _e498 = given.uRes[1u];
let _e499 = ((_e471 * 1.2f) / _e498);
let _e513 = d_1.c;
let _e514 = id_4;
aside = abs(((_e513 - _e514) - vec3<f32>(0.5f, 0.5f, 0.5f)));
let _e519 = aside[0u];
let _e521 = aside[1u];
let _e523 = aside[2u];
let _e525 = max(_e519, max(_e521, _e523));
let _e527 = select((0.47f - _e525), 0.47f, _e334);
let _e530 = min(((0.006f + _e499) + (((0.012f * (1f - (0.85f * max(max(_e284, 0f), _e265)))) * abs((_e471 - 5f))) / (1f + (0.4f * _e471)))), max((_e527 - _e469), 0.01f));
let _e535 = min(1f, (((2f * _e469) * _e469) / (_e530 * _e530)));
phi_3589_ = _e535;
phi_3586_ = _e530;
phi_3585_ = _e469;
if (_e263 > 0f) {
phi_3589_ = mix(_e535, 0.75f, _e263);
phi_3586_ = mix(_e530, (0.012f + _e499), _e263);
phi_3585_ = mix(_e469, min((0.06f + (1.6f * _e469)), (0.46f - _e525)), _e263);
}
let _e546 = phi_3589_;
let _e548 = phi_3586_;
let _e550 = phi_3585_;
let _e551 = (_e550 + _e548);
let _e558 = d_1.kept;
let _e559 = ((smoothstep(_e551, (max((_e550 - _e548), 0f) - 0.0001f), _e467) * _e546) * _e558);
let _e562 = clamp((1f - (_e467 / _e551)), 0f, 1f);
let _e571 = (*rd_4);
let _e574 = sq;
let _e575 = (((_e465 / vec3(_e550)) - (_e571 * sqrt(clamp((1f - ((_e467 * _e467) / (_e550 * _e550))), 0f, 1f)))) * _e574);
let _e579 = (_e575 / vec3(max(length(_e575), 0.0001f)));
let _e580 = (*rd_4);
let _e584 = (1f - clamp(-(dot(_e579, _e580)), 0f, 1f));
let _e585 = (_e584 * _e584);
let _e587 = d_1.light;
let _e597 = d_1.hue;
let _e603 = d_1.hue;
let _e604 = d_1.hue;
let _e607 = (_e603 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e604 * 0.7f)));
let _e608 = gSun;
let _e612 = clamp(((dot(_e579, _e608) * 0.7f) + 0.3f), 0f, 1f);
let _e613 = (*rd_4);
let _e615 = gSun;
let _e617 = clamp(dot(reflect(_e613, _e579), _e615), 0f, 1f);
let _e618 = (_e617 * _e617);
let _e619 = (_e618 * _e618);
let _e620 = (_e619 * _e619);
let _e622 = (_e620 * (_e620 * _e620));
let _e630 = d_1.loud;
let _e634 = d_1.light;
let _e636 = (1f - _e249);
let _e644 = (0.4f * _e249);
let _e648 = d_1.hue;
let _e654 = d_1.loud;
let _e661 = d_1.light;
let _e671 = d_1.loud;
let _e679 = mix(mix(mix(((_e587 * mix(((0.5f + ((1.6f * _e562) * _e562)) * 1.5f), (0.5f + (0.7f * _e585)), _e263)) + ((_e597 * _e263) * (0.05f + (0.07f * _e585)))), ((((_e607 * ((0.12f + (0.16f * _e249)) + ((1.15f * _e612) * _e612))) * (0.65f + (0.7f * _e630))) + ((_e634 * 0.3f) * _e636)) + vec3((_e622 * 0.15f))), vec3(_e258)), ((((_e270 * (0.9f - (_e644 * _e585))) + ((((mix(_e607, _e648, vec3<f32>(0.5f, 0.5f, 0.5f)) * (1f - (0.75f * _e249))) * _e585) * (0.45f + (1.2f * _e654))) * (1f - _e644))) + ((_e661 * 0.25f) * _e636)) + vec3(((_e622 * _e622) * 0.7f))), vec3(_e254)), (_e607 * (0.25f + (0.4f * _e671))), vec3((((_e254 * _e249) * _e585) * 0.8f)));
let _e680 = (1f - _e309);
let _e686 = max(_e295, _e265);
let _e687 = (_e680 * (_e559 * mix(1f, (0.35f + (0.65f * _e585)), _e254)));
let _e702 = (_e309 + ((_e687 * mix(mix(0.9f, 1f, _e686), 0.16f, _e263)) * _e487));
let _e711 = clamp((1f - ((_e467 - _e550) / min((0.02f + (1.6f * _e550)), max((_e527 - _e550), 0.02f)))), 0f, 1f);
let _e712 = d_1.light;
let _e718 = d_1.kept;
let _e724 = ((_e307 + (mix((_e679 * _e494), (mix(_e270, _e679, vec3((_e494 / max(_e487, 0.01f)))) * _e487), vec3(_e686)) * _e687)) + ((((((((_e712 * (_e494 * _e680)) * _e711) * _e711) * _e711) * 0.3f) * _e718) * _e636) * (1f - (0.7f * _e265))));
phi_3608_ = _e724;
phi_3600_ = _e702;
if (_e264 > 0f) {
let _e726 = (*ro_3);
let _e727 = d_1.c;
let _e728 = (_e726 - _e727);
let _e729 = (*rd_4);
let _e732 = (*rd_4);
let _e735 = (*rd_4);
let _e736 = (*rd_4);
let _e741 = (-((vec3(dot(_e728, _e729)) - (_e732 * _e728))) / max((vec3<f32>(1f, 1f, 1f) - (_e735 * _e736)), vec3<f32>(0.001f, 0.001f, 0.001f)));
tb = _e741;
let _e742 = (*rd_4);
let _e744 = tb[0u];
let _e746 = (_e728 + (_e742 * _e744));
px = _e746;
let _e747 = (*rd_4);
let _e749 = tb[1u];
let _e751 = (_e728 + (_e747 * _e749));
py = _e751;
let _e752 = (*rd_4);
let _e754 = tb[2u];
let _e756 = (_e728 + (_e752 * _e754));
pz = _e756;
let _e765 = px[0u];
let _e767 = py[1u];
let _e769 = pz[2u];
let _e775 = ((_e741 * 0.8f) / vec3(_e498));
let _e776 = (vec3<f32>(0.012f, 0.012f, 0.012f) + _e775);
let _e790 = (1f - _e280);
cb = (((((smoothstep((_e775 + vec3<f32>(0.024f, 0.024f, 0.024f)), (_e776 * 0.4f), vec3<f32>(length(_e746.yz), length(_e751.xz), length(_e756.xy))) * step(abs(vec3<f32>(_e765, _e767, _e769)), vec3<f32>(0.5f, 0.5f, 0.5f))) * smoothstep(vec3<f32>(0.5f, 0.5f, 0.5f), vec3<f32>(1.6f, 1.6f, 1.6f), _e741)) * min((vec3<f32>(0.02f, 0.02f, 0.02f) / _e776), vec3<f32>(1f, 1f, 1f))) * exp((-(_e741) * 0.16f))) * vec3<f32>(_e790, (1f - max(_e278, 0f)), _e790));
let _e796 = cb[0u];
let _e798 = cb[1u];
let _e800 = cb[2u];
let _e804 = d_1.kept;
let _e813 = ((1f - _e702) * ((((max(_e796, max(_e798, _e800)) * _e264) * _e804) * (1f - (0.8f * max(_e292, 0f)))) * (1f - _e559)));
let _e814 = d_1.hue;
let _e815 = d_1.loud;
let _e819 = d_1.loud;
phi_3608_ = (_e724 + (mix((_e814 * (0.03f + (0.5f * _e815))), (_e607 * (0.35f + (0.3f * _e819))), vec3(max(_e249, _e258))) * _e813));
phi_3600_ = (_e702 + (_e813 * _e686));
}
let _e831 = phi_3608_;
let _e833 = phi_3600_;
if (_e833 > 0.98f) {
phi_3609_ = _e833;
phi_3607_ = _e831;
break;
}
phi_3616_ = _e831;
phi_3612_ = _e833;
}
let _e836 = phi_3616_;
let _e838 = phi_3612_;
let _e840 = tMax_2[0u];
let _e842 = tMax_2[1u];
let _e843 = (_e840 < _e842);
local_4 = _e836;
local_5 = _e838;
phi_2673_ = _e843;
if _e843 {
let _e844 = tMax_2[0u];
let _e846 = tMax_2[2u];
phi_2673_ = (_e844 < _e846);
}
let _e849 = phi_2673_;
if _e849 {
let _e851 = tDel_2[0u];
let _e852 = tMax_2[0u];
tMax_2[0u] = (_e852 + _e851);
let _e855 = stp_2[0u];
let _e857 = id_4[0u];
id_4[0u] = (_e857 + _e855);
} else {
let _e859 = tMax_2[1u];
let _e861 = tMax_2[2u];
if (_e859 < _e861) {
let _e864 = tDel_2[1u];
let _e865 = tMax_2[1u];
tMax_2[1u] = (_e865 + _e864);
let _e868 = stp_2[1u];
let _e870 = id_4[1u];
id_4[1u] = (_e870 + _e868);
} else {
let _e873 = tDel_2[2u];
let _e874 = tMax_2[2u];
tMax_2[2u] = (_e874 + _e873);
let _e877 = stp_2[2u];
let _e879 = id_4[2u];
id_4[2u] = (_e879 + _e877);
}
}
continue;
} else {
break;
}
continuing {
let _e891 = local_4;
phi_3598_ = _e891;
let _e894 = local_5;
phi_3594_ = _e894;
phi_3578_ = (_e311 + 1i);
}
}
let _e883 = phi_3609_;
let _e885 = phi_3607_;
return (_e885 + (_e270 * (1f - _e883)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e210 = (*a_1);
let _e211 = cos(_e210);
let _e212 = (*a_1);
let _e213 = sin(_e212);
return mat2x2<f32>(vec2<f32>(_e211, -(_e213)), vec2<f32>(_e213, _e211));
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var way: vec3<f32>;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var phi_2785_: bool;
var phi_3620_: vec3<f32>;
var phi_3619_: vec3<f32>;
way = vec3<f32>(0.25021988f, 0.10586225f, 0.9623841f);
let _e221 = given.uOwn[2i];
let _e222 = (_e221 != 0f);
phi_2785_ = _e222;
if !(_e222) {
let _e226 = given.uOwn[6i];
phi_2785_ = (_e226 != 0f);
}
let _e229 = phi_2785_;
if _e229 {
let _e233 = way[1u];
way[1u] = (_e233 * (1f - max(_e221, 0f)));
let _e235 = way;
let _e238 = given.uOwn[6i];
way = mix(mix(_e235, vec3<f32>(0.05f, 0.6f, 0.12f), vec3(max(_e238, 0f))), vec3<f32>(0.7f, 0.03f, 0.06f), vec3(max(-(_e238), 0f)));
}
let _e246 = way;
let _e248 = given.uTravel;
let _e251 = (((_e246 * _e248) * 3.2f) + vec3<f32>(0.5f, 4.3f, 0f));
let _e255 = (_e251 - (floor((_e251 / vec3<f32>(32f, 8f, 48f))) * vec3<f32>(32f, 8f, 48f)));
let _e257 = given.uTime;
let _e267 = normalize((vec3<f32>(0.25021988f, 0.10586225f, 0.9623841f) + vec3<f32>((0.32f * sin((_e257 * 0.07f))), (0.2f * sin(((_e257 * 0.053f) + 1f))), 0f)));
let _e269 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e267));
let _e270 = cross(_e267, _e269);
param_51 = (0.25f * sin((_e257 * 0.041f)));
let _e274 = rot_f((&param_51));
let _e275 = (*p_3);
(*p_3) = (_e274 * _e275);
let _e279 = (*p_3)[0u];
let _e283 = (*p_3)[1u];
let _e286 = normalize((((_e267 * 0.8f) + (_e269 * _e279)) + (_e270 * _e283)));
let _e290 = (_e286 + (step(abs(_e286), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
gMid = (_e255 + (_e267 * 8f));
gSun = normalize((((_e269 * -0.65f) + (_e270 * 0.6f)) - (_e267 * 0.4f)));
let _e301 = given.uOwn[0i];
let _e305 = given.uOwn[1i];
let _e312 = given.uOwn[3i];
let _e317 = given.uOwn[4i];
let _e322 = given.uOwn[5i];
let _e327 = given.uOwn[7i];
if (((((((abs(_e301) + abs(_e305)) + abs(_e221)) + abs(_e312)) + abs(_e317)) + abs(_e322)) + abs(_e327)) > 0f) {
param_52 = _e255;
param_53 = _e290;
let _e331 = field_f((&param_52), (&param_53));
phi_3619_ = _e331;
} else {
let _e333 = given.uVar;
if (_e333 < 0.5f) {
param_54 = _e255;
param_55 = _e290;
let _e335 = points_f((&param_54), (&param_55));
phi_3620_ = _e335;
} else {
param_56 = _e255;
param_57 = _e290;
let _e336 = rods_f((&param_56), (&param_57));
phi_3620_ = _e336;
}
let _e338 = phi_3620_;
phi_3619_ = _e338;
}
let _e340 = phi_3619_;
param_58 = _e340;
let _e341 = shown_f((&param_58));
return _e341;
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_59: f32;
var phi_3621_: f32;
let _e213 = given.uStand[0u];
param_59 = _e213;
let _e214 = rot_f((&param_59));
let _e215 = (*p_4);
(*p_4) = (_e214 * _e215);
let _e219 = given.uBend[0u];
if (_e219 > 1.5f) {
let _e221 = (6.2831855f / _e219);
let _e222 = (*p_4);
let _e223 = length(_e222);
if (_e223 > 0.00001f) {
let _e226 = (*p_4)[1u];
let _e228 = (*p_4)[0u];
phi_3621_ = atan2(_e226, _e228);
} else {
phi_3621_ = 0f;
}
let _e231 = phi_3621_;
let _e238 = abs(((_e231 - (floor((_e231 / _e221)) * _e221)) - (3.1415927f / _e219)));
(*p_4) = (vec2<f32>(cos(_e238), sin(_e238)) * _e223);
}
let _e245 = given.uBend[1u];
let _e247 = (*p_4);
let _e248 = (*p_4);
let _e253 = (*p_4);
(*p_4) = (_e253 * max(0.2f, (1f + ((0.55f * _e245) * dot(_e247, _e248)))));
let _e257 = given.uBend[2u];
let _e260 = (*p_4)[1u];
let _e263 = given.uTime;
let _e267 = (*p_4)[1u];
let _e275 = (*p_4)[0u];
let _e280 = (*p_4)[0u];
let _e289 = (*p_4);
(*p_4) = (_e289 + (vec2<f32>((sin(((_e260 * 9f) + (_e263 * 0.53f))) + (0.6f * sin(((_e267 * 21f) - (_e263 * 0.71f))))), (sin(((_e275 * 8f) - (_e263 * 0.47f))) + (0.6f * sin(((_e280 * 19f) + (_e263 * 0.67f)))))) * (0.02f * _e257)));
let _e291 = (*p_4);
let _e294 = given.uStand[3u];
let _e298 = given.uStand;
return ((_e291 / vec2(_e294)) + _e298.yz);
}
fn main_1() {
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec3<f32>;
var param_63: vec2<f32>;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var phi_3543_: vec2<f32>;
var phi_3544_: vec3<f32>;
let _e218 = gl_FragCoord_1[0u];
let _e221 = given.uRes[1u];
let _e223 = gl_FragCoord_1[1u];
let _e225 = gl_FragCoord_1;
let _e230 = vec4<f32>(_e218, (_e221 - _e223), _e225.z, _e225.w).xy;
let _e232 = given.uRes;
let _e236 = ((_e230 - (_e232 * 0.5f)) / vec2(_e221));
let _e238 = given.uSize;
let _e241 = (_e236 / vec2((0.5f + _e238)));
let _e243 = given.uWorld;
let _e244 = (_e243 > 0.5f);
phi_3543_ = _e241;
if _e244 {
param_60 = _e241;
let _e245 = worldStand_f((&param_60));
phi_3543_ = _e245;
}
let _e247 = phi_3543_;
param_61 = _e247;
let _e248 = render_f((&param_61));
let _e249 = max(_e248, vec3<f32>(0f, 0f, 0f));
phi_3544_ = _e249;
if _e244 {
param_62 = _e249;
param_63 = _e236;
let _e250 = worldColour_f((&param_62), (&param_63));
phi_3544_ = _e250;
}
let _e252 = phi_3544_;
param_64 = _e252;
let _e254 = given.uHue;
param_65 = _e254;
let _e255 = hueShift_f((&param_64), (&param_65));
param_66 = _e255;
let _e256 = grade_f((&param_66));
let _e258 = given.uTime;
param_67 = (_e230 + vec2((fract(_e258) * 91.7f)));
let _e263 = hash21_f((&param_67));
let _e268 = clamp((_e256 + vec3(((_e263 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e268.x, _e268.y, _e268.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
