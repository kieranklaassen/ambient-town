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
var<private> gRo: vec3<f32>;
var<private> clMid: vec3<f32>;
var<private> clStretch: vec3<f32>;
var<private> clBall: f32;
var<private> clFat: f32;
var<private> clWide: f32;
var<private> clMine: f32;
var<private> clS: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e230 = (*p);
(*p) = fract((_e230 * vec2<f32>(105.354f, 406.228f)));
let _e233 = (*p);
let _e234 = (*p);
let _e237 = (*p);
(*p) = (_e237 + vec2(dot(_e233, (_e234 + vec2<f32>(47.04f, 47.04f)))));
let _e241 = (*p)[0u];
let _e243 = (*p)[1u];
return fract((_e241 * _e243));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e230 = (*c);
let _e238 = (*c)[2u];
let _e242 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e230.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e242)) * _e238);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e232 = (*c_1);
let _e237 = (*c_1);
let _e243 = (*c_1)[2u];
let _e245 = (*c_1)[1u];
let _e248 = mix(vec4<f32>(_e232.z, _e232.y, -1f, 0.6666667f), vec4<f32>(_e237.y, _e237.z, 0f, -0.33333334f), vec4(step(_e243, _e245)));
q = _e248;
let _e251 = (*c_1)[0u];
let _e256 = (*c_1)[0u];
let _e261 = q[0u];
let _e262 = (*c_1)[0u];
r = mix(vec4<f32>(_e248.x, _e248.y, _e248.w, _e251), vec4<f32>(_e256, _e248.y, _e248.z, _e248.x), vec4(step(_e261, _e262)));
let _e267 = r[0u];
let _e269 = r[3u];
let _e271 = r[1u];
let _e273 = (_e267 - min(_e269, _e271));
let _e275 = r[2u];
let _e276 = r[3u];
let _e277 = r[1u];
let _e284 = r[0u];
let _e287 = r[0u];
return vec3<f32>(abs((_e275 + ((_e276 - _e277) / ((6f * _e273) + 0.000001f)))), (_e273 / (_e284 + 0.000001f)), _e287);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_2429_: bool;
let _e234 = given.uCalm;
let _e235 = (_e234 <= 0f);
phi_2429_ = _e235;
if _e235 {
let _e237 = given.uPull;
phi_2429_ = (_e237 <= 0f);
}
let _e240 = phi_2429_;
if _e240 {
let _e241 = (*c_2);
return _e241;
}
let _e242 = (*c_2);
param = _e242;
let _e243 = gradeToHsv_f((&param));
h = _e243;
let _e245 = given.uArcMid;
let _e247 = given.uArcWide;
let _e249 = h[0u];
let _e257 = h[1u];
let _e260 = h[2u];
param_1 = vec3<f32>(fract((_e245 + (_e247 * sin((6.2831855f * (_e249 - 0.32f)))))), (_e257 * 0.9f), _e260);
let _e262 = gradeToRgb_f((&param_1));
let _e263 = (*c_2);
let _e265 = given.uPull;
(*c_2) = mix(_e263, _e262, vec3(_e265));
let _e268 = (*c_2);
let _e270 = (*c_2);
(*c_2) = mix(_e270, vec3(dot(_e268, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e234));
let _e274 = min(_e234, 0.5f);
let _e275 = (*c_2);
return ((_e275 * (1f - (0.2f * _e274))) + vec3((0.024f * _e274)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e231 = (*turn);
let _e232 = (_e231 * 6.2831855f);
let _e233 = cos(_e232);
let _e234 = (*c_3);
let _e236 = (*c_3);
let _e241 = (*c_3);
return (((_e234 * _e233) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e236) * sin(_e232))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e241)) * (1f - _e233)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e230 = (*c_4);
return dot(_e230, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_2790_: f32;
var phi_2791_: vec3<f32>;
var phi_2792_: f32;
let _e234 = (*c_5);
let _e238 = given.uTouch[0u];
(*c_5) = (min(_e234, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e238)));
let _e242 = (*c_5);
let _e245 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e242, vec3((1f + (select(1.1f, 0.7f, (_e245 < 0f)) * _e245)))), vec3<f32>(0f, 0f, 0f));
let _e253 = (*c_5);
param_2 = _e253;
let _e254 = worldLight_f((&param_2));
let _e257 = given.uTouch[3u];
phi_2790_ = _e254;
if (_e257 > 0f) {
let _e259 = (*c_5);
(*c_5) = max((_e259 + vec3((_e257 * (1f - (2f * min(_e254, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e267 = (*c_5);
param_3 = _e267;
let _e268 = worldLight_f((&param_3));
phi_2790_ = _e268;
}
let _e270 = phi_2790_;
let _e272 = given.uToned;
if (_e272 > 0f) {
let _e274 = clamp(_e270, 0f, 1f);
if (_e274 < 0.5f) {
let _e278 = given.uTones[0i];
let _e281 = given.uTones[1i];
phi_2791_ = mix(_e278, _e281, vec3(smoothstep(0f, 0.5f, _e274)));
} else {
let _e287 = given.uTones[1i];
let _e290 = given.uTones[2i];
phi_2791_ = mix(_e287, _e290, vec3(smoothstep(0.5f, 1f, _e274)));
}
let _e295 = phi_2791_;
let _e296 = (*c_5);
(*c_5) = mix(_e296, _e295, vec3(_e272));
}
let _e299 = (*c_5);
param_4 = _e299;
let _e300 = worldLight_f((&param_4));
let _e302 = (*c_5);
let _e305 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e300), _e302, vec3((1f + (select(1.2f, 1f, (_e305 < 0f)) * _e305)))), vec3<f32>(0f, 0f, 0f));
let _e315 = given.uMist[3u];
if (_e315 > 0f) {
let _e318 = (*p_1)[1u];
let _e320 = clamp((0.5f + _e318), 0f, 1f);
let _e322 = given.uMistFrom;
if (_e322 < 0f) {
phi_2792_ = mix(1f, (1f - _e320), -(_e322));
} else {
phi_2792_ = mix(1f, _e320, _e322);
}
let _e329 = phi_2792_;
let _e330 = (*c_5);
let _e332 = given.uMist;
(*c_5) = mix(_e330, _e332.xyz, vec3(clamp((_e315 * mix(1f, (1.4f * _e329), abs(_e322))), 0f, 1f)));
}
let _e341 = (*c_5);
let _e343 = given.uEdge;
let _e344 = (*p_1);
return (_e341 * (1f - (_e343 * smoothstep(0.3f, 1.05f, length((_e344 * vec2<f32>(0.8f, 1.1f)))))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e230 = (*x);
let _e232 = (clamp(_e230, 0f, 1f) * 15f);
let _e234 = i32(floor(_e232));
let _e237 = given.uBands[_e234];
let _e242 = given.uBands[min((_e234 + 1i), 15i)];
return mix(_e237, _e242, fract(_e232));
}
fn clWhere_f(p_2: ptr<function, vec3<f32>>) -> f32 {
var phi_2608_: vec3<f32>;
var phi_2609_: f32;
let _e232 = given.uOwn[6i];
let _e233 = (_e232 > 0f);
if _e233 {
let _e234 = (*p_2);
let _e236 = (_e234.xy - vec2<f32>(1.5708f, 0f));
phi_2608_ = vec3<f32>(_e236.x, _e236.y, 0f);
} else {
let _e240 = (*p_2);
let _e241 = clMid;
let _e243 = clStretch;
phi_2608_ = ((_e240 - _e241) / _e243);
}
let _e246 = phi_2608_;
let _e247 = length(_e246);
if _e233 {
phi_2609_ = ((3f * _e232) - _e247);
} else {
let _e250 = clBall;
phi_2609_ = (_e247 - _e250);
}
let _e253 = phi_2609_;
return _e253;
}
fn clBend_f(q_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var w: vec2<f32>;
var v: vec2<f32>;
var phi_2606_: vec2<f32>;
var phi_2607_: vec2<f32>;
let _e234 = given.uOwn[2i];
if (_e234 == 0f) {
let _e236 = (*q_1);
return _e236;
}
let _e239 = (*q_1)[2u];
let _e241 = gRo[2u];
let _e243 = ((0.2f * _e234) * (_e239 - _e241));
let _e244 = (_e234 > 0f);
if _e244 {
phi_2606_ = vec2<f32>(_e243, (_e243 + 1.5708f));
} else {
let _e247 = (*q_1);
let _e251 = (*q_1)[0u];
phi_2606_ = ((_e247.yz * vec2<f32>(0.73f, 0.61f)) + vec2<f32>((_e251 * 0.31f), 2.1f));
}
let _e256 = phi_2606_;
let _e257 = sin(_e256);
w = _e257;
let _e258 = (*q_1);
v = (_e258.xy - vec2<f32>(1.5708f, 0f));
if _e244 {
let _e262 = v[0u];
let _e267 = v[1u];
let _e269 = w[0u];
let _e272 = w[1u];
phi_2607_ = ((vec2<f32>(1.5708f, 0f) + (_e257.yx * _e262)) + (vec2<f32>(-(_e269), _e272) * _e267));
} else {
let _e276 = (*q_1);
phi_2607_ = (_e276.xy - (_e257 * (_e234 * 0.75f)));
}
let _e282 = phi_2607_;
(*q_1)[0u] = _e282.x;
(*q_1)[1u] = _e282.y;
let _e287 = (*q_1);
return _e287;
}
fn mapd_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var param_5: vec3<f32>;
var c_6: vec3<f32>;
var param_6: vec3<f32>;
var phi_2610_: f32;
var phi_2611_: f32;
let _e233 = (*p_3);
let _e234 = (*p_3);
param_5 = _e234;
let _e235 = clBend_f((&param_5));
(*p_3) = _e235;
let _e236 = (*p_3);
let _e237 = cos(_e236);
c_6 = _e237;
let _e238 = (*p_3);
let _e240 = ((_e238 * 0.5f) + vec3<f32>(1f, 0.3f, 2f));
let _e241 = (*p_3);
let _e250 = clFat;
let _e254 = given.uLow;
let _e258 = clWide;
let _e262 = (max(((abs(dot(sin(_e241), _e237.yzx)) - (0.07f * _e250)) - (0.16f * _e254)), (abs(dot(sin(_e240), cos(_e240.zxy))) - (0.3f * _e258))) * 0.55f);
let _e265 = given.uOwn[1i];
phi_2610_ = _e262;
if (_e265 > 0f) {
let _e267 = c_6;
let _e268 = abs(_e267);
c_6 = max(_e268, _e268.yzx);
let _e272 = c_6[0u];
let _e274 = c_6[1u];
let _e276 = c_6[2u];
let _e279 = clFat;
phi_2610_ = mix(_e262, (((min(_e272, min(_e274, _e276)) - (0.16f * _e279)) - (0.12f * _e254)) * 0.8f), _e265);
}
let _e287 = phi_2610_;
let _e290 = given.uOwn[6i];
phi_2611_ = _e287;
if (_e290 != 0f) {
param_6 = _e233;
let _e292 = clWhere_f((&param_6));
phi_2611_ = max(_e287, _e292);
}
let _e295 = phi_2611_;
let _e296 = gRo;
return max(_e295, (0.4f - length((_e233 - _e296))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e230 = (*light);
(*light) = max(_e230, vec3<f32>(0f, 0f, 0f));
let _e232 = (*light);
let _e233 = (*light);
let _e237 = (*light);
(*light) = ((_e232 * (vec3<f32>(1f, 1f, 1f) + (_e233 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e237));
let _e240 = (*light);
return pow(_e240, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e230 = (*a);
let _e231 = cos(_e230);
let _e232 = (*a);
let _e233 = sin(_e232);
return mat2x2<f32>(vec2<f32>(_e231, -(_e233)), vec2<f32>(_e233, _e231));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var pr: vec2<f32>;
var param_7: f32;
var param_8: vec2<f32>;
var q_2: vec3<f32>;
var param_9: vec3<f32>;
var s: vec3<f32>;
var c2_: vec3<f32>;
var m: vec3<f32>;
var param_10: vec3<f32>;
var light_1: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var pos: vec3<f32>;
var n: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: f32;
var param_20: vec3<f32>;
var param_21: f32;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var phi_2612_: f32;
var phi_2613_: f32;
var phi_2614_: f32;
var phi_2615_: f32;
var phi_2616_: vec3<f32>;
var phi_2617_: vec3<f32>;
var phi_2618_: f32;
var phi_2665_: f32;
var phi_2657_: f32;
var phi_2732_: f32;
var phi_2751_: vec3<f32>;
var phi_2731_: f32;
var phi_2728_: i32;
var phi_2733_: f32;
var phi_2734_: f32;
var phi_2735_: f32;
var phi_2740_: f32;
var phi_2743_: f32;
var phi_2744_: f32;
var phi_2779_: vec3<f32>;
var phi_2778_: vec3<f32>;
var phi_2625_: f32;
var phi_2629_: f32;
var phi_2624_: f32;
var phi_2619_: i32;
var phi_2634_: f32;
var phi_2626_: f32;
var phi_2641_: f32;
var phi_2637_: bool;
var phi_2633_: f32;
var local: f32;
var phi_2636_: bool;
var local_1: f32;
var local_2: f32;
var phi_2646_: vec3<f32>;
var phi_2647_: vec3<f32>;
var local_3: f32;
var local_4: f32;
var phi_2669_: vec3<f32>;
var phi_2671_: vec3<f32>;
var local_5: f32;
var phi_2677_: vec3<f32>;
var phi_2692_: vec3<f32>;
var phi_2689_: f32;
var phi_2682_: vec3<f32>;
var phi_2681_: vec3<f32>;
var phi_2723_: vec3<f32>;
var phi_2694_: vec3<f32>;
var phi_2691_: vec3<f32>;
var phi_2688_: f32;
var local_6: f32;
var local_7: f32;
var phi_2705_: vec3<f32>;
var phi_2704_: vec3<f32>;
var local_8: f32;
var local_9: f32;
var phi_2708_: f32;
var local_10: f32;
var phi_2727_: vec3<f32>;
var phi_2726_: f32;
var phi_2725_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e256 = given.uVar;
let _e260 = given.uOwn[0i];
let _e264 = given.uOwn[1i];
let _e269 = given.uOwn[2i];
let _e274 = given.uOwn[3i];
let _e279 = given.uOwn[4i];
let _e284 = given.uOwn[5i];
let _e289 = given.uOwn[6i];
let _e294 = given.uOwn[7i];
let _e296 = (((((((abs(_e260) + abs(_e264)) + abs(_e269)) + abs(_e274)) + abs(_e279)) + abs(_e284)) + abs(_e289)) + abs(_e294));
let _e297 = max(_e274, 0f);
let _e299 = max(-(_e274), 0f);
let _e301 = max(-(_e289), 0f);
let _e302 = max(_e294, 0f);
let _e304 = max(-(_e294), 0f);
clMine = clamp((5f * _e296), 0f, 1f);
if (_e260 == 0f) {
phi_2612_ = 1f;
} else {
phi_2612_ = exp2((0.95f * _e260));
}
let _e311 = phi_2612_;
clS = (_e311 * (1f + (1.2f * _e301)));
let _e315 = (_e264 < 0f);
if _e315 {
phi_2613_ = (1f - (5f * _e264));
} else {
phi_2613_ = 1f;
}
let _e319 = phi_2613_;
let _e320 = (_e284 == 0f);
if _e320 {
phi_2614_ = 1f;
} else {
phi_2614_ = mix(1f, exp2((1.5f * _e284)), 0.4f);
}
let _e325 = phi_2614_;
clWide = (_e319 * _e325);
if _e320 {
phi_2615_ = 1f;
} else {
phi_2615_ = exp2((select(1.8f, 1.5f, (_e284 > 0f)) * _e284));
}
let _e332 = phi_2615_;
clFat = _e332;
if (_e279 == 0f) {
phi_2616_ = vec3<f32>(1f, 1f, 1f);
} else {
phi_2616_ = exp2((vec3<f32>(0.5f, 0.35f, -1f) * _e279));
}
let _e337 = phi_2616_;
clStretch = _e337;
let _e339 = given.uTravel;
let _e348 = vec3<f32>((1.5707964f + (0.3f * sin((_e339 * 0.465f)))), (0.3f * cos((_e339 * 0.345f))), (_e339 * 1.5f));
gRo = _e348;
let _e350 = given.uTime;
let _e361 = normalize(vec3<f32>(sin((0.35f * sin((_e350 * 0.09f)))), sin((0.22f * sin(((_e350 * 0.07f) + 1f)))), 1f));
let _e363 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e361));
let _e364 = cross(_e361, _e363);
param_7 = (0.3f * sin((_e350 * 0.05f)));
let _e368 = rot_f((&param_7));
let _e369 = (*p_4);
pr = (_e368 * _e369);
let _e373 = pr[0u];
let _e377 = pr[1u];
let _e380 = normalize((((_e361 * 0.7f) + (_e363 * _e373)) + (_e364 * _e377)));
let _e382 = clS;
let _e384 = clStretch;
clMid = (_e348 + (((_e361 * 8f) * _e382) * _e384));
let _e387 = clS;
clBall = ((3.1f * _e387) / max(_e301, 0.04f));
let _e391 = (_e296 > 0f);
phi_2617_ = _e380;
if _e391 {
let _e392 = clS;
let _e393 = clStretch;
phi_2617_ = (_e380 * (_e393 * _e392));
}
let _e397 = phi_2617_;
if _e391 {
phi_2618_ = (1f / length(_e397));
} else {
phi_2618_ = 1f;
}
let _e401 = phi_2618_;
let _e404 = given.uKind[3i];
let _e406 = (*p_4);
let _e410 = (mix(_e404, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (1.5f - (0.5f * length(_e406))));
let _e412 = given.uHits;
let _e415 = (1.5f + ((1f - _e412) * 14f));
let _e417 = given.uCue;
let _e420 = (1.5f + ((1f - _e417) * 22f));
let _e421 = (_e301 > 0f);
phi_2665_ = _e420;
phi_2657_ = _e415;
if _e421 {
let _e422 = (4f * _e301);
phi_2665_ = (_e420 + _e422);
phi_2657_ = (_e415 + _e422);
}
let _e426 = phi_2665_;
let _e428 = phi_2657_;
if !((_e256 > 0.5f)) {
let _e431 = gl_FragCoord_1[0u];
let _e434 = given.uRes[1u];
let _e436 = gl_FragCoord_1[1u];
let _e438 = gl_FragCoord_1;
param_8 = vec4<f32>(_e431, (_e434 - _e436), _e438.z, _e438.w).xy;
let _e444 = hash21_f((&param_8));
let _e446 = (0.7f + (0.05f * _e444));
phi_2732_ = _e446;
if _e421 {
phi_2732_ = (_e446 + (4.2f * _e301));
}
let _e450 = phi_2732_;
let _e454 = given.uLow;
let _e457 = clFat;
let _e458 = ((0.05f + (0.15f * _e454)) * _e457);
phi_2751_ = vec3<f32>(0f, 0f, 0f);
phi_2731_ = _e450;
phi_2728_ = 0i;
loop {
let _e460 = phi_2751_;
let _e462 = phi_2731_;
let _e464 = phi_2728_;
phi_2778_ = _e460;
if (_e464 < 52i) {
let _e467 = (_e348 + (_e397 * _e462));
param_9 = _e467;
let _e468 = clBend_f((&param_9));
q_2 = _e468;
let _e469 = sin(_e468);
s = _e469;
let _e470 = cos(_e468);
c2_ = ((_e470 * vec3<f32>(1f, 0.2675f, -0.5048f)) - (_e469 * vec3<f32>(0f, 0.9636f, 0.8632f)));
let _e477 = c2_[0u];
let _e479 = c2_[1u];
let _e482 = c2_[2u];
let _e484 = (((_e477 + _e479) + _e482) * 0.8f);
phi_2733_ = _e484;
if _e315 {
phi_2733_ = (_e484 * (1f + _e264));
}
let _e488 = phi_2733_;
let _e490 = length(vec2<f32>(dot(_e469, _e470.yzx), _e488));
phi_2734_ = _e490;
if (_e264 > 0f) {
let _e492 = (_e470 * _e470);
m = (_e492 + _e492.yzx);
let _e496 = m[0u];
let _e498 = m[1u];
let _e500 = m[2u];
phi_2734_ = mix(_e490, sqrt((min(_e496, min(_e498, _e500)) + 0.000001f)), _e264);
}
let _e507 = phi_2734_;
let _e510 = (abs((_e507 - _e458)) * 0.5f);
phi_2735_ = _e510;
if _e391 {
phi_2735_ = (_e510 * _e401);
}
let _e513 = phi_2735_;
let _e517 = max((_e513 * 0.9f), (0.035f + (_e462 * 0.008f)));
let _e526 = (((_e513 * 60f) * ((1f + (1.6f * _e302)) - (0.72f * _e304))) / (1f + (_e462 * 0.14f)));
let _e529 = (1f + ((_e513 * _e513) * 90f));
let _e542 = ((1f / (1f + ((_e526 * _e526) * _e526))) + (((0.06f / _e529) * (1f / _e529)) * ((1f - (0.8f * _e302)) + (1.5f * _e304))));
phi_2740_ = _e542;
if (_e284 > 0f) {
phi_2740_ = (_e542 + ((0.1f * _e284) * step(_e507, _e458)));
}
let _e549 = phi_2740_;
phi_2743_ = _e549;
if (_e289 != 0f) {
param_10 = _e467;
let _e551 = clWhere_f((&param_10));
phi_2743_ = (_e549 * (1f - smoothstep(-0.25f, 0.35f, _e551)));
}
let _e556 = phi_2743_;
let _e559 = given.uLoop;
let _e570 = s[1u];
let _e576 = abs(((4f * fract((((_e462 * 0.045f) + _e559) + (0.07f * _e570)))) - 2f));
let _e579 = given.uKind[0i];
let _e582 = given.uKind[1i];
let _e589 = mix(mix(_e579, _e582, vec3(clamp(_e576, 0f, 1f))), _e404, vec3(clamp((_e576 - 1f), 0f, 1f)));
let _e592 = clMine;
let _e596 = q_2[1u];
let _e601 = (fract(((_e596 * 0.07957747f) + 0.5f)) * 2f);
let _e603 = given.uMid;
let _e607 = given.uHigh;
let _e610 = mix(mix(_e454, _e603, clamp(_e601, 0f, 1f)), _e607, clamp((_e601 - 1f), 0f, 1f));
let _e612 = given.uLevel;
let _e623 = (1f / (1f + ((_e462 * _e462) * 0.016f)));
let _e626 = (((_e556 * _e517) * _e623) * _e623);
phi_2744_ = _e626;
if _e421 {
phi_2744_ = (_e626 * (1f + (4f * _e301)));
}
let _e631 = phi_2744_;
let _e634 = (_e460 + (mix((vec3<f32>(0.5f, 0.42f, 0.52f) + (vec3<f32>(0.5f, 0.4f, 0.48f) * cos((((vec3<f32>(1f, 0.9f, 0.8f) * ((_e462 * 0.07f) + _e559)) + vec3<f32>(0.52f, 0.3f, 0.12f)) * 6.2831855f)))), ((_e589 * _e589) * 1.25f), vec3(_e592)) * ((((0.14f + (0.85f * _e612)) + ((1.7f * _e610) * _e610)) + (2f * _e297)) * _e631)));
phi_2779_ = _e634;
if ((_e412 + _e417) > 0.02f) {
let _e636 = ((_e462 - _e428) * 1.3f);
let _e637 = (_e462 - _e426);
phi_2779_ = (_e634 + (vec3<f32>(1f, 0.8f, 0.75f) * ((1.5f * _e631) * ((_e412 / (1f + (((_e636 * _e636) * _e636) * _e636))) + (_e417 / (1f + (((_e637 * _e637) * _e637) * _e637)))))));
}
let _e654 = phi_2779_;
let _e655 = (_e462 + _e517);
local_11 = _e654;
local_12 = _e655;
if (_e655 > 20f) {
phi_2778_ = _e654;
break;
}
continue;
} else {
break;
}
continuing {
let _e1191 = local_11;
phi_2751_ = _e1191;
let _e1194 = local_12;
phi_2731_ = _e1194;
phi_2728_ = (_e464 + 1i);
}
}
let _e659 = phi_2778_;
if _e391 {
let _e660 = (_e659 * 2.6f);
light_1 = _e660;
let _e662 = light_1[0u];
let _e664 = light_1[1u];
let _e666 = light_1[2u];
let _e668 = max(_e662, max(_e664, _e666));
let _e669 = (*p_4);
let _e670 = (*p_4);
let _e671 = dot(_e669, _e670);
let _e683 = given.uLevel;
let _e692 = given.uKind[0i];
let _e699 = (_e660 + (((((((_e404 * _e404) * ((1.1f * exp((_e671 * -7f))) + (0.4f * exp((_e671 * -1.6f))))) * (0.55f + (0.7f * _e683))) * exp((-1.4f * _e668))) + ((_e692 * _e692) * 0.15f)) - (_e660 * 0.25f)) * _e299));
let _e707 = mix(_e699, (_e410 * exp(((vec3((_e668 * 1.22f)) - _e699) * -1.5f))), vec3(_e297));
light_1 = _e707;
param_11 = _e707;
let _e708 = screenOf_f((&param_11));
return _e708;
}
param_12 = (_e659 * 2.6f);
let _e710 = screenOf_f((&param_12));
return _e710;
}
phi_2625_ = 0.02f;
if _e421 {
phi_2625_ = (0.02f + (4.7f * _e301));
}
let _e714 = phi_2625_;
phi_2629_ = 0f;
phi_2624_ = _e714;
phi_2619_ = 0i;
phi_2634_ = 1f;
loop {
let _e716 = phi_2629_;
let _e718 = phi_2624_;
let _e720 = phi_2619_;
let _e722 = phi_2634_;
local = _e718;
local_1 = _e718;
local_2 = _e718;
local_3 = _e718;
local_4 = _e718;
local_5 = _e718;
local_6 = _e718;
local_7 = _e718;
local_8 = _e718;
local_9 = _e718;
local_10 = _e718;
phi_2641_ = _e716;
phi_2637_ = false;
phi_2633_ = _e722;
if (_e720 < 72i) {
param_13 = (_e348 + (_e397 * _e718));
let _e726 = mapd_f((&param_13));
phi_2626_ = _e726;
if _e391 {
phi_2626_ = (_e726 * _e401);
}
let _e729 = phi_2626_;
let _e739 = (_e716 + ((exp((_e729 * -14f)) * min(_e729, 0.3f)) * exp((_e718 * -0.14f))));
local_13 = _e739;
local_15 = _e729;
if (_e729 < (0.002f * (1f + _e718))) {
phi_2641_ = _e739;
phi_2637_ = true;
phi_2633_ = _e729;
break;
}
if (_e718 > 26f) {
phi_2641_ = _e739;
phi_2637_ = false;
phi_2633_ = _e729;
break;
}
local_14 = (_e718 + (_e729 * 0.9f));
continue;
} else {
break;
}
continuing {
let _e1207 = local_13;
phi_2629_ = _e1207;
let _e1210 = local_14;
phi_2624_ = _e1210;
phi_2619_ = (_e720 + 1i);
let _e1214 = local_15;
phi_2634_ = _e1214;
}
}
let _e748 = phi_2641_;
let _e750 = phi_2637_;
let _e752 = phi_2633_;
let _e755 = local;
phi_2636_ = _e750;
if (((_e297 > 0f) && (_e755 < 26f)) && (_e752 < 0.1f)) {
phi_2636_ = true;
}
let _e761 = phi_2636_;
let _e763 = (_e748 * select(0.2f, 0.06f, _e761));
let _e765 = local_1;
let _e767 = (_e348 + (_e397 * _e765));
pos = _e767;
let _e769 = local_2;
let _e772 = (vec2<f32>(0.003f, -0.003f) * (1f + (_e769 * 0.25f)));
let _e773 = _e772.xyy;
param_14 = (_e767 + _e773);
let _e775 = mapd_f((&param_14));
let _e777 = _e772.yyx;
param_15 = (_e767 + _e777);
let _e779 = mapd_f((&param_15));
let _e782 = _e772.yxy;
param_16 = (_e767 + _e782);
let _e784 = mapd_f((&param_16));
let _e787 = _e772.xxx;
param_17 = (_e767 + _e787);
let _e789 = mapd_f((&param_17));
if _e391 {
phi_2646_ = (-(_e380) * 0.000000001f);
} else {
phi_2646_ = vec3<f32>(0f, 0f, 0f);
}
let _e795 = phi_2646_;
n = normalize((((((_e773 * _e775) + (_e777 * _e779)) + (_e782 * _e784)) + (_e787 * _e789)) + _e795));
phi_2647_ = _e397;
if _e391 {
let _e798 = n;
let _e799 = clStretch;
n = normalize((_e798 * _e799));
phi_2647_ = _e380;
}
let _e803 = phi_2647_;
let _e804 = n;
let _e809 = pow((1f - clamp(dot(_e804, -(_e803)), 0f, 1f)), 2.5f);
let _e811 = local_3;
let _e819 = local_4;
let _e826 = ((_e412 * exp(-(pow(((_e811 - _e428) * 1.1f), 2f)))) + (_e417 * exp(-(pow(((_e819 - _e426) * 0.7f), 2f)))));
let _e828 = given.uTone;
let _e830 = mix(vec3<f32>(1f, 0.6f, 0.2f), vec3<f32>(1f, 0.78f, 0.45f), vec3(_e828));
phi_2723_ = _e830;
phi_2694_ = vec3<f32>(0f, 0f, 0f);
phi_2691_ = vec3<f32>(0f, 0f, 0f);
phi_2688_ = 1f;
if _e761 {
phi_2669_ = (((_e348 + (_e361 * 3.2f)) + (_e364 * 0.5f)) - _e767);
if _e391 {
let _e846 = clS;
let _e848 = clStretch;
let _e852 = clS;
let _e853 = clStretch;
phi_2669_ = (((_e348 + (((((_e361 * (3.2f + (1.8f * _e301))) + (_e364 * (0.5f + (3.5f * _e301)))) - ((_e363 * 2.5f) * _e301)) * _e846) * _e848)) - _e767) / (_e853 * _e852));
}
let _e857 = phi_2669_;
let _e858 = length(_e857);
let _e861 = (_e857 / vec3((_e858 + 0.0001f)));
let _e862 = n;
let _e864 = clamp(dot(_e862, _e861), 0f, 1f);
let _e868 = pow(clamp(dot(reflect(_e803, _e862), _e861), 0f, 1f), 24f);
let _e870 = given.uLevel;
param_18 = (_e767 + (_e862 * 0.25f));
let _e879 = mapd_f((&param_18));
let _e882 = clamp((0.3f + (_e879 * 3.2f)), 0f, 1f);
let _e884 = pos[1u];
param_19 = fract(((_e884 * 0.07957747f) + 0.5f));
let _e889 = band_f((&param_19));
let _e892 = given.uKind[0i];
let _e895 = given.uKind[1i];
let _e896 = pos[1u];
let _e899 = pos[2u];
phi_2692_ = vec3<f32>(0f, 0f, 0f);
phi_2689_ = 1f;
phi_2682_ = _e830;
phi_2681_ = vec3<f32>(1f, 0.68f, 0.24f);
if _e391 {
let _e911 = given.uKind[2i];
let _e913 = pos[0u];
let _e920 = mix(mix(_e892, _e895, vec3((0.5f + (0.5f * sin(((_e896 * 0.7f) + (0.5f * sin((_e899 * 0.6f))))))))), _e911, vec3((0.6f * smoothstep(0.3f, 0.9f, sin(((_e913 * 0.8f) + 1f))))));
phi_2677_ = _e920;
if (_e302 > 0f) {
if (_e269 != 0f) {
param_20 = _e767;
let _e923 = clBend_f((&param_20));
phi_2671_ = _e923;
} else {
phi_2671_ = _e767;
}
let _e925 = phi_2671_;
let _e944 = local_5;
phi_2677_ = (_e920 * (1f - (((0.5f * _e302) * smoothstep(-0.2f, 0.9f, sin(((26f * dot(sin(((_e925 * 0.5f) + vec3<f32>(1f, 0.3f, 2f))), cos(((_e925.zxy * 0.5f) + vec3<f32>(2f, 1f, 0.3f))))) + (1.5f * sin(dot(_e925, vec3<f32>(1.3f, 0.7f, 0.9f)))))))) * clamp((1.3f - (0.07f * _e944)), 0f, 1f))));
}
let _e952 = phi_2677_;
let _e955 = clMine;
let _e957 = mix(vec3<f32>(1f, 0.68f, 0.24f), ((_e952 * _e952) * 1.5f), vec3(_e955));
let _e960 = clMine;
phi_2692_ = _e957;
phi_2689_ = _e882;
phi_2682_ = mix(_e830, (mix(_e404, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.25f), vec3(_e960));
phi_2681_ = _e957;
}
let _e964 = phi_2692_;
let _e966 = phi_2689_;
let _e968 = phi_2682_;
let _e970 = phi_2681_;
let _e971 = (_e970 * _e968);
phi_2723_ = _e968;
phi_2694_ = (((((_e971 * ((0.5f + (1.8f * _e870)) / (0.5f + ((_e858 * _e858) * 0.16f)))) * _e882) * (((0.6f * _e864) * _e864) + (1.6f * _e868))) + (((_e971 * _e809) * _e882) * (0.05f + ((0.5f * _e889) * _e889)))) + (((vec3<f32>(1f, 0.75f, 0.4f) * _e826) * (((0.03f + ((0.5f * _e809) * _e809)) + (0.5f * _e868)) + (0.2f * _e864))) * _e882));
phi_2691_ = _e964;
phi_2688_ = _e966;
}
let _e998 = phi_2723_;
let _e1000 = phi_2694_;
let _e1002 = phi_2691_;
let _e1004 = phi_2688_;
phi_2704_ = _e1000;
if (_e391 && _e761) {
let _e1007 = pos[1u];
param_21 = fract(((_e1007 * 0.07957747f) + 0.5f));
let _e1012 = band_f((&param_21));
let _e1017 = clMine;
let _e1024 = (_e1000 + (((_e1002 * _e1004) * _e1004) * (0.02f + ((((0.3f * _e1012) * _e1012) * _e1017) * (1f - (0.6f * _e297))))));
let _e1031 = n;
let _e1041 = given.uLevel;
let _e1047 = mix(_e1024, ((_e1024 * 0.45f) + (((mix(_e1002, vec3<f32>(0.85f, 0.85f, 0.85f), vec3<f32>(0.35f, 0.35f, 0.35f)) * (0.12f + ((0.88f * _e1004) * _e1004))) * (0.1f + (0.95f * pow(clamp((0.5f + (0.5f * dot(_e1031, vec3<f32>(-0.46f, 0.74f, -0.49f)))), 0f, 1f), 1.6f)))) * (0.75f + (0.25f * _e1041)))), vec3(_e297));
phi_2705_ = _e1047;
if (_e304 > 0f) {
param_22 = (_e767 + (_e803 * 0.3f));
let _e1051 = mapd_f((&param_22));
let _e1054 = clamp((0.55f - (_e1051 * -2.2f)), 0f, 1f);
let _e1066 = local_6;
let _e1069 = local_7;
phi_2705_ = mix(_e1047, ((((_e1002 * ((0.16f + (0.5f * _e1041)) + ((0.7f * _e1012) * _e1012))) * (0.35f + ((1.5f * _e1054) * _e1054))) / vec3((1f + ((0.02f * _e1066) * _e1069)))) + (_e1047 * 0.35f)), vec3(_e304));
}
let _e1079 = phi_2705_;
phi_2704_ = _e1079;
}
let _e1081 = phi_2704_;
let _e1083 = local_8;
let _e1084 = -(_e1083);
let _e1086 = local_9;
let _e1092 = (_e1081 * exp(((_e1086 * -0.11f) * (1f - (0.75f * _e301)))));
phi_2727_ = _e1092;
phi_2726_ = _e763;
phi_2725_ = _e998;
if _e391 {
if _e761 {
phi_2708_ = (1f - exp((_e1084 * (0.085f - (0.07f * _e301)))));
} else {
phi_2708_ = 1f;
}
let _e1099 = phi_2708_;
let _e1100 = (*p_4);
let _e1101 = (*p_4);
let _e1102 = dot(_e1100, _e1101);
let _e1104 = local_10;
let _e1107 = exp(((_e1084 * _e1104) * 0.013f));
let _e1108 = (1f - _e1107);
let _e1116 = mix(_e1092, ((_e1092 * _e1107) + ((_e410 * _e1108) * (0.7f + (0.3f * _e1108)))), vec3(_e297));
let _e1129 = given.uLevel;
let _e1135 = given.uKind[0i];
let _e1145 = given.uKind[4i];
let _e1158 = clMine;
phi_2727_ = (mix(_e1116, ((_e1116 * 0.4f) + (((((_e404 * _e404) * ((1.2f * exp((_e1102 * -6f))) + (0.4f * exp((_e1102 * -1.5f))))) * (0.55f + (0.7f * _e1129))) + ((_e1135 * _e1135) * 0.12f)) * _e1099)), vec3(_e299)) * mix(vec3<f32>(1f, 1f, 1f), (_e1145 * 0.9f), vec3(clamp(((_e826 * _e297) * 0.9f), 0f, 1f))));
phi_2726_ = (_e763 * (1f - (0.85f * _e297)));
phi_2725_ = (_e998 * mix(vec3<f32>(1f, 1f, 1f), (_e1145 * vec3<f32>(0.8f, 1.2f, 2f)), vec3(_e1158)));
}
let _e1163 = phi_2727_;
let _e1165 = phi_2726_;
let _e1167 = phi_2725_;
let _e1171 = given.uLevel;
param_23 = (_e1163 + (((_e1167 * vec3<f32>(1f, 0.5f, 0.2f)) * _e1165) * ((0.2f + (0.6f * _e1171)) + (1.2f * _e826))));
let _e1178 = screenOf_f((&param_23));
return _e1178;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: f32;
var phi_2789_: f32;
let _e233 = given.uStand[0u];
param_24 = _e233;
let _e234 = rot_f((&param_24));
let _e235 = (*p_5);
(*p_5) = (_e234 * _e235);
let _e239 = given.uBend[0u];
if (_e239 > 1.5f) {
let _e241 = (6.2831855f / _e239);
let _e242 = (*p_5);
let _e243 = length(_e242);
if (_e243 > 0.00001f) {
let _e246 = (*p_5)[1u];
let _e248 = (*p_5)[0u];
phi_2789_ = atan2(_e246, _e248);
} else {
phi_2789_ = 0f;
}
let _e251 = phi_2789_;
let _e258 = abs(((_e251 - (floor((_e251 / _e241)) * _e241)) - (3.1415927f / _e239)));
(*p_5) = (vec2<f32>(cos(_e258), sin(_e258)) * _e243);
}
let _e265 = given.uBend[1u];
let _e267 = (*p_5);
let _e268 = (*p_5);
let _e273 = (*p_5);
(*p_5) = (_e273 * max(0.2f, (1f + ((0.55f * _e265) * dot(_e267, _e268)))));
let _e277 = given.uBend[2u];
let _e280 = (*p_5)[1u];
let _e283 = given.uTime;
let _e287 = (*p_5)[1u];
let _e295 = (*p_5)[0u];
let _e300 = (*p_5)[0u];
let _e309 = (*p_5);
(*p_5) = (_e309 + (vec2<f32>((sin(((_e280 * 9f) + (_e283 * 0.53f))) + (0.6f * sin(((_e287 * 21f) - (_e283 * 0.71f))))), (sin(((_e295 * 8f) - (_e283 * 0.47f))) + (0.6f * sin(((_e300 * 19f) + (_e283 * 0.67f)))))) * (0.02f * _e277)));
let _e311 = (*p_5);
let _e314 = given.uStand[3u];
let _e318 = given.uStand;
return ((_e311 / vec2(_e314)) + _e318.yz);
}
fn main_1() {
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec3<f32>;
var param_28: vec2<f32>;
var param_29: vec3<f32>;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: vec2<f32>;
var phi_2604_: vec2<f32>;
var phi_2605_: vec3<f32>;
let _e238 = gl_FragCoord_1[0u];
let _e241 = given.uRes[1u];
let _e243 = gl_FragCoord_1[1u];
let _e245 = gl_FragCoord_1;
let _e250 = vec4<f32>(_e238, (_e241 - _e243), _e245.z, _e245.w).xy;
let _e252 = given.uRes;
let _e256 = ((_e250 - (_e252 * 0.5f)) / vec2(_e241));
let _e258 = given.uSize;
let _e261 = (_e256 / vec2((0.5f + _e258)));
let _e263 = given.uWorld;
let _e264 = (_e263 > 0.5f);
phi_2604_ = _e261;
if _e264 {
param_25 = _e261;
let _e265 = worldStand_f((&param_25));
phi_2604_ = _e265;
}
let _e267 = phi_2604_;
param_26 = _e267;
let _e268 = render_f((&param_26));
let _e269 = max(_e268, vec3<f32>(0f, 0f, 0f));
phi_2605_ = _e269;
if _e264 {
param_27 = _e269;
param_28 = _e256;
let _e270 = worldColour_f((&param_27), (&param_28));
phi_2605_ = _e270;
}
let _e272 = phi_2605_;
param_29 = _e272;
let _e274 = given.uHue;
param_30 = _e274;
let _e275 = hueShift_f((&param_29), (&param_30));
param_31 = _e275;
let _e276 = grade_f((&param_31));
let _e278 = given.uTime;
param_32 = (_e250 + vec2((fract(_e278) * 91.7f)));
let _e283 = hash21_f((&param_32));
let _e288 = clamp((_e276 + vec3(((_e283 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e288.x, _e288.y, _e288.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
