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
var<private> moTurn: vec2<f32>;
var<private> moFront: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> moShade: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e233 = (*p);
(*p) = fract((_e233 * vec2<f32>(105.354f, 406.228f)));
let _e236 = (*p);
let _e237 = (*p);
let _e240 = (*p);
(*p) = (_e240 + vec2(dot(_e236, (_e237 + vec2<f32>(47.04f, 47.04f)))));
let _e244 = (*p)[0u];
let _e246 = (*p)[1u];
return fract((_e244 * _e246));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e233 = (*c);
let _e241 = (*c)[2u];
let _e245 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e233.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e245)) * _e241);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e235 = (*c_1);
let _e240 = (*c_1);
let _e246 = (*c_1)[2u];
let _e248 = (*c_1)[1u];
let _e251 = mix(vec4<f32>(_e235.z, _e235.y, -1f, 0.6666667f), vec4<f32>(_e240.y, _e240.z, 0f, -0.33333334f), vec4(step(_e246, _e248)));
q = _e251;
let _e254 = (*c_1)[0u];
let _e259 = (*c_1)[0u];
let _e264 = q[0u];
let _e265 = (*c_1)[0u];
r = mix(vec4<f32>(_e251.x, _e251.y, _e251.w, _e254), vec4<f32>(_e259, _e251.y, _e251.z, _e251.x), vec4(step(_e264, _e265)));
let _e270 = r[0u];
let _e272 = r[3u];
let _e274 = r[1u];
let _e276 = (_e270 - min(_e272, _e274));
let _e278 = r[2u];
let _e279 = r[3u];
let _e280 = r[1u];
let _e287 = r[0u];
let _e290 = r[0u];
return vec3<f32>(abs((_e278 + ((_e279 - _e280) / ((6f * _e276) + 0.000001f)))), (_e276 / (_e287 + 0.000001f)), _e290);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3750_: bool;
let _e237 = given.uCalm;
let _e238 = (_e237 <= 0f);
phi_3750_ = _e238;
if _e238 {
let _e240 = given.uPull;
phi_3750_ = (_e240 <= 0f);
}
let _e243 = phi_3750_;
if _e243 {
let _e244 = (*c_2);
return _e244;
}
let _e245 = (*c_2);
param = _e245;
let _e246 = gradeToHsv_f((&param));
h = _e246;
let _e248 = given.uArcMid;
let _e250 = given.uArcWide;
let _e252 = h[0u];
let _e260 = h[1u];
let _e263 = h[2u];
param_1 = vec3<f32>(fract((_e248 + (_e250 * sin((6.2831855f * (_e252 - 0.32f)))))), (_e260 * 0.9f), _e263);
let _e265 = gradeToRgb_f((&param_1));
let _e266 = (*c_2);
let _e268 = given.uPull;
(*c_2) = mix(_e266, _e265, vec3(_e268));
let _e271 = (*c_2);
let _e273 = (*c_2);
(*c_2) = mix(_e273, vec3(dot(_e271, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e237));
let _e277 = min(_e237, 0.5f);
let _e278 = (*c_2);
return ((_e278 * (1f - (0.2f * _e277))) + vec3((0.024f * _e277)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e234 = (*turn);
let _e235 = (_e234 * 6.2831855f);
let _e236 = cos(_e235);
let _e237 = (*c_3);
let _e239 = (*c_3);
let _e244 = (*c_3);
return (((_e237 * _e236) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e239) * sin(_e235))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e244)) * (1f - _e236)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e233 = (*c_4);
return dot(_e233, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4253_: f32;
var phi_4254_: vec3<f32>;
var phi_4255_: f32;
let _e237 = (*c_5);
let _e241 = given.uTouch[0u];
(*c_5) = (min(_e237, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e241)));
let _e245 = (*c_5);
let _e248 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e245, vec3((1f + (select(1.1f, 0.7f, (_e248 < 0f)) * _e248)))), vec3<f32>(0f, 0f, 0f));
let _e256 = (*c_5);
param_2 = _e256;
let _e257 = worldLight_f((&param_2));
let _e260 = given.uTouch[3u];
phi_4253_ = _e257;
if (_e260 > 0f) {
let _e262 = (*c_5);
(*c_5) = max((_e262 + vec3((_e260 * (1f - (2f * min(_e257, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e270 = (*c_5);
param_3 = _e270;
let _e271 = worldLight_f((&param_3));
phi_4253_ = _e271;
}
let _e273 = phi_4253_;
let _e275 = given.uToned;
if (_e275 > 0f) {
let _e277 = clamp(_e273, 0f, 1f);
if (_e277 < 0.5f) {
let _e281 = given.uTones[0i];
let _e284 = given.uTones[1i];
phi_4254_ = mix(_e281, _e284, vec3(smoothstep(0f, 0.5f, _e277)));
} else {
let _e290 = given.uTones[1i];
let _e293 = given.uTones[2i];
phi_4254_ = mix(_e290, _e293, vec3(smoothstep(0.5f, 1f, _e277)));
}
let _e298 = phi_4254_;
let _e299 = (*c_5);
(*c_5) = mix(_e299, _e298, vec3(_e275));
}
let _e302 = (*c_5);
param_4 = _e302;
let _e303 = worldLight_f((&param_4));
let _e305 = (*c_5);
let _e308 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e303), _e305, vec3((1f + (select(1.2f, 1f, (_e308 < 0f)) * _e308)))), vec3<f32>(0f, 0f, 0f));
let _e318 = given.uMist[3u];
if (_e318 > 0f) {
let _e321 = (*p_1)[1u];
let _e323 = clamp((0.5f + _e321), 0f, 1f);
let _e325 = given.uMistFrom;
if (_e325 < 0f) {
phi_4255_ = mix(1f, (1f - _e323), -(_e325));
} else {
phi_4255_ = mix(1f, _e323, _e325);
}
let _e332 = phi_4255_;
let _e333 = (*c_5);
let _e335 = given.uMist;
(*c_5) = mix(_e333, _e335.xyz, vec3(clamp((_e318 * mix(1f, (1.4f * _e332), abs(_e325))), 0f, 1f)));
}
let _e344 = (*c_5);
let _e346 = given.uEdge;
let _e347 = (*p_1);
return (_e344 * (1f - (_e346 * smoothstep(0.3f, 1.05f, length((_e347 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e238 = (*p_2);
let _e239 = floor(_e238);
let _e240 = (*p_2);
let _e241 = fract(_e240);
f = ((_e241 * _e241) * (vec2<f32>(3f, 3f) - (_e241 * 2f)));
param_5 = _e239;
let _e246 = hash21_f((&param_5));
param_6 = (_e239 + vec2<f32>(1f, 0f));
let _e248 = hash21_f((&param_6));
let _e250 = f[0u];
param_7 = (_e239 + vec2<f32>(0f, 1f));
let _e253 = hash21_f((&param_7));
param_8 = (_e239 + vec2<f32>(1f, 1f));
let _e255 = hash21_f((&param_8));
let _e256 = f[0u];
let _e259 = f[1u];
return mix(mix(_e246, _e248, _e250), mix(_e253, _e255, _e256), _e259);
}
fn moBead_f(q_1: ptr<function, vec2<f32>>, d: ptr<function, f32>, turn_1: ptr<function, f32>) -> f32 {
let _e235 = (*q_1);
let _e236 = fwidth(_e235);
let _e239 = (*d);
let _e241 = ((length(_e236) * 0.7f) / max(_e239, 0.001f));
let _e243 = (_e241 * 11.459155f);
let _e247 = (*q_1)[1u];
let _e249 = (*q_1)[0u];
let _e252 = (*turn_1);
return mix(smoothstep((0.35f - _e243), (0.65f + _e243), (0.5f + (0.5f * cos((72f * (atan2(_e247, (_e249 + 0.0000001f)) + _e252)))))), 0.5f, smoothstep(0.25f, 0.6f, _e243));
}
fn fig_f(ra: ptr<function, f32>, rb: ptr<function, f32>, f_1: ptr<function, f32>) -> f32 {
let _e235 = (*ra);
let _e236 = (*rb);
let _e237 = (_e235 - _e236);
let _e238 = (*ra);
let _e239 = (*rb);
let _e240 = (_e238 + _e239);
let _e241 = fwidth(_e237);
let _e243 = (*f_1);
let _e247 = fwidth(_e240);
let _e249 = (*f_1);
let _e256 = (0.5f + (0.5f * cos((6.2831855f * _e237))));
let _e260 = (0.5f + (0.5f * cos((6.2831855f * _e240))));
return max(((_e256 * _e256) * smoothstep(0.75f, 0.2f, ((_e241 * 0.5f) / max(_e243, 0.0001f)))), ((_e260 * _e260) * smoothstep(0.75f, 0.2f, ((_e247 * 0.5f) / max(_e249, 0.0001f)))));
}
fn moSlope_f(r_1: ptr<function, vec2<f32>>) -> f32 {
var w: vec2<f32>;
let _e234 = (*r_1);
let _e235 = fwidth(_e234);
w = _e235;
let _e237 = w[0u];
let _e239 = w[1u];
return min(_e237, _e239);
}
fn moFig_f(ra_1: ptr<function, vec2<f32>>, rb_1: ptr<function, vec2<f32>>, f_2: ptr<function, f32>) -> f32 {
var dif: vec2<f32>;
var sum: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e239 = (*ra_1);
let _e240 = (*rb_1);
let _e241 = (_e239 - _e240);
dif = _e241;
let _e242 = (*ra_1);
let _e243 = (*rb_1);
let _e244 = (_e242 + _e243);
sum = _e244;
param_9 = _e241;
let _e245 = moSlope_f((&param_9));
let _e247 = (*f_2);
param_10 = _e244;
let _e251 = moSlope_f((&param_10));
let _e253 = (*f_2);
let _e258 = dif[0u];
let _e262 = (0.5f + (0.5f * cos((6.2831855f * _e258))));
let _e264 = sum[0u];
let _e268 = (0.5f + (0.5f * cos((6.2831855f * _e264))));
return max(((_e262 * _e262) * smoothstep(0.75f, 0.2f, ((_e245 * 0.5f) / max(_e247, 0.0001f)))), ((_e268 * _e268) * smoothstep(0.75f, 0.2f, ((_e251 * 0.5f) / max(_e253, 0.0001f)))));
}
fn rings_f(r_2: ptr<function, f32>, fw: ptr<function, f32>) -> f32 {
let _e234 = (*r_2);
let _e239 = (*fw);
let _e241 = clamp((3f * _e239), 0.05f, 0.5f);
let _e244 = given.uOwn[3i];
let _e248 = (0.62f - (0.2f * max(-(_e244), 0f)));
let _e252 = (*fw);
return mix(smoothstep((_e248 - _e241), (_e248 + _e241), (0.5f + (0.5f * cos((6.2831855f * _e234))))), 0.3f, smoothstep(0.3f, 0.6f, _e252));
}
fn moRing_f(q_2: ptr<function, vec2<f32>>, d_1: ptr<function, f32>, rows: ptr<function, f32>) -> vec2<f32> {
let _e237 = given.uOwn[4i];
let _e238 = max(_e237, 0f);
if (_e238 <= 0f) {
let _e240 = (*d_1);
let _e241 = (*rows);
return vec2((_e240 * _e241));
}
let _e245 = (*rows);
let _e251 = (*d_1);
let _e252 = (*rows);
let _e258 = (*q_2)[1u];
let _e260 = (*q_2)[0u];
let _e263 = (*q_2)[1u];
let _e265 = (*q_2)[0u];
return (vec2(((_e251 * _e252) * (1f - _e238))) + (vec2<f32>(atan2(_e258, (_e260 + 0.0000001f)), atan2(-(_e263), (0.0000001f - _e265))) * (floor(((((_e238 * _e238) * _e245) * 1.3f) + 0.5f)) * 0.15915494f)));
}
fn dots_f(u: ptr<function, vec2<f32>>, fw_1: ptr<function, f32>) -> f32 {
var c_6: vec2<f32>;
var phi_3935_: f32;
var phi_3930_: f32;
var phi_3934_: f32;
var phi_3933_: f32;
var phi_3932_: f32;
let _e235 = (*u);
c_6 = (vec2<f32>(0.5f, 0.5f) + (cos((_e235 * 6.2831855f)) * 0.5f));
let _e241 = c_6[0u];
let _e243 = c_6[1u];
let _e247 = given.uOwn[3i];
let _e254 = ((0.5f - (0.22f * max(-(_e247), 0f))) - (0.22f * max(_e247, 0f)));
let _e260 = given.uOwn[4i];
phi_3935_ = (0.2f + (0.14f * abs(_e247)));
phi_3930_ = (_e241 * _e243);
if (_e260 > 0f) {
let _e262 = c_6[0u];
let _e263 = c_6[1u];
phi_3935_ = mix(0.2f, 0.5f, _e260);
phi_3930_ = (_e262 * mix(_e263, 1f, _e260));
}
let _e268 = phi_3935_;
let _e270 = phi_3930_;
phi_3934_ = _e268;
phi_3933_ = _e270;
phi_3932_ = _e254;
if (_e260 < 0f) {
let _e272 = c_6[0u];
let _e274 = c_6[1u];
let _e278 = -(_e260);
phi_3934_ = mix(0.2f, 0.42f, _e278);
phi_3933_ = mix(_e270, (1f - ((1f - _e272) * (1f - _e274))), _e278);
phi_3932_ = (_e254 + (_e260 * -0.36f));
}
let _e284 = phi_3934_;
let _e286 = phi_3933_;
let _e288 = phi_3932_;
let _e289 = (*fw_1);
let _e291 = clamp((2.2f * _e289), 0.04f, 0.45f);
let _e295 = (*fw_1);
return mix(smoothstep((_e288 - _e291), (_e288 + _e291), _e286), _e284, smoothstep(0.3f, 0.6f, _e295));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e233 = (*a);
let _e234 = cos(_e233);
let _e235 = (*a);
let _e236 = sin(_e235);
return mat2x2<f32>(vec2<f32>(_e234, -(_e236)), vec2<f32>(_e236, _e234));
}
fn moBent_f(q_3: ptr<function, vec2<f32>>, e: ptr<function, f32>, R: ptr<function, f32>, own: ptr<function, f32>) -> vec2<f32> {
var phi_3937_: vec2<f32>;
var phi_3938_: vec2<f32>;
let _e238 = given.uOwn[5i];
phi_3937_ = vec2<f32>(0f, 0f);
if (_e238 < 0f) {
let _e240 = (*e);
let _e241 = (*R);
let _e243 = min((_e240 / _e241), 0.998f);
let _e244 = (*q_3);
let _e248 = sqrt((1f - (_e243 * _e243)));
let _e249 = (*q_3);
let _e255 = -(_e238);
let _e257 = (*q_3);
let _e261 = ((_e257 / vec2(max(length(_e244), 0.0001f))) * _e243);
let _e266 = clamp(dot(vec3<f32>(_e261.x, _e261.y, _e248), vec3<f32>(-0.5f, 0.55f, 0.67f)), 0f, 1f);
let _e275 = moShade;
moShade = (_e275 * mix(1f, ((0.08f + ((1.5f * _e266) * _e266)) + (0.25f * pow((1f - _e248), 3f))), _e255));
phi_3937_ = ((_e249 * ((asin(_e243) / max(_e243, 0.001f)) - 1f)) * _e255);
}
let _e278 = phi_3937_;
phi_3938_ = _e278;
if (_e238 > 0f) {
let _e281 = (*q_3)[0u];
let _e284 = (*q_3)[1u];
let _e286 = (*own);
let _e293 = given.uTravel;
let _e296 = (*own);
let _e298 = ((((_e281 * 9f) + (1.9f * sin(((_e284 * 2.6f) + (_e286 * 2.1f))))) + (_e293 * 0.11f)) + (_e296 * 1.7f));
let _e301 = (*q_3)[1u];
let _e303 = (*q_3)[0u];
let _e306 = (*own);
let _e324 = moShade;
moShade = (_e324 * mix(1f, (0.3f + (1.1f * clamp((0.5f + (0.5f * cos((_e298 + 0.7f)))), 0f, 1f))), _e238));
phi_3938_ = (_e278 + (vec2<f32>((0.034f * sin(_e298)), (0.02f * sin(((((_e301 * 6f) + (_e303 * 3f)) + (_e306 * 2f)) - (_e293 * 0.07f))))) * _e238));
}
let _e327 = phi_3938_;
return _e327;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e233 = (*light);
(*light) = max(_e233, vec3<f32>(0f, 0f, 0f));
let _e235 = (*light);
let _e236 = (*light);
let _e240 = (*light);
(*light) = ((_e235 * (vec3<f32>(1f, 1f, 1f) + (_e236 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e240));
let _e243 = (*light);
return pow(_e243, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn moCut_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var v: vec2<f32>;
var phi_3936_: f32;
let _e234 = (*q_4);
let _e235 = length(_e234);
let _e238 = given.uOwn[1i];
phi_3936_ = _e235;
if (_e238 > 0f) {
let _e240 = (*q_4);
let _e241 = (_e240 * vec2<f32>(1.35f, 0.8f));
let _e242 = (_e241 * _e241);
let _e243 = (_e242 * _e242);
v = (_e243 * _e243);
let _e246 = v[0u];
let _e248 = v[1u];
phi_3936_ = mix(_e235, pow(((_e246 + _e248) + 0.00000000000001f), 0.125f), _e238);
}
let _e254 = phi_3936_;
return _e254;
}
fn sheet_f(rd: ptr<function, vec3<f32>>, P: ptr<function, vec3<f32>>, ax: ptr<function, f32>, ay: ptr<function, f32>, t: ptr<function, f32>) -> vec2<f32> {
var phi_303_: bool;
let _e237 = (*ay);
let _e240 = moTurn[0u];
let _e242 = (*ax);
let _e245 = moTurn[1u];
let _e248 = normalize(vec3<f32>((sin(_e237) + _e240), (sin(_e242) + _e245), -1f));
let _e249 = (*P);
let _e251 = (*rd);
(*t) = (dot(_e249, _e248) / dot(_e251, _e248));
moFront = 1f;
let _e256 = given.uOwn[6i];
let _e257 = (_e256 != 0f);
phi_303_ = _e257;
if !(_e257) {
let _e261 = given.uOwn[1i];
phi_303_ = (_e261 != 0f);
}
let _e264 = phi_303_;
if _e264 {
let _e265 = (*rd);
moFront = smoothstep(0.015f, 0.2f, -(dot(_e265, _e248)));
let _e269 = (*P);
let _e271 = (*rd);
(*t) = min((dot(_e269, _e248) / min(dot(_e271, _e248), -0.012f)), 40f);
}
let _e276 = (*rd);
let _e277 = (*t);
let _e279 = (*P);
let _e280 = ((_e276 * _e277) - _e279);
let _e282 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e248));
return vec2<f32>(dot(_e280, _e282), dot(_e280, cross(_e248, _e282)));
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var P0_: vec3<f32>;
var P1_: vec3<f32>;
var P2_: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec3<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: f32;
var e01_: vec2<f32>;
var e12_: vec2<f32>;
var e02_: vec2<f32>;
var g0_: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var g1_: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var g2_: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var phi_3947_: f32;
var phi_3944_: f32;
var phi_3941_: f32;
var phi_1038_: bool;
var phi_3950_: f32;
var phi_3949_: f32;
var phi_3948_: f32;
var phi_3953_: f32;
var phi_3952_: f32;
var phi_3951_: f32;
var phi_3966_: f32;
var phi_3962_: f32;
var phi_3958_: f32;
var phi_3955_: f32;
var phi_3954_: f32;
var phi_3967_: f32;
var phi_3963_: f32;
var phi_3959_: f32;
var phi_1457_: bool;
var phi_4097_: f32;
var phi_4082_: f32;
var phi_4067_: f32;
var phi_4015_: f32;
var phi_4006_: f32;
var phi_3985_: f32;
var phi_3982_: vec2<f32>;
var phi_3981_: vec2<f32>;
var phi_3980_: vec2<f32>;
var phi_3988_: f32;
var phi_3991_: f32;
var phi_3993_: f32;
var phi_3992_: f32;
var phi_4059_: f32;
var phi_4056_: f32;
var phi_4057_: f32;
var phi_4054_: f32;
var phi_3994_: f32;
var phi_2068_: bool;
var phi_4113_: f32;
var phi_4110_: f32;
var phi_4107_: f32;
var phi_4049_: f32;
var phi_4046_: f32;
var phi_4043_: f32;
var phi_4104_: f32;
var phi_4089_: f32;
var phi_4074_: f32;
var phi_4111_: f32;
var phi_4108_: f32;
var phi_4105_: f32;
var phi_4102_: f32;
var phi_4087_: f32;
var phi_4072_: f32;
var phi_4224_: f32;
var phi_4251_: vec3<f32>;
var phi_4126_: f32;
var phi_4125_: f32;
var phi_4124_: f32;
var phi_4116_: f32;
var phi_4115_: f32;
var phi_4114_: f32;
var phi_4133_: vec3<f32>;
var phi_4223_: vec3<f32>;
let _e341 = given.uTravel;
let _e343 = given.uHits;
let _e345 = clamp((_e343 * 1.3f), 0f, 1f);
let _e346 = (*p_3);
let _e350 = normalize(vec3<f32>(_e346.x, _e346.y, 1.3f));
let _e355 = (_e341 * 0.07f);
P0_ = vec3<f32>((-0.34f + (0.08f * sin((_e341 * 0.05f)))), (0.02f + (0.06f * sin(_e355))), 1.3f);
P1_ = vec3<f32>((0.38f + (0.08f * cos((_e341 * 0.045f)))), (-0.02f + (0.06f * cos((_e341 * 0.06f)))), 1.42f);
P2_ = vec3<f32>((0.12f * sin(((_e341 * 0.04f) + 1f))), (0.07f * sin(((_e341 * 0.052f) + 2f))), 1.18f);
let _e379 = given.uLevel;
let _e380 = (0.04f * _e379);
let _e383 = given.uVar;
let _e384 = (_e383 > 0.5f);
phi_3947_ = (0.37f + _e380);
phi_3944_ = 0.5f;
phi_3941_ = 0.45f;
if _e384 {
let _e390 = (vec2<f32>(cos((_e341 * 0.13f)), sin((_e341 * 0.17f))) * 0.085f);
P0_[0u] = _e390.x;
P0_[1u] = _e390.y;
let _e396 = given.uCue;
let _e406 = (vec2<f32>(cos(((_e341 * 0.11f) + 2.1f)), sin(((_e341 * 0.15f) + 2.1f))) * (0.08f + (0.1f * _e396)));
P1_[0u] = _e406.x;
P1_[1u] = _e406.y;
let _e418 = (vec2<f32>(cos(((_e341 * 0.09f) + 4.2f)), sin(((_e341 * 0.12f) + 4.2f))) * 0.07f);
P2_[0u] = _e418.x;
P2_[1u] = _e418.y;
phi_3947_ = (0.3f + _e380);
phi_3944_ = 0.52f;
phi_3941_ = 0.4f;
}
let _e425 = phi_3947_;
let _e427 = phi_3944_;
let _e429 = phi_3941_;
let _e432 = given.uOwn[1i];
let _e434 = max(-(_e432), 0f);
let _e437 = given.uOwn[7i];
let _e439 = exp2((1.7f * _e437));
phi_1038_ = _e384;
if _e384 {
phi_1038_ = (_e437 != 0f);
}
let _e442 = phi_1038_;
if _e442 {
let _e444 = exp2((1.1f * _e437));
let _e445 = P0_;
let _e447 = (_e445.xy * _e444);
P0_[0u] = _e447.x;
P0_[1u] = _e447.y;
let _e452 = P1_;
let _e454 = (_e452.xy * _e444);
P1_[0u] = _e454.x;
P1_[1u] = _e454.y;
let _e459 = P2_;
let _e461 = (_e459.xy * _e444);
P2_[0u] = _e461.x;
P2_[1u] = _e461.y;
}
let _e468 = given.uOwn[2i];
phi_3950_ = _e425;
phi_3949_ = _e429;
phi_3948_ = _e427;
if (_e468 > 0f) {
let _e470 = P0_;
let _e475 = vec2(_e468);
let _e476 = mix(_e470.xy, (vec2<f32>(0.4f, -0.16f) + (_e470.yx * 0.5f)), _e475);
P0_[0u] = _e476.x;
P0_[1u] = _e476.y;
let _e481 = P1_;
let _e486 = mix(_e481.xy, (vec2<f32>(0.4f, -0.16f) + (_e481.yx * 0.5f)), _e475);
P1_[0u] = _e486.x;
P1_[1u] = _e486.y;
let _e491 = P2_;
let _e496 = mix(_e491.xy, (vec2<f32>(0.4f, -0.16f) + (_e491.yx * 0.7f)), _e475);
P2_[0u] = _e496.x;
P2_[1u] = _e496.y;
phi_3950_ = mix(_e425, (0.4f + _e380), _e468);
phi_3949_ = mix(_e429, 0.74f, _e468);
phi_3948_ = mix(_e427, 1f, _e468);
}
let _e506 = phi_3950_;
let _e508 = phi_3949_;
let _e510 = phi_3948_;
phi_3953_ = _e506;
phi_3952_ = _e510;
phi_3951_ = _e508;
if (_e468 < 0f) {
let _e512 = P1_;
let _e513 = _e512.xy;
let _e516 = -(_e468);
let _e517 = vec2(_e516);
let _e518 = mix(_e513, (vec2<f32>(-0.5f, -0.26f) + (_e513 * 0.3f)), _e517);
P1_[0u] = _e518.x;
P1_[1u] = _e518.y;
let _e523 = P0_;
let _e528 = mix(_e523.xy, (vec2<f32>(0.12f, 0.03f) + (_e523.yx * 0.4f)), _e517);
P0_[0u] = _e528.x;
P0_[1u] = _e528.y;
let _e533 = P2_;
let _e534 = _e533.xy;
let _e537 = mix(_e534, (vec2<f32>(0.46f, 0.22f) + (_e534 * 0.4f)), _e517);
P2_[0u] = _e537.x;
P2_[1u] = _e537.y;
phi_3953_ = mix(_e506, (0.2f + (0.02f * _e379)), _e516);
phi_3952_ = mix(_e510, 0.62f, _e516);
phi_3951_ = mix(_e508, 0.36f, _e516);
}
let _e548 = phi_3953_;
let _e550 = phi_3952_;
let _e552 = phi_3951_;
let _e553 = (_e434 > 0f);
phi_3966_ = _e548;
phi_3962_ = _e550;
phi_3958_ = _e552;
if _e553 {
let _e555 = P1_[2u];
P1_[2u] = mix(_e555, 1.3f, _e434);
let _e558 = P2_[2u];
P2_[2u] = mix(_e558, 1.3f, _e434);
let _e561 = exp2((5f * _e434));
phi_3966_ = (_e548 * _e561);
phi_3962_ = (_e550 * _e561);
phi_3958_ = (_e552 * _e561);
}
let _e566 = phi_3966_;
let _e568 = phi_3962_;
let _e570 = phi_3958_;
let _e573 = given.uOwn[6i];
let _e575 = (max(_e573, 0f) * 2.3f);
let _e577 = max(-(_e573), 0f);
let _e581 = (0.3f * sin((_e341 * 0.061f)));
let _e585 = (0.42f * sin(((_e341 * 0.047f) + 1f)));
phi_3955_ = _e585;
phi_3954_ = _e581;
if (_e573 != 0f) {
let _e589 = (1f - (0.75f * abs(_e573)));
phi_3955_ = (_e585 * _e589);
phi_3954_ = (_e581 * _e589);
}
let _e593 = phi_3955_;
let _e595 = phi_3954_;
moTurn = vec2<f32>((_e577 * -1.5f), _e575);
let _e599 = sin((_e341 * 0.09f));
param_11 = _e350;
let _e606 = P0_;
param_12 = _e606;
param_13 = (_e595 + (0.07f * _e599));
param_14 = (_e593 + (0.07f * cos((_e341 * 0.08f))));
let _e607 = sheet_f((&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
let _e608 = param_15;
let _e609 = moFront;
moTurn = vec2<f32>((_e577 * 1.5f), _e575);
let _e615 = (_e341 * 0.1f);
param_16 = _e350;
let _e619 = P1_;
param_17 = _e619;
param_18 = (_e595 - (0.07f * sin((_e355 + 2f))));
param_19 = (_e593 - (0.06f * sin(_e615)));
let _e620 = sheet_f((&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
let _e621 = param_20;
let _e622 = moFront;
moTurn = vec2<f32>((_e577 * 0.375f), _e575);
param_21 = _e350;
let _e635 = P2_;
param_22 = _e635;
param_23 = (_e595 + (0.06f * cos(((_e341 * 0.075f) + 4f))));
param_24 = (_e593 + (0.08f * sin(((_e341 * 0.063f) + 3f))));
let _e636 = sheet_f((&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
let _e637 = param_25;
let _e638 = moFront;
let _e639 = length(_e607);
let _e640 = length(_e620);
let _e641 = length(_e636);
phi_3967_ = _e641;
phi_3963_ = _e640;
phi_3959_ = _e639;
if (_e432 > 0f) {
param_26 = _e607;
let _e643 = moCut_f((&param_26));
param_27 = _e620;
let _e644 = moCut_f((&param_27));
param_28 = _e636;
let _e645 = moCut_f((&param_28));
phi_3967_ = _e645;
phi_3963_ = _e644;
phi_3959_ = _e643;
}
let _e647 = phi_3967_;
let _e649 = phi_3963_;
let _e651 = phi_3959_;
let _e654 = given.uRes[1u];
let _e655 = (1.5f / _e654);
let _e659 = (smoothstep(_e570, ((_e570 - 0.01f) - _e655), _e651) * _e609);
let _e663 = (smoothstep(_e568, ((_e568 - 0.01f) - _e655), _e649) * _e622);
let _e667 = (smoothstep(_e566, ((_e566 - 0.01f) - _e655), _e647) * _e638);
let _e669 = ((_e659 + _e663) + _e667);
let _e670 = (_e669 < 0.001f);
phi_1457_ = _e670;
if _e670 {
let _e673 = given.uOwn[3i];
phi_1457_ = (_e673 == 0f);
}
let _e676 = phi_1457_;
if _e676 {
let _e679 = given.uKind[0i];
let _e681 = abs((_e651 - _e570));
let _e688 = given.uKind[1i];
let _e690 = abs((_e649 - _e568));
let _e698 = given.uKind[2i];
let _e700 = abs((_e647 - _e566));
param_29 = (((((_e679 * exp((_e681 * -85f))) + (_e688 * exp((_e690 * -85f)))) + (_e698 * exp((_e700 * -85f)))) * 0.12f) * (0.4f + _e379));
let _e709 = screenOf_f((&param_29));
return _e709;
}
let _e712 = given.uOwn[5i];
let _e713 = (_e712 != 0f);
phi_4097_ = 1f;
phi_4082_ = 1f;
phi_4067_ = 1f;
phi_4015_ = _e641;
phi_4006_ = _e640;
phi_3985_ = _e639;
phi_3982_ = _e636;
phi_3981_ = _e620;
phi_3980_ = _e607;
if _e713 {
moShade = 1f;
param_30 = _e607;
param_31 = _e651;
param_32 = _e570;
param_33 = 0f;
let _e714 = moBent_f((&param_30), (&param_31), (&param_32), (&param_33));
let _e715 = (_e607 + _e714);
let _e716 = moShade;
moShade = 1f;
param_34 = _e620;
param_35 = _e649;
param_36 = _e568;
param_37 = 1f;
let _e717 = moBent_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e718 = (_e620 + _e717);
let _e719 = moShade;
moShade = 1f;
param_38 = _e636;
param_39 = _e647;
param_40 = _e566;
param_41 = 2f;
let _e720 = moBent_f((&param_38), (&param_39), (&param_40), (&param_41));
let _e721 = (_e636 + _e720);
let _e722 = moShade;
phi_4097_ = _e722;
phi_4082_ = _e719;
phi_4067_ = _e716;
phi_4015_ = length(_e721);
phi_4006_ = length(_e718);
phi_3985_ = length(_e715);
phi_3982_ = _e721;
phi_3981_ = _e718;
phi_3980_ = _e715;
}
let _e727 = phi_4097_;
let _e729 = phi_4082_;
let _e731 = phi_4067_;
let _e733 = phi_4015_;
let _e735 = phi_4006_;
let _e737 = phi_3985_;
let _e739 = phi_3982_;
let _e741 = phi_3981_;
let _e743 = phi_3980_;
let _e744 = P0_;
let _e747 = P1_;
let _e750 = P2_;
let _e754 = (1f - _e345);
let _e755 = ((_e570 * 1.15f) * _e754);
phi_3988_ = _e755;
if _e553 {
phi_3988_ = min(_e755, _e754);
}
let _e758 = phi_3988_;
let _e764 = (_e345 * exp(-(pow(((_e737 - _e758) * 11f), 2f))));
let _e772 = given.uOwn[0i];
let _e773 = (_e772 == 0f);
if _e773 {
phi_3991_ = 1f;
} else {
phi_3991_ = exp2((_e772 * select(1.5f, 0.6f, (_e772 > 0f))));
}
let _e779 = phi_3991_;
let _e781 = mix(1f, 1.0923077f, _e434);
let _e782 = mix(1f, 0.9076923f, _e434);
let _e783 = (_e341 * 0.028f);
let _e784 = (_e779 * 56.760563f);
let _e788 = given.uLow;
let _e792 = (_e779 * 68.305084f);
let _e794 = given.uMid;
let _e801 = ((_e784 * ((1f + (0.008f * _e599)) + (0.025f * _e788))) * _e781);
let _e802 = ((_e792 * ((0.995f - (0.02f * _e794)) + (0.006f * cos(_e355)))) * _e782);
phi_3993_ = _e802;
phi_3992_ = _e801;
if (_e437 > 0f) {
phi_3993_ = (_e802 * (1f - (0.035f * _e437)));
phi_3992_ = (_e801 * (1f + (0.05f * _e437)));
}
let _e811 = phi_3993_;
let _e813 = phi_3992_;
phi_4059_ = _e811;
phi_4056_ = _e813;
if (_e437 < 0f) {
let _e816 = (-0.75f * _e437);
phi_4059_ = mix(_e811, ((_e792 * _e782) * 0.995f), _e816);
phi_4056_ = mix(_e813, (_e784 * _e781), _e816);
}
let _e822 = phi_4059_;
let _e824 = phi_4056_;
let _e826 = (_e341 * 0.11f);
let _e831 = given.uCue;
let _e833 = (((_e783 + 0.028f) + (0.02f * sin(_e826))) + (0.05f * _e831));
let _e838 = ((_e783 - 0.032f) + (0.02f * cos((_e341 * 0.083f))));
let _e839 = (_e437 != 0f);
phi_4057_ = _e838;
phi_4054_ = _e833;
if _e839 {
phi_4057_ = (_e783 + ((_e838 - _e783) * _e439));
phi_4054_ = (_e783 + ((_e833 - _e783) * _e439));
}
let _e847 = phi_4057_;
let _e849 = phi_4054_;
let _e852 = given.uKind[0i];
let _e855 = given.uKind[1i];
let _e856 = (_e341 * 0.2f);
let _e863 = given.uDrone;
let _e865 = given.uPad;
let _e866 = max(_e863, _e865);
let _e869 = (mix(_e852, _e855, vec3((0.5f + (0.35f * sin(_e856))))) * (0.35f + (0.9f * _e866)));
let _e872 = given.uKind[2i];
let _e875 = given.uKind[3i];
let _e877 = given.uPhrase;
let _e880 = given.uTexture;
let _e885 = max(_e880, _e877);
let _e888 = (mix(_e872, _e875, vec3(clamp(((0.5f + _e877) - _e880), 0f, 1f))) * (0.1f + (1.3f * _e885)));
let _e891 = given.uKind[4i];
let _e897 = given.uHigh;
let _e904 = (mix(_e855, _e891, vec3(clamp((_e345 + _e831), 0f, 1f))) * (((0.1f + (0.9f * _e897)) + (1.2f * _e345)) + (0.8f * _e831)));
let _e908 = exp(((1f - _e608) * 0.9f));
let _e912 = exp(((1f - _e621) * 0.9f));
let _e916 = exp(((1f - _e637) * 0.9f));
if (_e383 < 0.5f) {
param_42 = _e783;
let _e918 = rot_f((&param_42));
let _e920 = ((_e918 * ((_e743 + _e744.xy) + ((normalize((_e743 + vec2<f32>(0.0001f, 0.0001f))) * _e764) * 0.012f))) * (62f * _e779));
param_43 = _e849;
let _e921 = rot_f((&param_43));
let _e926 = (((_e921 * (_e741 + _e747.xy)) * _e824) + vec2<f32>((_e341 * 0.13f), 0f));
param_44 = _e847;
let _e927 = rot_f((&param_44));
let _e931 = (((_e927 * (_e739 + _e750.xy)) * _e822) - vec2<f32>(0f, _e826));
let _e932 = fwidth(_e920);
let _e935 = fwidth(_e926);
let _e938 = fwidth(_e931);
param_45 = _e920;
param_46 = (length(_e932) * 0.5f);
let _e941 = dots_f((&param_45), (&param_46));
param_47 = _e926;
param_48 = (length(_e935) * 0.5f);
let _e942 = dots_f((&param_47), (&param_48));
param_49 = _e931;
param_50 = (length(_e938) * 0.5f);
let _e943 = dots_f((&param_49), (&param_50));
e01_ = (vec2<f32>(0.5f, 0.5f) + (cos(((_e920 - _e926) * 6.2831855f)) * 0.5f));
e12_ = (vec2<f32>(0.5f, 0.5f) + (cos(((_e926 - _e931) * 6.2831855f)) * 0.5f));
e02_ = (vec2<f32>(0.5f, 0.5f) + (cos(((_e920 - _e931) * 6.2831855f)) * 0.5f));
let _e961 = given.uOwn[4i];
if (_e961 > 0f) {
let _e964 = e01_[1u];
e01_[1u] = mix(_e964, 1f, _e961);
let _e967 = e12_[1u];
e12_[1u] = mix(_e967, 1f, _e961);
let _e970 = e02_[1u];
e02_[1u] = mix(_e970, 1f, _e961);
}
let _e973 = e01_[0u];
let _e975 = e01_[1u];
let _e978 = e12_[0u];
let _e980 = e12_[1u];
let _e983 = e02_[0u];
let _e985 = e02_[1u];
phi_4111_ = (_e983 * _e985);
phi_4108_ = (_e978 * _e980);
phi_4105_ = (_e973 * _e975);
phi_4102_ = _e943;
phi_4087_ = _e942;
phi_4072_ = _e941;
} else {
if _e773 {
phi_3994_ = 1f;
} else {
phi_3994_ = exp2((_e772 * select(1.5f, 0.6f, (_e772 > 0f))));
}
let _e992 = phi_3994_;
let _e993 = (54f * _e992);
let _e1001 = ((1f + (0.03f * _e788)) + (0.03f * _e831));
let _e1003 = (_e341 * 0.15f);
let _e1004 = ((((_e735 * _e993) * 0.91549295f) * _e1001) + _e1003);
let _e1008 = (0.98f - (0.03f * _e794));
let _e1010 = ((((_e733 * _e993) * 1.101695f) * _e1008) - _e615);
let _e1011 = (_e764 * 0.8f);
let _e1012 = (((_e737 * _e993) - _e856) + _e1011);
let _e1015 = given.uOwn[4i];
let _e1017 = ((_e1015 > 0f) || _e553);
phi_2068_ = _e1017;
if !(_e1017) {
phi_2068_ = _e839;
}
let _e1020 = phi_2068_;
if _e1020 {
param_51 = _e743;
param_52 = _e737;
param_53 = _e993;
let _e1021 = moRing_f((&param_51), (&param_52), (&param_53));
let _e1025 = ((_e1021 + vec2(_e1011)) - vec2(_e856));
g0_ = _e1025;
param_54 = _e741;
param_55 = _e735;
param_56 = (((_e992 * 49.43662f) * _e781) * (_e1001 + (0.05f * _e437)));
let _e1031 = moRing_f((&param_54), (&param_55), (&param_56));
let _e1033 = (_e1031 + vec2(_e1003));
g1_ = _e1033;
param_57 = _e739;
param_58 = _e733;
param_59 = (((_e992 * 59.491528f) * _e782) * (_e1008 - (0.04f * _e437)));
let _e1039 = moRing_f((&param_57), (&param_58), (&param_59));
let _e1041 = (_e1039 - vec2(_e615));
g2_ = _e1041;
param_60 = _e1025;
let _e1042 = moSlope_f((&param_60));
let _e1043 = (_e1042 * 0.5f);
param_61 = _e1033;
let _e1044 = moSlope_f((&param_61));
let _e1045 = (_e1044 * 0.5f);
param_62 = _e1041;
let _e1046 = moSlope_f((&param_62));
let _e1049 = g0_[0u];
param_63 = _e1049;
param_64 = _e1043;
let _e1050 = rings_f((&param_63), (&param_64));
let _e1052 = g1_[0u];
param_65 = _e1052;
param_66 = _e1045;
let _e1053 = rings_f((&param_65), (&param_66));
let _e1055 = g2_[0u];
param_67 = _e1055;
param_68 = (_e1046 * 0.5f);
let _e1056 = rings_f((&param_67), (&param_68));
param_69 = _e1025;
param_70 = _e1033;
param_71 = _e1043;
let _e1057 = moFig_f((&param_69), (&param_70), (&param_71));
param_72 = _e1033;
param_73 = _e1041;
param_74 = _e1045;
let _e1058 = moFig_f((&param_72), (&param_73), (&param_74));
param_75 = _e1025;
param_76 = _e1041;
param_77 = _e1043;
let _e1059 = moFig_f((&param_75), (&param_76), (&param_77));
phi_4113_ = _e1059;
phi_4110_ = _e1058;
phi_4107_ = _e1057;
phi_4049_ = _e1056;
phi_4046_ = _e1053;
phi_4043_ = _e1050;
} else {
let _e1060 = fwidth(_e1012);
let _e1061 = (_e1060 * 0.5f);
let _e1062 = fwidth(_e1004);
let _e1063 = (_e1062 * 0.5f);
let _e1064 = fwidth(_e1010);
param_78 = _e1012;
param_79 = _e1061;
let _e1066 = rings_f((&param_78), (&param_79));
param_80 = _e1004;
param_81 = _e1063;
let _e1067 = rings_f((&param_80), (&param_81));
param_82 = _e1010;
param_83 = (_e1064 * 0.5f);
let _e1068 = rings_f((&param_82), (&param_83));
param_84 = _e1012;
param_85 = _e1004;
param_86 = _e1061;
let _e1069 = fig_f((&param_84), (&param_85), (&param_86));
param_87 = _e1004;
param_88 = _e1010;
param_89 = _e1063;
let _e1070 = fig_f((&param_87), (&param_88), (&param_89));
param_90 = _e1012;
param_91 = _e1010;
param_92 = _e1061;
let _e1071 = fig_f((&param_90), (&param_91), (&param_92));
phi_4113_ = _e1071;
phi_4110_ = _e1070;
phi_4107_ = _e1069;
phi_4049_ = _e1068;
phi_4046_ = _e1067;
phi_4043_ = _e1066;
}
let _e1073 = phi_4113_;
let _e1075 = phi_4110_;
let _e1077 = phi_4107_;
let _e1079 = phi_4049_;
let _e1081 = phi_4046_;
let _e1083 = phi_4043_;
phi_4104_ = _e1079;
phi_4089_ = _e1081;
phi_4074_ = _e1083;
if (_e1015 < 0f) {
let _e1085 = -(_e1015);
param_93 = _e743;
param_94 = _e737;
param_95 = (_e341 * 0.03f);
let _e1087 = moBead_f((&param_93), (&param_94), (&param_95));
param_96 = _e741;
param_97 = _e735;
param_98 = (_e341 * -0.02f);
let _e1093 = moBead_f((&param_96), (&param_97), (&param_98));
param_99 = _e739;
param_100 = _e733;
param_101 = (_e341 * 0.025f);
let _e1098 = moBead_f((&param_99), (&param_100), (&param_101));
phi_4104_ = (_e1079 * mix(1f, (1.25f * _e1098), _e1085));
phi_4089_ = (_e1081 * mix(1f, (1.25f * _e1093), _e1085));
phi_4074_ = (_e1083 * mix(1f, (1.25f * _e1087), _e1085));
}
let _e1103 = phi_4104_;
let _e1105 = phi_4089_;
let _e1107 = phi_4074_;
phi_4111_ = _e1073;
phi_4108_ = _e1075;
phi_4105_ = _e1077;
phi_4102_ = _e1103;
phi_4087_ = _e1105;
phi_4072_ = _e1107;
}
let _e1109 = phi_4111_;
let _e1111 = phi_4108_;
let _e1113 = phi_4105_;
let _e1115 = phi_4102_;
let _e1117 = phi_4087_;
let _e1119 = phi_4072_;
let _e1122 = given.uOwn[3i];
if (_e1122 != 0f) {
let _e1126 = (((_e659 * _e663) * _e1113) * _e1113);
let _e1129 = (((_e663 * _e667) * _e1111) * _e1111);
let _e1132 = (((_e659 * _e667) * _e1109) * _e1109);
if (_e1122 > 0f) {
let _e1134 = (*p_3);
param_102 = (_e1134 * 300f);
let _e1136 = noise_f((&param_102));
let _e1139 = (*p_3);
let _e1140 = (*p_3);
let _e1144 = (vec3<f32>(0.83f, 0.79f, 0.72f) * ((0.98f + (0.05f * _e1136)) - (0.1f * dot(_e1139, _e1140))));
phi_4224_ = 0f;
if (_e434 < 1f) {
param_103 = (_e607 + vec2<f32>(-0.03f, 0.04f));
let _e1149 = moCut_f((&param_103));
param_104 = (_e620 + vec2<f32>(-0.03f, 0.04f));
let _e1155 = moCut_f((&param_104));
param_105 = (_e636 + vec2<f32>(-0.03f, 0.04f));
let _e1162 = moCut_f((&param_105));
phi_4224_ = max(max((smoothstep((_e570 + 0.05f), (_e570 - 0.06f), _e1149) * _e609), (smoothstep((_e568 + 0.05f), (_e568 - 0.06f), _e1155) * _e622)), (smoothstep((_e566 + 0.05f), (_e566 - 0.06f), _e1162) * _e638));
}
let _e1167 = phi_4224_;
let _e1176 = ((0.8f + (0.22f * _e379)) + (0.2f * _e345));
let _e1198 = abs(_e712);
let _e1199 = (1f - _e1198);
let _e1317 = abs((_e651 - _e570));
let _e1323 = abs((_e649 - _e568));
let _e1330 = abs((_e647 - _e566));
phi_4251_ = pow(max((((((mix((_e1144 * (1f - ((0.3f * _e1167) * (1f - _e434)))), _e1144, vec3((0.75f * max(_e659, max(_e663, _e667))))) * (((min(((mix(vec3<f32>(1f, 1f, 1f), vec3((0.62f + (0.42f * _e731))), vec3((_e659 * _e1198))) * mix(vec3<f32>(1f, 1f, 1f), vec3((0.62f + (0.42f * _e729))), vec3(((_e663 * _e1198) * (1f - (0.5f * _e659)))))) * mix(vec3<f32>(1f, 1f, 1f), vec3((0.62f + (0.42f * _e727))), vec3(((_e667 * _e1198) * (1f - (0.5f * max(_e659, _e663))))))), vec3<f32>(1.25f, 1.25f, 1.25f)) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e852 * 0.2f)), vec3(_e659))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e855 * 0.2f)), vec3(_e663))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e872 * 0.2f)), vec3(_e667)))) * ((mix(vec3<f32>(1f, 1f, 1f), ((_e852 * _e852) * 0.75f), vec3(((clamp((((_e1119 * _e1176) * (0.75f + (0.35f * _e863))) * mix((1.3f - (0.55f * _e731)), 1f, _e1199)), 0f, 1f) * _e659) * clamp((_e908 * 1.1f), 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), ((_e855 * _e855) * 0.75f), vec3(((clamp((((_e1117 * _e1176) * (0.75f + (0.35f * _e865))) * mix((1.3f - (0.55f * _e729)), 1f, _e1199)), 0f, 1f) * _e663) * clamp((_e912 * 1.15f), 0f, 1f))))) * mix(vec3<f32>(1f, 1f, 1f), ((mix(_e872, _e875, vec3((0.5f * _e877))) * _e872) * 0.75f), vec3(((clamp((((_e1115 * _e1176) * (0.75f + (0.35f * _e880))) * mix((1.3f - (0.55f * _e727)), 1f, _e1199)), 0f, 1f) * _e667) * clamp((_e916 * 1.1f), 0f, 1f)))))) * ((mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e855 * 0.75f)), vec3(((_e1126 * 0.5f) * _e866))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e875 * 0.75f)), vec3(((_e1129 * 0.55f) * _e885)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e891 * 0.8f)), vec3(((_e1132 * 0.5f) * clamp((_e897 + _e345), 0f, 1f)))))) * mix(vec3<f32>(1f, 1f, 1f), (_e891 * 0.7f), vec3((clamp((_e764 * (0.45f + _e1119)), 0f, 1f) * _e659)))) * (1f - (0.4f * (((exp((_e1317 * -320f)) * _e609) + (exp((_e1323 * -320f)) * _e622)) + (exp((_e1330 * -320f)) * _e638))))), vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
} else {
let _e1342 = (*p_3)[1u];
let _e1348 = (*p_3);
let _e1350 = (*p_3);
let _e1352 = dot((_e1348 - vec2<f32>(0.12f, -0.2f)), (_e1350 - vec2<f32>(0.12f, -0.2f)));
let _e1367 = ((mix((_e872 * _e872), ((_e852 * _e852) * 0.5f), vec3(smoothstep(0f, 1f, clamp((_e1342 + 0.5f), 0f, 1f)))) + (((_e855 * _e855) * exp((_e1352 * -4f))) * (0.5f + (0.5f * _e865)))) * (0.75f + (0.6f * _e379)));
let _e1393 = clamp(_e669, 0f, 1f);
let _e1411 = abs((_e651 - _e570));
let _e1417 = abs((_e649 - _e568));
let _e1424 = abs((_e647 - _e566));
param_106 = ((((((_e1367 * (((mix(1f, (_e1119 * 1.15f), _e659) * mix(1f, (_e1117 * 1.15f), _e663)) * mix(1f, (_e1115 * 1.15f), _e667)) * mix(1f, select(2f, 1.35f, _e384), clamp((_e669 - 1f), 0f, 1f)))) + (((_e1367 * 0.1f) * (((_e852 * (_e731 * _e659)) + (_e855 * (_e729 * _e663))) + (_e872 * (_e727 * _e667)))) * _e1393)) + ((((_e869 * _e1126) + (_e888 * _e1129)) + (_e904 * _e1132)) * select(0.3f, 0.1f, _e384))) + (((_e891 * _e764) * ((_e1119 * 1.4f) + 0.3f)) * _e659)) + ((((_e1367 * 0.3f) * (((exp((_e1411 * -200f)) * _e609) + (exp((_e1417 * -200f)) * _e622)) + (exp((_e1424 * -200f)) * _e638))) * _e1393) * (1f - _e434))) * 1.5f);
let _e1436 = screenOf_f((&param_106));
phi_4251_ = _e1436;
}
let _e1438 = phi_4251_;
let _e1439 = abs(_e1122);
if (_e1439 >= 1f) {
return _e1438;
}
let _e1441 = (_e1119 * _e731);
let _e1442 = (_e1117 * _e729);
let _e1443 = (_e1115 * _e727);
param_107 = (((((((((_e852 * _e1441) * _e659) * _e908) + (((_e855 * _e1442) * _e663) * _e912)) + (((_e872 * _e1443) * _e667) * _e916)) * 0.14f) * (0.5f + _e379)) + ((((((_e869 * _e659) * _e663) * _e908) * ((((_e1441 * _e1442) * 3.6f) * (0.08f + _e1113)) + ((_e1113 * _e1113) * 0.2f))) + ((((_e888 * _e663) * _e667) * _e912) * ((((_e1442 * _e1443) * 3.6f) * (0.08f + _e1111)) + ((_e1111 * _e1111) * 0.2f)))) + ((((_e904 * _e659) * _e667) * _e916) * ((((_e1441 * _e1443) * 3.6f) * (0.08f + _e1109)) + ((_e1109 * _e1109) * 0.2f))))) * (0.6f + (0.6f * _e379)));
let _e1497 = screenOf_f((&param_107));
return mix(_e1497, _e1438, vec3(_e1439));
}
phi_4126_ = _e1109;
phi_4125_ = _e1111;
phi_4124_ = _e1113;
phi_4116_ = _e1115;
phi_4115_ = _e1117;
phi_4114_ = _e1119;
if _e713 {
let _e1505 = sqrt(max((_e731 * _e729), 0f));
phi_4126_ = (_e1109 * _e1505);
phi_4125_ = (_e1111 * _e1505);
phi_4124_ = (_e1113 * _e1505);
phi_4116_ = (_e1115 * _e727);
phi_4115_ = (_e1117 * _e729);
phi_4114_ = (_e1119 * _e731);
}
let _e1510 = phi_4126_;
let _e1512 = phi_4125_;
let _e1514 = phi_4124_;
let _e1516 = phi_4116_;
let _e1518 = phi_4115_;
let _e1520 = phi_4114_;
let _e1522 = ((_e852 * _e1520) * _e659);
let _e1525 = ((_e855 * _e1518) * _e663);
let _e1529 = ((_e872 * _e1516) * _e667);
let _e1533 = (0.5f + _e379);
let _e1576 = (((((((((_e1522 * _e908) + (_e1525 * _e912)) + (_e1529 * _e916)) * 0.14f) * _e1533) + ((((_e869 * _e659) * _e663) * _e908) * ((((_e1520 * _e1518) * 3.6f) * (0.08f + _e1514)) + ((_e1514 * _e1514) * 0.2f)))) + ((((_e888 * _e663) * _e667) * _e912) * ((((_e1518 * _e1516) * 3.6f) * (0.08f + _e1512)) + ((_e1512 * _e1512) * 0.2f)))) + ((((_e904 * _e659) * _e667) * _e916) * ((((_e1520 * _e1516) * 3.6f) * (0.08f + _e1510)) + ((_e1510 * _e1510) * 0.2f)))) + (((_e891 * _e764) * ((_e1520 * 1.2f) + 0.25f)) * _e659));
let _e1577 = (_e712 < 0f);
phi_4133_ = _e1576;
if _e1577 {
phi_4133_ = (_e1576 + (((((((_e852 * _e659) * _e731) * _e731) + ((((_e855 * _e663) * _e729) * _e729) * (1f - _e659))) + (((_e872 * _e667) * _e727) * _e727)) * -(_e712)) * (0.1f + (0.12f * _e379))));
}
let _e1598 = phi_4133_;
phi_4223_ = _e1598;
if _e1577 {
phi_4223_ = (_e1598 + (((((_e1522 + _e1525) + _e1529) * -(_e712)) * 0.3f) * _e1533));
}
let _e1607 = phi_4223_;
let _e1609 = abs((_e651 - _e570));
let _e1617 = abs((_e649 - _e568));
let _e1626 = abs((_e647 - _e566));
param_108 = ((_e1607 + ((((((_e852 * exp((_e1609 * -85f))) * (0.3f + _e345)) + ((_e855 * exp((_e1617 * -85f))) * (0.3f + _e831))) + ((_e872 * exp((_e1626 * -85f))) * 0.3f)) * 0.4f) * (0.4f + _e379))) * (0.6f + (0.6f * _e379)));
let _e1640 = screenOf_f((&param_108));
return _e1640;
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_109: f32;
var phi_4252_: f32;
let _e236 = given.uStand[0u];
param_109 = _e236;
let _e237 = rot_f((&param_109));
let _e238 = (*p_4);
(*p_4) = (_e237 * _e238);
let _e242 = given.uBend[0u];
if (_e242 > 1.5f) {
let _e244 = (6.2831855f / _e242);
let _e245 = (*p_4);
let _e246 = length(_e245);
if (_e246 > 0.00001f) {
let _e249 = (*p_4)[1u];
let _e251 = (*p_4)[0u];
phi_4252_ = atan2(_e249, _e251);
} else {
phi_4252_ = 0f;
}
let _e254 = phi_4252_;
let _e261 = abs(((_e254 - (floor((_e254 / _e244)) * _e244)) - (3.1415927f / _e242)));
(*p_4) = (vec2<f32>(cos(_e261), sin(_e261)) * _e246);
}
let _e268 = given.uBend[1u];
let _e270 = (*p_4);
let _e271 = (*p_4);
let _e276 = (*p_4);
(*p_4) = (_e276 * max(0.2f, (1f + ((0.55f * _e268) * dot(_e270, _e271)))));
let _e280 = given.uBend[2u];
let _e283 = (*p_4)[1u];
let _e286 = given.uTime;
let _e290 = (*p_4)[1u];
let _e298 = (*p_4)[0u];
let _e303 = (*p_4)[0u];
let _e312 = (*p_4);
(*p_4) = (_e312 + (vec2<f32>((sin(((_e283 * 9f) + (_e286 * 0.53f))) + (0.6f * sin(((_e290 * 21f) - (_e286 * 0.71f))))), (sin(((_e298 * 8f) - (_e286 * 0.47f))) + (0.6f * sin(((_e303 * 19f) + (_e286 * 0.67f)))))) * (0.02f * _e280)));
let _e314 = (*p_4);
let _e317 = given.uStand[3u];
let _e321 = given.uStand;
return ((_e314 / vec2(_e317)) + _e321.yz);
}
fn main_1() {
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var phi_3928_: vec2<f32>;
var phi_3929_: vec3<f32>;
moTurn = vec2<f32>(0f, 0f);
let _e241 = gl_FragCoord_1[0u];
let _e244 = given.uRes[1u];
let _e246 = gl_FragCoord_1[1u];
let _e248 = gl_FragCoord_1;
let _e253 = vec4<f32>(_e241, (_e244 - _e246), _e248.z, _e248.w).xy;
let _e255 = given.uRes;
let _e259 = ((_e253 - (_e255 * 0.5f)) / vec2(_e244));
let _e261 = given.uSize;
let _e264 = (_e259 / vec2((0.5f + _e261)));
let _e266 = given.uWorld;
let _e267 = (_e266 > 0.5f);
phi_3928_ = _e264;
if _e267 {
param_110 = _e264;
let _e268 = worldStand_f((&param_110));
phi_3928_ = _e268;
}
let _e270 = phi_3928_;
param_111 = _e270;
let _e271 = render_f((&param_111));
let _e272 = max(_e271, vec3<f32>(0f, 0f, 0f));
phi_3929_ = _e272;
if _e267 {
param_112 = _e272;
param_113 = _e259;
let _e273 = worldColour_f((&param_112), (&param_113));
phi_3929_ = _e273;
}
let _e275 = phi_3929_;
param_114 = _e275;
let _e277 = given.uHue;
param_115 = _e277;
let _e278 = hueShift_f((&param_114), (&param_115));
param_116 = _e278;
let _e279 = grade_f((&param_116));
let _e281 = given.uTime;
param_117 = (_e253 + vec2((fract(_e281) * 91.7f)));
let _e286 = hash21_f((&param_117));
let _e291 = clamp((_e279 + vec3(((_e286 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e291.x, _e291.y, _e291.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
