(function dartProgram(){function copyProperties(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
b[r]=a[r]}}function mixinPropertiesHard(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
if(!b.hasOwnProperty(r)){b[r]=a[r]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var t=function(){}
t.prototype={p:{}}
var s=new t()
if(!(Object.getPrototypeOf(s)&&Object.getPrototypeOf(s).p===t.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var r=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(r))return true}}catch(q){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var t=Object.create(b.prototype)
copyProperties(a.prototype,t)
a.prototype=t}}function inheritMany(a,b){for(var t=0;t<b.length;t++){inherit(b[t],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){var s=d()
if(a[b]!==t){A.io(b)}a[b]=s}var r=a[b]
a[c]=function(){return r}
return r}}function makeConstList(a,b){if(b!=null)A.f(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var t=0;t<a.length;++t){convertToFastObject(a[t])}}var y=0
function instanceTearOffGetter(a,b){var t=null
return a?function(c){if(t===null)t=A.ec(b)
return new t(c,this)}:function(){if(t===null)t=A.ec(b)
return new t(this,null)}}function staticTearOffGetter(a){var t=null
return function(){if(t===null)t=A.ec(a).prototype
return t}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var t=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var s=staticTearOffGetter(t)
a[b]=s}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var t=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var s=instanceTearOffGetter(c,t)
a[b]=s}function setOrUpdateInterceptorsByTag(a){var t=v.interceptorsByTag
if(!t){v.interceptorsByTag=a
return}copyProperties(a,t)}function setOrUpdateLeafTags(a){var t=v.leafTags
if(!t){v.leafTags=a
return}copyProperties(a,t)}function updateTypes(a){var t=v.types
var s=t.length
t.push.apply(t,a)
return s}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var t=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},s=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:t(0,0,null,["$0"],0),_instance_1u:t(0,1,null,["$1"],0),_instance_2u:t(0,2,null,["$2"],0),_instance_0i:t(1,0,null,["$0"],0),_instance_1i:t(1,1,null,["$1"],0),_instance_2i:t(1,2,null,["$2"],0),_static_0:s(0,null,["$0"],0),_static_1:s(1,null,["$1"],0),_static_2:s(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
ef(a,b,c,d){return{i:a,p:b,e:c,x:d}},
dI(a){var t,s,r,q,p,o="_$dart_js",n=a[v.dispatchPropertyName]
if(n==null)if($.ed==null){A.ib()
n=a[v.dispatchPropertyName]}if(n!=null){t=n.p
if(!1===t)return n.i
if(!0===t)return a
s=Object.getPrototypeOf(a)
if(t===s)return n.i
if(n.e===s)throw A.d(A.eC("Return interceptor for "+A.r(t(a,n))))}r=a.constructor
if(r==null)q=null
else{p=$.du
if(p==null)p=$.du=A.dH(o)
q=r[p]}if(q!=null)return q
q=A.ii(a)
if(q!=null)return q
if(typeof a=="function")return B.D
t=Object.getPrototypeOf(a)
if(t==null)return B.t
if(t===Object.prototype)return B.t
if(typeof r=="function"){p=$.du
if(p==null)p=$.du=A.dH(o)
Object.defineProperty(r,p,{value:B.n,enumerable:false,writable:true,configurable:true})
return B.n}return B.n},
fJ(a,b){if(a<0||a>4294967295)throw A.d(A.c4(a,0,4294967295,"length",null))
return J.fK(new Array(a),b)},
er(a,b){if(a<0)throw A.d(A.aH("Length must be a non-negative integer: "+a))
return A.f(new Array(a),b.i("i<0>"))},
fK(a,b){var t=A.f(a,b.i("i<0>"))
t.$flags=1
return t},
fL(a,b){var t=u.l
return J.fp(t.a(a),t.a(b))},
aD(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.b5.prototype
return J.bW.prototype}if(typeof a=="string")return J.ap.prototype
if(a==null)return J.b6.prototype
if(typeof a=="boolean")return J.bV.prototype
if(Array.isArray(a))return J.i.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.aM.prototype
if(typeof a=="bigint")return J.aL.prototype
return a}if(a instanceof A.m)return a
return J.dI(a)},
ai(a){if(typeof a=="string")return J.ap.prototype
if(a==null)return a
if(Array.isArray(a))return J.i.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.aM.prototype
if(typeof a=="bigint")return J.aL.prototype
return a}if(a instanceof A.m)return a
return J.dI(a)},
a2(a){if(a==null)return a
if(Array.isArray(a))return J.i.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.aM.prototype
if(typeof a=="bigint")return J.aL.prototype
return a}if(a instanceof A.m)return a
return J.dI(a)},
i5(a){if(typeof a=="number")return J.aK.prototype
if(typeof a=="string")return J.ap.prototype
if(a==null)return a
if(!(a instanceof A.m))return J.aS.prototype
return a},
i6(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.aM.prototype
if(typeof a=="bigint")return J.aL.prototype
return a}if(a instanceof A.m)return a
return J.dI(a)},
K(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aD(a).N(a,b)},
aG(a,b){if(typeof b==="number")if(Array.isArray(a)||A.ig(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.a2(a).h(a,b)},
fo(a,b,c){return J.i6(a).aq(a,b,c)},
aa(a,b){return J.a2(a).W(a,b)},
fp(a,b){return J.i5(a).X(a,b)},
ei(a,b){return J.a2(a).A(a,b)},
bH(a,b){return J.a2(a).C(a,b)},
Z(a){return J.aD(a).gv(a)},
dU(a){return J.ai(a).gu(a)},
ej(a){return J.a2(a).gF(a)},
O(a){return J.a2(a).gp(a)},
w(a){return J.ai(a).gj(a)},
fq(a){return J.aD(a).gI(a)},
co(a,b,c){return J.a2(a).ab(a,b,c)},
fr(a,b){return J.a2(a).a_(a,b)},
aZ(a){return J.aD(a).k(a)},
fs(a,b){return J.a2(a).ad(a,b)},
bT:function bT(){},
bV:function bV(){},
b6:function b6(){},
b7:function b7(){},
ae:function ae(){},
c1:function c1(){},
aS:function aS(){},
a6:function a6(){},
aL:function aL(){},
aM:function aM(){},
i:function i(a){this.$ti=a},
bU:function bU(){},
cI:function cI(a){this.$ti=a},
aj:function aj(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aK:function aK(){},
b5:function b5(){},
bW:function bW(){},
ap:function ap(){}},A={dY:function dY(){},
fw(a,b,c){if(u.W.b(a))return new A.bv(a,b.i("@<0>").t(c).i("bv<1,2>"))
return new A.al(a,b.i("@<0>").t(c).i("al<1,2>"))},
a8(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
de(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
ee(a){var t,s
for(t=$.N.length,s=0;s<t;++s)if(a===$.N[s])return!0
return!1},
e3(a,b,c,d){A.cQ(b,"start")
return new A.bq(a,b,c,d.i("bq<0>"))},
fO(a,b,c,d){if(u.W.b(a))return new A.b2(a,b,c.i("@<0>").t(d).i("b2<1,2>"))
return new A.at(a,b,c.i("@<0>").t(d).i("at<1,2>"))},
dW(a,b,c){return new A.b1(a,b,c.i("b1<0>"))},
aJ(){return new A.bo("No element")},
ag:function ag(){},
b_:function b_(a,b){this.a=a
this.$ti=b},
al:function al(a,b){this.a=a
this.$ti=b},
bv:function bv(a,b){this.a=a
this.$ti=b},
bu:function bu(){},
a4:function a4(a,b){this.a=a
this.$ti=b},
c_:function c_(a){this.a=a},
cR:function cR(){},
l:function l(){},
B:function B(){},
bq:function bq(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
L:function L(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
at:function at(a,b,c){this.a=a
this.b=b
this.$ti=c},
b2:function b2(a,b,c){this.a=a
this.b=b
this.$ti=c},
bd:function bd(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
a7:function a7(a,b,c){this.a=a
this.b=b
this.$ti=c},
W:function W(a,b,c){this.a=a
this.b=b
this.$ti=c},
bt:function bt(a,b,c){this.a=a
this.b=b
this.$ti=c},
b4:function b4(a,b,c){this.a=a
this.b=b
this.$ti=c},
b1:function b1(a,b,c){this.a=a
this.b=b
this.$ti=c},
T:function T(a,b,c){var _=this
_.a=a
_.b=b
_.c=-1
_.$ti=c},
b3:function b3(){},
bF:function bF(){},
f9(a){var t=A.f8(a)
if(t!=null)return t
return"minified:"+a},
ig(a,b){var t
if(b!=null){t=b.x
if(t!=null)return t}return u.p.b(a)},
r(a){var t
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
t=J.aZ(a)
return t},
c2(a){var t,s=$.ew
if(s==null)s=$.ew=Symbol("identityHashCode")
t=a[s]
if(t==null){t=Math.random()*0x3fffffff|0
a[s]=t}return t},
fR(a,b){var t,s=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(s==null)return null
if(3>=s.length)return A.h(s,3)
t=s[3]
if(t!=null)return parseInt(a,10)
if(s[2]!=null)return parseInt(a,16)
return null},
c3(a){var t,s,r,q
if(a instanceof A.m)return A.M(A.H(a),null)
t=J.aD(a)
if(t===B.C||t===B.E||u.o.b(a)){s=B.p(a)
if(s!=="Object"&&s!=="")return s
r=a.constructor
if(typeof r=="function"){q=r.name
if(typeof q=="string"&&q!=="Object"&&q!=="")return q}}return A.M(A.H(a),null)},
ex(a){var t,s,r
if(a==null||typeof a=="number"||A.ea(a))return J.aZ(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.ab)return a.k(0)
if(a instanceof A.X)return a.ap(!0)
t=$.fn()
for(s=0;s<1;++s){r=t[s].bm(a)
if(r!=null)return r}return"Instance of '"+A.c3(a)+"'"},
y(a){var t
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){t=a-65536
return String.fromCharCode((B.b.ao(t,10)|55296)>>>0,t&1023|56320)}throw A.d(A.c4(a,0,1114111,null,null))},
i9(a){throw A.d(A.hZ(a))},
h(a,b){if(a==null)J.w(a)
throw A.d(A.dF(a,b))},
dF(a,b){var t,s="index"
if(!A.dE(b))return new A.a3(!0,b,s,null)
t=J.w(a)
if(b<0||b>=t)return A.cH(b,t,a,s)
return new A.aO(null,null,!0,b,s,"Value not in range")},
hZ(a){return new A.a3(!0,a,null,null)},
d(a){return A.z(a,new Error())},
z(a,b){var t
if(a==null)a=new A.br()
b.dartException=a
t=A.ip
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:t})
b.name=""}else b.toString=t
return b},
ip(){return J.aZ(this.dartException)},
Y(a,b){throw A.z(a,b==null?new Error():b)},
cm(a,b,c){var t
if(b==null)b=0
if(c==null)c=0
t=Error()
A.Y(A.hu(a,b,c),t)},
hu(a,b,c){var t,s,r,q,p,o,n,m,l
if(typeof b=="string")t=b
else{s="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
r=s.length
q=b
if(q>r){c=q/r|0
q%=r}t=s[q]}p=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
o=u.j.b(a)?"list":"ByteData"
n=a.$flags|0
m="a "
if((n&4)!==0)l="constant "
else if((n&2)!==0){l="unmodifiable "
m="an "}else l=(n&1)!==0?"fixed-length ":""
return new A.bs("'"+t+"': Cannot "+p+" "+m+l+o)},
q(a){throw A.d(A.E(a))},
a9(a){var t,s,r,q,p,o
a=A.im(a.replace(String({}),"$receiver$"))
t=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(t==null)t=A.f([],u.s)
s=t.indexOf("\\$arguments\\$")
r=t.indexOf("\\$argumentsExpr\\$")
q=t.indexOf("\\$expr\\$")
p=t.indexOf("\\$method\\$")
o=t.indexOf("\\$receiver\\$")
return new A.df(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),s,r,q,p,o)},
dg(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(t){return t.message}}(a)},
eB(a){return function($expr$){try{$expr$.$method$}catch(t){return t.message}}(a)},
dZ(a,b){var t=b==null,s=t?null:b.method
return new A.bY(a,s,t?null:b.receiver)},
fa(a){if(a==null)return new A.cP(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.aF(a,a.dartException)
return A.hY(a)},
aF(a,b){if(u.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
hY(a){var t,s,r,q,p,o,n,m,l,k,j,i,h
if(!("message" in a))return a
t=a.message
if("number" in a&&typeof a.number=="number"){s=a.number
r=s&65535
if((B.b.ao(s,16)&8191)===10)switch(r){case 438:return A.aF(a,A.dZ(A.r(t)+" (Error "+r+")",null))
case 445:case 5007:A.r(t)
return A.aF(a,new A.bi())}}if(a instanceof TypeError){q=$.fd()
p=$.fe()
o=$.ff()
n=$.fg()
m=$.fj()
l=$.fk()
k=$.fi()
$.fh()
j=$.fm()
i=$.fl()
h=q.G(t)
if(h!=null)return A.aF(a,A.dZ(A.p(t),h))
else{h=p.G(t)
if(h!=null){h.method="call"
return A.aF(a,A.dZ(A.p(t),h))}else if(o.G(t)!=null||n.G(t)!=null||m.G(t)!=null||l.G(t)!=null||k.G(t)!=null||n.G(t)!=null||j.G(t)!=null||i.G(t)!=null){A.p(t)
return A.aF(a,new A.bi())}}return A.aF(a,new A.ca(typeof t=="string"?t:""))}if(a instanceof RangeError){if(typeof t=="string"&&t.indexOf("call stack")!==-1)return new A.bn()
t=function(b){try{return String(b)}catch(g){}return null}(a)
return A.aF(a,new A.a3(!1,null,null,typeof t=="string"?t.replace(/^RangeError:\s*/,""):t))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof t=="string"&&t==="too much recursion")return new A.bn()
return a},
f4(a){if(a==null)return J.Z(a)
if(typeof a=="object")return A.c2(a)
return J.Z(a)},
i4(a,b){var t,s,r,q=a.length
for(t=0;t<q;t=r){s=t+1
r=s+1
b.B(0,a[t],a[s])}return b},
hE(a,b,c,d,e,f){u.Z.a(a)
switch(A.c(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.d(new A.dt("Unsupported number of arguments for wrapped closure"))},
i_(a,b){var t=a.$identity
if(!!t)return t
t=A.i0(a,b)
a.$identity=t
return t},
i0(a,b){var t
switch(b){case 0:t=a.$0
break
case 1:t=a.$1
break
case 2:t=a.$2
break
case 3:t=a.$3
break
case 4:t=a.$4
break
default:t=null}if(t!=null)return t.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.hE)},
fB(a1){var t,s,r,q,p,o,n,m,l,k,j=a1.co,i=a1.iS,h=a1.iI,g=a1.nDA,f=a1.aI,e=a1.fs,d=a1.cs,c=e[0],b=d[0],a=j[c],a0=a1.fT
a0.toString
t=i?Object.create(new A.c7().constructor.prototype):Object.create(new A.aI(null,null).constructor.prototype)
t.$initialize=t.constructor
s=i?function static_tear_off(){this.$initialize()}:function tear_off(a2,a3){this.$initialize(a2,a3)}
t.constructor=s
s.prototype=t
t.$_name=c
t.$_target=a
r=!i
if(r)q=A.ep(c,a,h,g)
else{t.$static_name=c
q=a}t.$S=A.fx(a0,i,h)
t[b]=q
for(p=q,o=1;o<e.length;++o){n=e[o]
if(typeof n=="string"){m=j[n]
l=n
n=m}else l=""
k=d[o]
if(k!=null){if(r)n=A.ep(l,n,h,g)
t[k]=n}if(o===f)p=n}t.$C=p
t.$R=a1.rC
t.$D=a1.dV
return s},
fx(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.d("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.fu)}throw A.d("Error in functionType of tearoff")},
fy(a,b,c,d){var t=A.en
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,t)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,t)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,t)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,t)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,t)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,t)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,t)}},
ep(a,b,c,d){if(c)return A.fA(a,b,d)
return A.fy(b.length,d,a,b)},
fz(a,b,c,d){var t=A.en,s=A.fv
switch(b?-1:a){case 0:throw A.d(new A.c5("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,s,t)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,s,t)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,s,t)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,s,t)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,s,t)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,s,t)
default:return function(e,f,g){return function(){var r=[g(this)]
Array.prototype.push.apply(r,arguments)
return e.apply(f(this),r)}}(d,s,t)}},
fA(a,b,c){var t,s
if($.el==null)$.el=A.ek("interceptor")
if($.em==null)$.em=A.ek("receiver")
t=b.length
s=A.fz(t,c,a,b)
return s},
ec(a){return A.fB(a)},
fu(a,b){return A.bE(v.typeUniverse,A.H(a.a),b)},
en(a){return a.a},
fv(a){return a.b},
ek(a){var t,s,r,q=new A.aI("receiver","interceptor"),p=Object.getOwnPropertyNames(q)
p.$flags=1
t=p
for(p=t.length,s=0;s<p;++s){r=t[s]
if(q[r]===a)return r}throw A.d(A.aH("Field name "+a+" not found."))},
dH(a){return v.getIsolateTag(a)},
iJ(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
ii(a){var t,s,r,q,p,o=A.p($.f3.$1(a)),n=$.dG[o]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.dN[o]
if(t!=null)return t
s=v.interceptorsByTag[o]
if(s==null){r=A.bG($.f1.$2(a,o))
if(r!=null){n=$.dG[r]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.dN[r]
if(t!=null)return t
s=v.interceptorsByTag[r]
o=r}}if(s==null)return null
t=s.prototype
q=o[0]
if(q==="!"){n=A.dR(t)
$.dG[o]=n
Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}if(q==="~"){$.dN[o]=t
return t}if(q==="-"){p=A.dR(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}if(q==="+")return A.f5(a,t)
if(q==="*")throw A.d(A.eC(o))
if(v.leafTags[o]===true){p=A.dR(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}else return A.f5(a,t)},
f5(a,b){var t=Object.getPrototypeOf(a)
Object.defineProperty(t,v.dispatchPropertyName,{value:J.ef(b,t,null,null),enumerable:false,writable:true,configurable:true})
return b},
dR(a){return J.ef(a,!1,null,!!a.$ibX)},
ik(a,b,c){var t=b.prototype
if(v.leafTags[a]===true)return A.dR(t)
else return J.ef(t,c,null,null)},
ib(){if(!0===$.ed)return
$.ed=!0
A.ic()},
ic(){var t,s,r,q,p,o,n,m
$.dG=Object.create(null)
$.dN=Object.create(null)
A.ia()
t=v.interceptorsByTag
s=Object.getOwnPropertyNames(t)
if(typeof window!="undefined"){window
r=function(){}
for(q=0;q<s.length;++q){p=s[q]
o=$.f7.$1(p)
if(o!=null){n=A.ik(p,t[p],o)
if(n!=null){Object.defineProperty(o,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
r.prototype=o}}}}for(q=0;q<s.length;++q){p=s[q]
if(/^[A-Za-z_]/.test(p)){m=t[p]
t["!"+p]=m
t["~"+p]=m
t["-"+p]=m
t["+"+p]=m
t["*"+p]=m}}},
ia(){var t,s,r,q,p,o,n=B.w()
n=A.aX(B.x,A.aX(B.y,A.aX(B.o,A.aX(B.o,A.aX(B.z,A.aX(B.A,A.aX(B.B(B.p),n)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){t=dartNativeDispatchHooksTransformer
if(typeof t=="function")t=[t]
if(Array.isArray(t))for(s=0;s<t.length;++s){r=t[s]
if(typeof r=="function")n=r(n)||n}}q=n.getTag
p=n.getUnknownTag
o=n.prototypeForTag
$.f3=new A.dJ(q)
$.f1=new A.dK(p)
$.f7=new A.dL(o)},
aX(a,b){return a(b)||b},
h9(a,b){var t,s
for(t=0;t<a.length;++t){s=a[t]
if(!(t<b.length))return A.h(b,t)
if(!J.K(s,b[t]))return!1}return!0},
i2(a,b){var t=b.length,s=v.rttc[""+t+";"+a]
if(s==null)return null
if(t===0)return s
if(t===s.length)return s.apply(null,b)
return s(b)},
im(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
R:function R(a,b){this.a=a
this.b=b},
by:function by(a,b,c){this.a=a
this.b=b
this.c=c},
az:function az(a){this.a=a},
b0:function b0(){},
cu:function cu(a,b,c){this.a=a
this.b=b
this.c=c},
an:function an(a,b,c){this.a=a
this.b=b
this.$ti=c},
bk:function bk(){},
df:function df(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bi:function bi(){},
bY:function bY(a,b,c){this.a=a
this.b=b
this.c=c},
ca:function ca(a){this.a=a},
cP:function cP(a){this.a=a},
ab:function ab(){},
bK:function bK(){},
bL:function bL(){},
c8:function c8(){},
c7:function c7(){},
aI:function aI(a,b){this.a=a
this.b=b},
c5:function c5(a){this.a=a},
ad:function ad(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
cM:function cM(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
U:function U(a,b){this.a=a
this.$ti=b},
as:function as(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bb:function bb(a,b){this.a=a
this.$ti=b},
ba:function ba(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
ar:function ar(a,b){this.a=a
this.$ti=b},
b9:function b9(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
dJ:function dJ(a){this.a=a},
dK:function dK(a){this.a=a},
dL:function dL(a){this.a=a},
X:function X(){},
aT:function aT(){},
aU:function aU(){},
aV:function aV(){},
fP(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
hs(a,b,c){if(a>>>0!==a||a>=c)throw A.d(A.dF(b,a))},
au:function au(){},
bg:function bg(){},
dB:function dB(a){this.a=a},
be:function be(){},
aN:function aN(){},
bf:function bf(){},
c0:function c0(){},
bw:function bw(){},
bx:function bx(){},
e1(a,b){var t=b.c
return t==null?b.c=A.bC(a,"eq",[b.x]):t},
ey(a){var t=a.w
if(t===6||t===7)return A.ey(a.x)
return t===11||t===12},
fU(a){return a.as},
il(a,b){var t,s=b.length
for(t=0;t<s;++t)if(!a[t].b(b[t]))return!1
return!0},
aC(a){return A.dA(v.typeUniverse,a,!1)},
aA(a0,a1,a2,a3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a1.w
switch(a){case 5:case 1:case 2:case 3:case 4:return a1
case 6:t=a1.x
s=A.aA(a0,t,a2,a3)
if(s===t)return a1
return A.eL(a0,s,!0)
case 7:t=a1.x
s=A.aA(a0,t,a2,a3)
if(s===t)return a1
return A.eK(a0,s,!0)
case 8:r=a1.y
q=A.aW(a0,r,a2,a3)
if(q===r)return a1
return A.bC(a0,a1.x,q)
case 9:p=a1.x
o=A.aA(a0,p,a2,a3)
n=a1.y
m=A.aW(a0,n,a2,a3)
if(o===p&&m===n)return a1
return A.e5(a0,o,m)
case 10:l=a1.x
k=a1.y
j=A.aW(a0,k,a2,a3)
if(j===k)return a1
return A.eM(a0,l,j)
case 11:i=a1.x
h=A.aA(a0,i,a2,a3)
g=a1.y
f=A.hV(a0,g,a2,a3)
if(h===i&&f===g)return a1
return A.eJ(a0,h,f)
case 12:e=a1.y
a3+=e.length
d=A.aW(a0,e,a2,a3)
p=a1.x
o=A.aA(a0,p,a2,a3)
if(d===e&&o===p)return a1
return A.e6(a0,o,d,!0)
case 13:c=a1.x
if(c<a3)return a1
b=a2[c-a3]
if(b==null)return a1
return b
default:throw A.d(A.bJ("Attempted to substitute unexpected RTI kind "+a))}},
aW(a,b,c,d){var t,s,r,q,p=b.length,o=A.dC(p)
for(t=!1,s=0;s<p;++s){r=b[s]
q=A.aA(a,r,c,d)
if(q!==r)t=!0
o[s]=q}return t?o:b},
hW(a,b,c,d){var t,s,r,q,p,o,n=b.length,m=A.dC(n)
for(t=!1,s=0;s<n;s+=3){r=b[s]
q=b[s+1]
p=b[s+2]
o=A.aA(a,p,c,d)
if(o!==p)t=!0
m.splice(s,3,r,q,o)}return t?m:b},
hV(a,b,c,d){var t,s=b.a,r=A.aW(a,s,c,d),q=b.b,p=A.aW(a,q,c,d),o=b.c,n=A.hW(a,o,c,d)
if(r===s&&p===q&&n===o)return b
t=new A.cf()
t.a=r
t.b=p
t.c=n
return t},
f(a,b){a[v.arrayRti]=b
return a},
f2(a){var t=a.$S
if(t!=null){if(typeof t=="number")return A.i8(t)
return a.$S()}return null},
id(a,b){var t
if(A.ey(b))if(a instanceof A.ab){t=A.f2(a)
if(t!=null)return t}return A.H(a)},
H(a){if(a instanceof A.m)return A.j(a)
if(Array.isArray(a))return A.I(a)
return A.e9(J.aD(a))},
I(a){var t=a[v.arrayRti],s=u.n
if(t==null)return s
if(t.constructor!==s.constructor)return s
return t},
j(a){var t=a.$ti
return t!=null?t:A.e9(a)},
e9(a){var t=a.constructor,s=t.$ccache
if(s!=null)return s
return A.hC(a,t)},
hC(a,b){var t=a instanceof A.ab?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,s=A.hh(v.typeUniverse,t.name)
b.$ccache=s
return s},
i8(a){var t,s=v.types,r=s[a]
if(typeof r=="string"){t=A.dA(v.typeUniverse,r,!1)
s[a]=t
return t}return r},
i7(a){return A.aB(A.j(a))},
eb(a){var t
if(a instanceof A.X)return A.i3(a.$r,a.V())
t=a instanceof A.ab?A.f2(a):null
if(t!=null)return t
if(u.bW.b(a))return J.fq(a).a
if(Array.isArray(a))return A.I(a)
return A.H(a)},
aB(a){var t=a.r
return t==null?a.r=new A.dz(a):t},
i3(a,b){var t,s,r=b,q=r.length
if(q===0)return u.F
if(0>=q)return A.h(r,0)
t=A.bE(v.typeUniverse,A.eb(r[0]),"@<0>")
for(s=1;s<q;++s){if(!(s<r.length))return A.h(r,s)
t=A.eO(v.typeUniverse,t,A.eb(r[s]))}return A.bE(v.typeUniverse,t,a)},
dT(a){return A.aB(A.dA(v.typeUniverse,a,!1))},
hB(a){var t=this
t.b=A.hU(t)
return t.b(a)},
hU(a){var t,s,r,q,p
if(a===u.K)return A.hK
if(A.aE(a))return A.hO
t=a.w
if(t===6)return A.hy
if(t===1)return A.eZ
if(t===7)return A.hF
s=A.hT(a)
if(s!=null)return s
if(t===8){r=a.x
if(a.y.every(A.aE)){a.f="$i"+r
if(r==="k")return A.hI
if(a===u.m)return A.hH
return A.hN}}else if(t===10){q=A.i2(a.x,a.y)
p=q==null?A.eZ:q
return p==null?A.eU(p):p}return A.hw},
hT(a){if(a.w===8){if(a===u.S)return A.dE
if(a===u.i||a===u.H)return A.hJ
if(a===u.N)return A.hM
if(a===u.y)return A.ea}return null},
hA(a){var t=this,s=A.hv
if(A.aE(t))s=A.ho
else if(t===u.K)s=A.eU
else if(A.aY(t)){s=A.hx
if(t===u.a3)s=A.eR
else if(t===u.w)s=A.bG
else if(t===u.cG)s=A.hk
else if(t===u.ae)s=A.eT
else if(t===u.dd)s=A.hl
else if(t===u.aQ)s=A.hn}else if(t===u.S)s=A.c
else if(t===u.N)s=A.p
else if(t===u.y)s=A.hj
else if(t===u.H)s=A.eS
else if(t===u.i)s=A.e7
else if(t===u.m)s=A.hm
t.a=s
return t.a(a)},
hw(a){var t=this
if(a==null)return A.aY(t)
return A.ih(v.typeUniverse,A.id(a,t),t)},
hy(a){if(a==null)return!0
return this.x.b(a)},
hN(a){var t,s=this
if(a==null)return A.aY(s)
t=s.f
if(a instanceof A.m)return!!a[t]
return!!J.aD(a)[t]},
hI(a){var t,s=this
if(a==null)return A.aY(s)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
t=s.f
if(a instanceof A.m)return!!a[t]
return!!J.aD(a)[t]},
hH(a){var t=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.m)return!!a[t.f]
return!0}if(typeof a=="function")return!0
return!1},
eY(a){if(typeof a=="object"){if(a instanceof A.m)return u.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
hv(a){var t=this
if(a==null){if(A.aY(t))return a}else if(t.b(a))return a
throw A.z(A.eV(a,t),new Error())},
hx(a){var t=this
if(a==null||t.b(a))return a
throw A.z(A.eV(a,t),new Error())},
eV(a,b){return new A.bA("TypeError: "+A.eE(a,A.M(b,null)))},
eE(a,b){return A.bP(a)+": type '"+A.M(A.eb(a),null)+"' is not a subtype of type '"+b+"'"},
S(a,b){return new A.bA("TypeError: "+A.eE(a,b))},
hF(a){var t=this
return t.x.b(a)||A.e1(v.typeUniverse,t).b(a)},
hK(a){return a!=null},
eU(a){if(a!=null)return a
throw A.z(A.S(a,"Object"),new Error())},
hO(a){return!0},
ho(a){return a},
eZ(a){return!1},
ea(a){return!0===a||!1===a},
hj(a){if(!0===a)return!0
if(!1===a)return!1
throw A.z(A.S(a,"bool"),new Error())},
hk(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.z(A.S(a,"bool?"),new Error())},
e7(a){if(typeof a=="number")return a
throw A.z(A.S(a,"double"),new Error())},
hl(a){if(typeof a=="number")return a
if(a==null)return a
throw A.z(A.S(a,"double?"),new Error())},
dE(a){return typeof a=="number"&&Math.floor(a)===a},
c(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.z(A.S(a,"int"),new Error())},
eR(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.z(A.S(a,"int?"),new Error())},
hJ(a){return typeof a=="number"},
eS(a){if(typeof a=="number")return a
throw A.z(A.S(a,"num"),new Error())},
eT(a){if(typeof a=="number")return a
if(a==null)return a
throw A.z(A.S(a,"num?"),new Error())},
hM(a){return typeof a=="string"},
p(a){if(typeof a=="string")return a
throw A.z(A.S(a,"String"),new Error())},
bG(a){if(typeof a=="string")return a
if(a==null)return a
throw A.z(A.S(a,"String?"),new Error())},
hm(a){if(A.eY(a))return a
throw A.z(A.S(a,"JSObject"),new Error())},
hn(a){if(a==null)return a
if(A.eY(a))return a
throw A.z(A.S(a,"JSObject?"),new Error())},
f0(a,b){var t,s,r
for(t="",s="",r=0;r<a.length;++r,s=", ")t+=s+A.M(a[r],b)
return t},
hS(a,b){var t,s,r,q,p,o,n=a.x,m=a.y
if(""===n)return"("+A.f0(m,b)+")"
t=m.length
s=n.split(",")
r=s.length-t
for(q="(",p="",o=0;o<t;++o,p=", "){q+=p
if(r===0)q+="{"
q+=A.M(m[o],b)
if(r>=0)q+=" "+s[r];++r}return q+"})"},
eW(a2,a3,a4){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=", ",a1=null
if(a4!=null){t=a4.length
if(a3==null)a3=A.f([],u.s)
else a1=a3.length
s=a3.length
for(r=t;r>0;--r)B.a.n(a3,"T"+(s+r))
for(q=u.X,p="<",o="",r=0;r<t;++r,o=a0){n=a3.length
m=n-1-r
if(!(m>=0))return A.h(a3,m)
p=p+o+a3[m]
l=a4[r]
k=l.w
if(!(k===2||k===3||k===4||k===5||l===q))p+=" extends "+A.M(l,a3)}p+=">"}else p=""
q=a2.x
j=a2.y
i=j.a
h=i.length
g=j.b
f=g.length
e=j.c
d=e.length
c=A.M(q,a3)
for(b="",a="",r=0;r<h;++r,a=a0)b+=a+A.M(i[r],a3)
if(f>0){b+=a+"["
for(a="",r=0;r<f;++r,a=a0)b+=a+A.M(g[r],a3)
b+="]"}if(d>0){b+=a+"{"
for(a="",r=0;r<d;r+=3,a=a0){b+=a
if(e[r+1])b+="required "
b+=A.M(e[r+2],a3)+" "+e[r]}b+="}"}if(a1!=null){a3.toString
a3.length=a1}return p+"("+b+") => "+c},
M(a,b){var t,s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){t=a.x
s=A.M(t,b)
r=t.w
return(r===11||r===12?"("+s+")":s)+"?"}if(m===7)return"FutureOr<"+A.M(a.x,b)+">"
if(m===8){q=A.hX(a.x)
p=a.y
return p.length>0?q+("<"+A.f0(p,b)+">"):q}if(m===10)return A.hS(a,b)
if(m===11)return A.eW(a,b,null)
if(m===12)return A.eW(a.x,b,a.y)
if(m===13){o=a.x
n=b.length
o=n-1-o
if(!(o>=0&&o<n))return A.h(b,o)
return b[o]}return"?"},
hX(a){var t=A.f8(a)
if(t!=null)return t
return"minified:"+a},
hi(a,b){var t=a.tR[b]
while(typeof t=="string")t=a.tR[t]
return t},
hh(a,b){var t,s,r,q,p,o=a.eT,n=o[b]
if(n==null)return A.dA(a,b,!1)
else if(typeof n=="number"){t=n
s=A.bD(a,5,"#")
r=A.dC(t)
for(q=0;q<t;++q)r[q]=s
p=A.bC(a,b,r)
o[b]=p
return p}else return n},
hg(a,b){return A.eP(a.tR,b)},
hf(a,b){return A.eP(a.eT,b)},
dA(a,b,c){var t,s=a.eC,r=s.get(b)
if(r!=null)return r
t=A.eN(a,null,b,!1)
s.set(b,t)
return t},
bE(a,b,c){var t,s,r=b.z
if(r==null)r=b.z=new Map()
t=r.get(c)
if(t!=null)return t
s=A.eN(a,b,c,!0)
r.set(c,s)
return s},
eO(a,b,c){var t,s,r,q=b.Q
if(q==null)q=b.Q=new Map()
t=c.as
s=q.get(t)
if(s!=null)return s
r=A.e5(a,b,c.w===9?c.y:[c])
q.set(t,r)
return r},
eN(a,b,c,d){return A.h7(A.h1(a,b,c,d))},
ah(a,b){b.a=A.hA
b.b=A.hB
return b},
bD(a,b,c){var t,s,r=a.eC.get(c)
if(r!=null)return r
t=new A.V(null,null)
t.w=b
t.as=c
s=A.ah(a,t)
a.eC.set(c,s)
return s},
eL(a,b,c){var t,s=b.as+"?",r=a.eC.get(s)
if(r!=null)return r
t=A.hd(a,b,s,c)
a.eC.set(s,t)
return t},
hd(a,b,c,d){var t,s,r
if(d){t=b.w
s=!0
if(!A.aE(b))if(!(b===u.b||b===u.T))if(t!==6)s=t===7&&A.aY(b.x)
if(s)return b
else if(t===1)return u.b}r=new A.V(null,null)
r.w=6
r.x=b
r.as=c
return A.ah(a,r)},
eK(a,b,c){var t,s=b.as+"/",r=a.eC.get(s)
if(r!=null)return r
t=A.hb(a,b,s,c)
a.eC.set(s,t)
return t},
hb(a,b,c,d){var t,s
if(d){t=b.w
if(A.aE(b)||b===u.K)return b
else if(t===1)return A.bC(a,"eq",[b])
else if(b===u.b||b===u.T)return u.bc}s=new A.V(null,null)
s.w=7
s.x=b
s.as=c
return A.ah(a,s)},
he(a,b){var t,s,r=""+b+"^",q=a.eC.get(r)
if(q!=null)return q
t=new A.V(null,null)
t.w=13
t.x=b
t.as=r
s=A.ah(a,t)
a.eC.set(r,s)
return s},
bB(a){var t,s,r,q=a.length
for(t="",s="",r=0;r<q;++r,s=",")t+=s+a[r].as
return t},
ha(a){var t,s,r,q,p,o=a.length
for(t="",s="",r=0;r<o;r+=3,s=","){q=a[r]
p=a[r+1]?"!":":"
t+=s+q+p+a[r+2].as}return t},
bC(a,b,c){var t,s,r,q=b
if(c.length>0)q+="<"+A.bB(c)+">"
t=a.eC.get(q)
if(t!=null)return t
s=new A.V(null,null)
s.w=8
s.x=b
s.y=c
if(c.length>0)s.c=c[0]
s.as=q
r=A.ah(a,s)
a.eC.set(q,r)
return r},
e5(a,b,c){var t,s,r,q,p,o
if(b.w===9){t=b.x
s=b.y.concat(c)}else{s=c
t=b}r=t.as+(";<"+A.bB(s)+">")
q=a.eC.get(r)
if(q!=null)return q
p=new A.V(null,null)
p.w=9
p.x=t
p.y=s
p.as=r
o=A.ah(a,p)
a.eC.set(r,o)
return o},
eM(a,b,c){var t,s,r="+"+(b+"("+A.bB(c)+")"),q=a.eC.get(r)
if(q!=null)return q
t=new A.V(null,null)
t.w=10
t.x=b
t.y=c
t.as=r
s=A.ah(a,t)
a.eC.set(r,s)
return s},
eJ(a,b,c){var t,s,r,q,p,o=b.as,n=c.a,m=n.length,l=c.b,k=l.length,j=c.c,i=j.length,h="("+A.bB(n)
if(k>0){t=m>0?",":""
h+=t+"["+A.bB(l)+"]"}if(i>0){t=m>0?",":""
h+=t+"{"+A.ha(j)+"}"}s=o+(h+")")
r=a.eC.get(s)
if(r!=null)return r
q=new A.V(null,null)
q.w=11
q.x=b
q.y=c
q.as=s
p=A.ah(a,q)
a.eC.set(s,p)
return p},
e6(a,b,c,d){var t,s=b.as+("<"+A.bB(c)+">"),r=a.eC.get(s)
if(r!=null)return r
t=A.hc(a,b,c,s,d)
a.eC.set(s,t)
return t},
hc(a,b,c,d,e){var t,s,r,q,p,o,n,m
if(e){t=c.length
s=A.dC(t)
for(r=0,q=0;q<t;++q){p=c[q]
if(p.w===1){s[q]=p;++r}}if(r>0){o=A.aA(a,b,s,0)
n=A.aW(a,c,s,0)
return A.e6(a,o,n,c!==n)}}m=new A.V(null,null)
m.w=12
m.x=b
m.y=c
m.as=d
return A.ah(a,m)},
h1(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
h7(a){var t,s,r,q,p,o,n,m=a.r,l=a.s
for(t=m.length,s=0;s<t;){r=m.charCodeAt(s)
if(r>=48&&r<=57)s=A.h3(s+1,r,m,l)
else if((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124)s=A.eH(a,s,m,l,!1)
else if(r===46)s=A.eH(a,s,m,l,!0)
else{++s
switch(r){case 44:break
case 58:l.push(!1)
break
case 33:l.push(!0)
break
case 59:l.push(A.ay(a.u,a.e,l.pop()))
break
case 94:l.push(A.he(a.u,l.pop()))
break
case 35:l.push(A.bD(a.u,5,"#"))
break
case 64:l.push(A.bD(a.u,2,"@"))
break
case 126:l.push(A.bD(a.u,3,"~"))
break
case 60:l.push(a.p)
a.p=l.length
break
case 62:A.h5(a,l)
break
case 38:A.h4(a,l)
break
case 63:q=a.u
l.push(A.eL(q,A.ay(q,a.e,l.pop()),a.n))
break
case 47:q=a.u
l.push(A.eK(q,A.ay(q,a.e,l.pop()),a.n))
break
case 40:l.push(-3)
l.push(a.p)
a.p=l.length
break
case 41:A.h2(a,l)
break
case 91:l.push(a.p)
a.p=l.length
break
case 93:p=l.splice(a.p)
A.eI(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-1)
break
case 123:l.push(a.p)
a.p=l.length
break
case 125:p=l.splice(a.p)
A.h8(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-2)
break
case 43:o=m.indexOf("(",s)
l.push(m.substring(s,o))
l.push(-4)
l.push(a.p)
a.p=l.length
s=o+1
break
default:throw"Bad character "+r}}}n=l.pop()
return A.ay(a.u,a.e,n)},
h3(a,b,c,d){var t,s,r=b-48
for(t=c.length;a<t;++a){s=c.charCodeAt(a)
if(!(s>=48&&s<=57))break
r=r*10+(s-48)}d.push(r)
return a},
eH(a,b,c,d,e){var t,s,r,q,p,o,n=b+1
for(t=c.length;n<t;++n){s=c.charCodeAt(n)
if(s===46){if(e)break
e=!0}else{if(!((((s|32)>>>0)-97&65535)<26||s===95||s===36||s===124))r=s>=48&&s<=57
else r=!0
if(!r)break}}q=c.substring(b,n)
if(e){t=a.u
p=a.e
if(p.w===9)p=p.x
o=A.hi(t,p.x)[q]
if(o==null)A.Y('No "'+q+'" in "'+A.fU(p)+'"')
d.push(A.bE(t,p,o))}else d.push(q)
return n},
h5(a,b){var t,s=a.u,r=A.eG(a,b),q=b.pop()
if(typeof q=="string")b.push(A.bC(s,q,r))
else{t=A.ay(s,a.e,q)
switch(t.w){case 11:b.push(A.e6(s,t,r,a.n))
break
default:b.push(A.e5(s,t,r))
break}}},
h2(a,b){var t,s,r,q=a.u,p=b.pop(),o=null,n=null
if(typeof p=="number")switch(p){case-1:o=b.pop()
break
case-2:n=b.pop()
break
default:b.push(p)
break}else b.push(p)
t=A.eG(a,b)
p=b.pop()
switch(p){case-3:p=b.pop()
if(o==null)o=q.sEA
if(n==null)n=q.sEA
s=A.ay(q,a.e,p)
r=new A.cf()
r.a=t
r.b=o
r.c=n
b.push(A.eJ(q,s,r))
return
case-4:b.push(A.eM(q,b.pop(),t))
return
default:throw A.d(A.bJ("Unexpected state under `()`: "+A.r(p)))}},
h4(a,b){var t=b.pop()
if(0===t){b.push(A.bD(a.u,1,"0&"))
return}if(1===t){b.push(A.bD(a.u,4,"1&"))
return}throw A.d(A.bJ("Unexpected extended operation "+A.r(t)))},
eG(a,b){var t=b.splice(a.p)
A.eI(a.u,a.e,t)
a.p=b.pop()
return t},
ay(a,b,c){if(typeof c=="string")return A.bC(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.h6(a,b,c)}else return c},
eI(a,b,c){var t,s=c.length
for(t=0;t<s;++t)c[t]=A.ay(a,b,c[t])},
h8(a,b,c){var t,s=c.length
for(t=2;t<s;t+=3)c[t]=A.ay(a,b,c[t])},
h6(a,b,c){var t,s,r=b.w
if(r===9){if(c===0)return b.x
t=b.y
s=t.length
if(c<=s)return t[c-1]
c-=s
b=b.x
r=b.w}else if(c===0)return b
if(r!==8)throw A.d(A.bJ("Indexed base must be an interface type"))
t=b.y
if(c<=t.length)return t[c-1]
throw A.d(A.bJ("Bad index "+c+" for "+b.k(0)))},
ih(a,b,c){var t,s=b.d
if(s==null)s=b.d=new Map()
t=s.get(c)
if(t==null){t=A.v(a,b,null,c,null)
s.set(c,t)}return t},
v(a,b,c,d,e){var t,s,r,q,p,o,n,m,l,k,j
if(b===d)return!0
if(A.aE(d))return!0
t=b.w
if(t===4)return!0
if(A.aE(b))return!1
if(b.w===1)return!0
s=t===13
if(s)if(A.v(a,c[b.x],c,d,e))return!0
r=d.w
q=u.b
if(b===q||b===u.T){if(r===7)return A.v(a,b,c,d.x,e)
return d===q||d===u.T||r===6}if(d===u.K){if(t===7)return A.v(a,b.x,c,d,e)
return t!==6}if(t===7){if(!A.v(a,b.x,c,d,e))return!1
return A.v(a,A.e1(a,b),c,d,e)}if(t===6)return A.v(a,q,c,d,e)&&A.v(a,b.x,c,d,e)
if(r===7){if(A.v(a,b,c,d.x,e))return!0
return A.v(a,b,c,A.e1(a,d),e)}if(r===6)return A.v(a,b,c,q,e)||A.v(a,b,c,d.x,e)
if(s)return!1
q=t!==11
if((!q||t===12)&&d===u.Z)return!0
p=t===10
if(p&&d===u.cY)return!0
if(r===12){if(b===u.M)return!0
if(t!==12)return!1
o=b.y
n=d.y
m=o.length
if(m!==n.length)return!1
c=c==null?o:o.concat(c)
e=e==null?n:n.concat(e)
for(l=0;l<m;++l){k=o[l]
j=n[l]
if(!A.v(a,k,c,j,e)||!A.v(a,j,e,k,c))return!1}return A.eX(a,b.x,c,d.x,e)}if(r===11){if(b===u.M)return!0
if(q)return!1
return A.eX(a,b,c,d,e)}if(t===8){if(r!==8)return!1
return A.hG(a,b,c,d,e)}if(p&&r===10)return A.hL(a,b,c,d,e)
return!1},
eX(a2,a3,a4,a5,a6){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
if(!A.v(a2,a3.x,a4,a5.x,a6))return!1
t=a3.y
s=a5.y
r=t.a
q=s.a
p=r.length
o=q.length
if(p>o)return!1
n=o-p
m=t.b
l=s.b
k=m.length
j=l.length
if(p+k<o+j)return!1
for(i=0;i<p;++i){h=r[i]
if(!A.v(a2,q[i],a6,h,a4))return!1}for(i=0;i<n;++i){h=m[i]
if(!A.v(a2,q[p+i],a6,h,a4))return!1}for(i=0;i<j;++i){h=m[n+i]
if(!A.v(a2,l[i],a6,h,a4))return!1}g=t.c
f=s.c
e=g.length
d=f.length
for(c=0,b=0;b<d;b+=3){a=f[b]
for(;;){if(c>=e)return!1
a0=g[c]
c+=3
if(a<a0)return!1
a1=g[c-2]
if(a0<a){if(a1)return!1
continue}h=f[b+1]
if(a1&&!h)return!1
h=g[c-1]
if(!A.v(a2,f[b+2],a6,h,a4))return!1
break}}while(c<e){if(g[c+1])return!1
c+=3}return!0},
hG(a,b,c,d,e){var t,s,r,q,p,o=b.x,n=d.x
while(o!==n){t=a.tR[o]
if(t==null)return!1
if(typeof t=="string"){o=t
continue}s=t[n]
if(s==null)return!1
r=s.length
q=r>0?new Array(r):v.typeUniverse.sEA
for(p=0;p<r;++p)q[p]=A.bE(a,b,s[p])
return A.eQ(a,q,null,c,d.y,e)}return A.eQ(a,b.y,null,c,d.y,e)},
eQ(a,b,c,d,e,f){var t,s=b.length
for(t=0;t<s;++t)if(!A.v(a,b[t],d,e[t],f))return!1
return!0},
hL(a,b,c,d,e){var t,s=b.y,r=d.y,q=s.length
if(q!==r.length)return!1
if(b.x!==d.x)return!1
for(t=0;t<q;++t)if(!A.v(a,s[t],c,r[t],e))return!1
return!0},
aY(a){var t=a.w,s=!0
if(!(a===u.b||a===u.T))if(!A.aE(a))if(t!==6)s=t===7&&A.aY(a.x)
return s},
aE(a){var t=a.w
return t===2||t===3||t===4||t===5||a===u.X},
eP(a,b){var t,s,r=Object.keys(b),q=r.length
for(t=0;t<q;++t){s=r[t]
a[s]=b[s]}},
dC(a){return a>0?new Array(a):v.typeUniverse.sEA},
V:function V(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
cf:function cf(){this.c=this.b=this.a=null},
dz:function dz(a){this.a=a},
ce:function ce(){},
bA:function bA(a){this.a=a},
A(a,b,c){return b.i("@<0>").t(c).i("et<1,2>").a(A.i4(a,new A.ad(b.i("@<0>").t(c).i("ad<1,2>"))))},
bc(a,b){return new A.ad(a.i("@<0>").t(b).i("ad<1,2>"))},
fM(a){return new A.aw(a.i("aw<0>"))},
eu(a){return new A.aw(a.i("aw<0>"))},
e4(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t},
eF(a,b,c){var t=new A.ax(a,b,c.i("ax<0>"))
t.c=a.e
return t},
e_(a){var t,s
if(A.ee(a))return"{...}"
t=new A.aR("")
try{s={}
B.a.n($.N,a)
t.a+="{"
s.a=!0
a.O(0,new A.cO(s,t))
t.a+="}"}finally{if(0>=$.N.length)return A.h($.N,-1)
$.N.pop()}s=t.a
return s.charCodeAt(0)==0?s:s},
aw:function aw(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
cj:function cj(a){this.a=a
this.b=null},
ax:function ax(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
n:function n(){},
C:function C(){},
cO:function cO(a,b){this.a=a
this.b=b},
aP:function aP(){},
bz:function bz(){},
hQ(a,b){var t,s,r,q=null
try{q=JSON.parse(a)}catch(s){t=A.fa(s)
r=A.cy(String(t))
throw A.d(r)}r=A.dD(q)
return r},
dD(a){var t
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.ch(a,Object.create(null))
for(t=0;t<a.length;++t)a[t]=A.dD(a[t])
return a},
es(a,b,c){return new A.b8(a,b)},
ht(a){return a.q()},
h_(a,b){return new A.dv(a,[],A.i1())},
h0(a,b,c){var t,s=new A.aR(""),r=A.h_(s,b)
r.Z(a)
t=s.a
return t.charCodeAt(0)==0?t:t},
ch:function ch(a,b){this.a=a
this.b=b
this.c=null},
ci:function ci(a){this.a=a},
bM:function bM(){},
bO:function bO(){},
b8:function b8(a,b){this.a=a
this.b=b},
bZ:function bZ(a,b){this.a=a
this.b=b},
cJ:function cJ(){},
cL:function cL(a){this.b=a},
cK:function cK(a){this.a=a},
dw:function dw(){},
dx:function dx(a,b){this.a=a
this.b=b},
dv:function dv(a,b,c){this.c=a
this.a=b
this.b=c},
cl(a){var t=A.fR(a,null)
if(t!=null)return t
throw A.d(A.cy(a))},
cN(a,b,c,d){var t,s=c?J.er(a,d):J.fJ(a,d)
if(a!==0&&b!=null)for(t=0;t<s.length;++t)s[t]=b
return s},
fN(a,b,c){var t,s,r=A.f([],c.i("i<0>"))
for(t=a.length,s=0;s<a.length;a.length===t||(0,A.q)(a),++s)B.a.n(r,c.a(a[s]))
r.$flags=1
return r},
a_(a,b){var t,s
if(Array.isArray(a))return A.f(a.slice(0),b.i("i<0>"))
t=A.f([],b.i("i<0>"))
for(s=J.O(a);s.l();)B.a.n(t,s.gm())
return t},
ev(a,b){var t=A.fN(a,!1,b)
t.$flags=3
return t},
ez(a,b,c){var t=J.O(b)
if(!t.l())return a
if(c.length===0){do a+=A.r(t.gm())
while(t.l())}else{a+=A.r(t.gm())
while(t.l())a=a+c+A.r(t.gm())}return a},
fC(a,b,c){var t,s
for(t=0;t<5;++t){s=a[t]
if(s.b===b)return s}throw A.d(A.cp(b,"name","No enum value with that name"))},
bP(a){if(typeof a=="number"||A.ea(a)||a==null)return J.aZ(a)
if(typeof a=="string")return JSON.stringify(a)
return A.ex(a)},
bJ(a){return new A.bI(a)},
aH(a){return new A.a3(!1,null,null,a)},
cp(a,b,c){return new A.a3(!0,a,b,c)},
c4(a,b,c,d,e){return new A.aO(b,c,!0,a,d,"Invalid value")},
fT(a,b,c){if(0>a||a>c)throw A.d(A.c4(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.d(A.c4(b,a,c,"end",null))
return b}return c},
cQ(a,b){if(a<0)throw A.d(A.c4(a,0,null,b,null))
return a},
cH(a,b,c,d){return new A.bS(b,!0,a,d,"Index out of range")},
eD(a){return new A.bs(a)},
eC(a){return new A.c9(a)},
bp(a){return new A.bo(a)},
E(a){return new A.bN(a)},
cy(a){return new A.cx(a)},
fI(a,b,c){var t,s
if(A.ee(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}t=A.f([],u.s)
B.a.n($.N,a)
try{A.hP(a,t)}finally{if(0>=$.N.length)return A.h($.N,-1)
$.N.pop()}s=A.ez(b,u.q.a(t),", ")+c
return s.charCodeAt(0)==0?s:s},
dX(a,b,c){var t,s
if(A.ee(a))return b+"..."+c
t=new A.aR(b)
B.a.n($.N,a)
try{s=t
s.a=A.ez(s.a,a,", ")}finally{if(0>=$.N.length)return A.h($.N,-1)
$.N.pop()}t.a+=c
s=t.a
return s.charCodeAt(0)==0?s:s},
hP(a,b){var t,s,r,q,p,o,n,m=a.gp(a),l=0,k=0
for(;;){if(!(l<80||k<3))break
if(!m.l())return
t=A.r(m.gm())
B.a.n(b,t)
l+=t.length+2;++k}if(!m.l()){if(k<=5)return
if(0>=b.length)return A.h(b,-1)
s=b.pop()
if(0>=b.length)return A.h(b,-1)
r=b.pop()}else{q=m.gm();++k
if(!m.l()){if(k<=4){B.a.n(b,A.r(q))
return}s=A.r(q)
if(0>=b.length)return A.h(b,-1)
r=b.pop()
l+=s.length+2}else{p=m.gm();++k
for(;m.l();q=p,p=o){o=m.gm();++k
if(k>100){for(;;){if(!(l>75&&k>3))break
if(0>=b.length)return A.h(b,-1)
l-=b.pop().length+2;--k}B.a.n(b,"...")
return}}r=A.r(q)
s=A.r(p)
l+=s.length+r.length+4}}if(k>b.length+2){l+=5
n="..."}else n=null
for(;;){if(!(l>80&&b.length>3))break
if(0>=b.length)return A.h(b,-1)
l-=b.pop().length+2
if(n==null){l+=5
n="..."}}if(n!=null)B.a.n(b,n)
B.a.n(b,r)
B.a.n(b,s)},
e0(a,b,c,d){var t
if(B.f===c){t=B.b.gv(a)
b=J.Z(b)
return A.de(A.a8(A.a8($.cn(),t),b))}if(B.f===d){t=B.b.gv(a)
b=J.Z(b)
c=J.Z(c)
return A.de(A.a8(A.a8(A.a8($.cn(),t),b),c))}t=B.b.gv(a)
b=J.Z(b)
c=J.Z(c)
d=J.Z(d)
d=A.de(A.a8(A.a8(A.a8(A.a8($.cn(),t),b),c),d))
return d},
fQ(a){var t,s,r=$.cn()
for(t=a.length,s=0;s<a.length;a.length===t||(0,A.q)(a),++s)r=A.a8(r,J.Z(a[s]))
return A.de(r)},
cd:function cd(){},
u:function u(){},
bI:function bI(a){this.a=a},
br:function br(){},
a3:function a3(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aO:function aO(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bS:function bS(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bs:function bs(a){this.a=a},
c9:function c9(a){this.a=a},
bo:function bo(a){this.a=a},
bN:function bN(a){this.a=a},
bn:function bn(){},
dt:function dt(a){this.a=a},
cx:function cx(a){this.a=a},
e:function e(){},
o:function o(a,b,c){this.a=a
this.b=b
this.$ti=c},
bh:function bh(){},
m:function m(){},
aR:function aR(a){this.a=a},
cg:function cg(a){this.a=a},
ie(a){var t,s
u.e.a(a)
t=a==null?B.k:a
s=u.S
return t.K(0,new A.dM(),s,s)},
fD(a){var t,s,r,q,p=A.f([],u.x)
for(t=J.aa(a,u.P),s=t.$ti,t=new A.L(t,t.gj(0),s.i("L<n.E>")),r=u.U,s=s.i("n.E");t.l();){q=t.d
if(q==null)q=s.a(q)
p.push(new A.Q(A.p(q.h(0,"id")),A.c(q.h(0,"weight")),r))}return new A.cv(p)},
fH(a){var t,s,r,q=A.p(a.h(0,"coinSymbol")),p=A.c(a.h(0,"triggerCount")),o=A.c(a.h(0,"respins")),n=A.c(a.h(0,"landChancePer10000")),m=A.f([],u.D)
for(t=J.aa(u.j.a(a.h(0,"values")),u.P),s=t.$ti,t=new A.L(t,t.gj(0),s.i("L<n.E>")),s=s.i("n.E");t.l();){r=t.d
if(r==null)r=s.a(r)
m.push(new A.am(A.c(r.h(0,"multiplier")),A.c(r.h(0,"weight")),A.bG(r.h(0,"label"))))}return new A.cE(q,p,o,n,m,A.c(a.h(0,"grandMultiplier")))},
fG(a){var t,s,r,q,p=A.c(a.h(0,"holdChancePer1000")),o=A.c(a.h(0,"nudgeChancePer1000")),n=A.f([],u.aO)
for(t=J.aa(u.j.a(a.h(0,"nudges")),u.P),s=t.$ti,t=new A.L(t,t.gj(0),s.i("L<n.E>")),r=u.cL,s=s.i("n.E");t.l();){q=t.d
if(q==null)q=s.a(q)
n.push(new A.Q(A.c(q.h(0,"count")),A.c(q.h(0,"weight")),r))}return new A.cD(p,o,n)},
dM:function dM(){},
Q:function Q(a,b,c){this.a=a
this.b=b
this.$ti=c},
cv:function cv(a){this.a=a},
am:function am(a,b,c){this.a=a
this.b=b
this.c=c},
cE:function cE(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
cF:function cF(){},
cD:function cD(a,b,c){this.a=a
this.b=b
this.c=c},
dh:function dh(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fV(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,a0,a1,a2,a3,a4){var t,s,r,q=A.bc(u.N,u.f)
for(t=a1.length,s=0;s<a1.length;a1.length===t||(0,A.q)(a1),++s){r=a1[s]
q.B(0,r.a,r)}q=new A.cS(j,a3,o,p,a1,a,f,m,n,a0,g,e,c,k,b,d,a2,i,h,a4,q)
q.b2()
return q},
fW(b2){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=null,a5="baseReelCounts",a6="freeReelCounts",a7="freeSpins",a8="holdNudge",a9=u.j,b0=J.co(a9.a(b2.h(0,"symbols")),new A.cU(),u.f),b1=A.a_(b0,b0.$ti.i("B.E"))
b0=A.I(b1)
t=b0.i("a7<1,b>")
s=A.a_(new A.a7(b1,b0.i("b(1)").a(new A.cV()),t),t.i("B.E"))
b0=u.e
t=b0.a(b2.h(0,"stacks"))
if(t==null)t=B.k
r=u.N
q=u.S
p=new A.d_(b2,s,t.K(0,new A.cW(),r,q))
t=A.p(b2.h(0,"id"))
o=A.p(b2.h(0,"name"))
n=A.c(b2.h(0,"version"))
m=A.c(b2.h(0,"reels"))
l=A.c(b2.h(0,"rows"))
k=p.$1(a5)
j=b2.h(0,a6)==null?p.$1(a5):p.$1(a6)
i=u._
h=i.a(b2.h(0,"paylines"))
if(h==null)h=B.q
h=J.co(h,new A.cX(),u.L)
h=A.a_(h,h.$ti.i("B.E"))
g=u.P
r=g.a(b2.h(0,"pays")).K(0,new A.cY(),r,u.cI)
b0=b0.a(b2.h(0,"scatterPays"))
if(b0==null)b0=B.k
b0=b0.K(0,new A.cZ(),q,q)
f=A.f([],u.Q)
i=i.a(b2.h(0,"groupPays"))
i=J.O(i==null?B.q:i)
while(i.l())f.push(A.fF(g.a(i.gm())))
i=b2.h(0,a7)==null?a4:A.fE(g.a(b2.h(0,a7)))
e=b2.h(0,"bonus")==null?a4:A.ft(g.a(b2.h(0,"bonus")))
d=A.c(b2.h(0,"maxWinMultiplier"))
c=J.aa(a9.a(b2.h(0,"betPerLineLevels")),q)
c=c.aD(c)
b=A.c(b2.h(0,"defaultLines"))
a=A.bG(b2.h(0,"type"))
if(a==null)a="lines"
a0=b2.h(0,"holdWin")==null?a4:A.fH(g.a(b2.h(0,"holdWin")))
a1=b2.h(0,a8)==null?a4:A.fG(g.a(b2.h(0,a8)))
if(b2.h(0,"ways")==null)a9=a4
else{g=g.a(b2.h(0,"ways"))
a2=A.c(g.h(0,"minRows"))
a3=A.c(g.h(0,"maxRows"))
q=J.aa(a9.a(g.h(0,"heightWeights")),q)
a9=A.c(g.h(0,"betMultiplier"))
g=g.h(0,"freeTumbleStep")
a9=new A.dh(a2,a3,q,a9,A.c(g==null?1:g))}return A.fV(k,c,e,b,i,j,f,a1,a0,t,d,o,h,r,m,l,b0,b1,a,n,a9)},
fF(a){var t=A.p(a.h(0,"name")),s=J.aa(u.j.a(a.h(0,"symbols")),u.N),r=u.S
return new A.bQ(t,s.bl(s),u.P.a(a.h(0,"pays")).K(0,new A.cC(),r,r))},
fE(a){var t,s,r,q="retrigger",p="expanding",o=u.S
o=u.P.a(a.h(0,"awards")).K(0,new A.cA(),o,o)
t=A.c(a.h(0,"multiplier"))
s=A.c(a.h(0,"maxSpins"))
r=a.h(0,q)==null?null:A.ie(a.h(0,q))
return new A.cz(r,a.h(0,p)==null?null:A.fD(u.j.a(a.h(0,p))),o,t,s)},
ft(a){var t=A.c(a.h(0,"triggerCount")),s=J.co(u.j.a(a.h(0,"segments")),new A.cr(),u.Y)
s=A.a_(s,s.$ti.i("B.E"))
return new A.cq(t,s)},
eA(a,b,c){var t,s,r,q,p,o,n,m,l,k,j,i,h,g
if(c.gF(c)){t=u.N
s=A.bc(t,u.S)
for(r=new A.ar(a,A.j(a).i("ar<1,2>")).gp(0);r.l();){q=r.d
p=q.a
o=q.b
n=c.h(0,p)
s.B(0,p,B.b.aJ(o,n==null?1:n))}r=A.f([],u.s)
for(s=A.eA(s,b,B.J),p=s.length,m=0;m<s.length;s.length===p||(0,A.q)(s),++m){l=s[m]
o=c.h(0,l)
B.a.S(r,A.cN(o==null?1:o,l,!1,t))}return r}t=A.j(a)
k=new A.bb(a,t.i("bb<2>")).D(0,0,new A.dc(),u.S)
j=A.f([],u.an)
for(s=A.dW(b,0,u.N),r=J.O(s.a),p=s.b,s=new A.T(r,p,A.j(s).i("T<1>"));s.l();){o=s.c
o=o>=0?new A.R(p+o,r.gm()):A.Y(A.aJ())
i=o.a
l=o.b
h=a.h(0,l)
if(h==null)h=0
for(o=i*0.000001,g=0;g<h;++g)B.a.n(j,new A.by((g+0.5)*k/h+o,i,l))}for(t=new A.as(a,a.r,a.e,t.i("as<1>"));t.l();){s=t.d
if(!B.a.A(b,s))throw A.d(A.cy("s\xedmbolo desconocido en tira: "+s))}B.a.aH(j,new A.dd())
t=A.f([],u.s)
for(s=j.length,m=0;m<j.length;j.length===s||(0,A.q)(j),++m)t.push(j[m].c)
return t},
cS:function cS(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,a0){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.y=i
_.z=j
_.Q=k
_.as=l
_.at=m
_.ax=n
_.ay=o
_.ch=p
_.CW=q
_.cx=r
_.cy=s
_.db=t
_.dx=a0},
cU:function cU(){},
cV:function cV(){},
cW:function cW(){},
d_:function d_(a,b,c){this.a=a
this.b=b
this.c=c},
d1:function d1(a,b){this.a=a
this.b=b},
d0:function d0(){},
cX:function cX(){},
cY:function cY(){},
cT:function cT(){},
cZ:function cZ(){},
d2:function d2(a){this.a=a},
d3:function d3(a){this.a=a},
d4:function d4(a){this.a=a},
d5:function d5(){},
bQ:function bQ(a,b,c){this.a=a
this.b=b
this.c=c},
cC:function cC(){},
cz:function cz(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
cA:function cA(){},
af:function af(a,b){this.a=a
this.b=b},
cq:function cq(a,b){this.a=a
this.b=b},
cs:function cs(){},
cr:function cr(){},
dc:function dc(){},
dd:function dd(){},
a1:function a1(a,b){this.a=a
this.b=b},
a0:function a0(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
f_(a){var t,s,r,q,p=A.f([],u.a4)
for(t=a.length,s=u.t,r=0;r<a.length;a.length===t||(0,A.q)(a),++r){q=a[r]
p.push(A.f([q.a,q.b],s))}return p},
bl:function bl(a,b){this.a=a
this.b=b},
aq:function aq(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
cw:function cw(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ac:function ac(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bm:function bm(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
db:function db(){},
ds:function ds(a,b,c){this.a=a
this.b=b
this.c=c},
bR:function bR(a,b){this.a=a
this.b=b},
cG:function cG(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bj:function bj(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n},
av:function av(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
ak:function ak(a,b,c){this.a=a
this.b=b
this.c=c},
ct:function ct(){},
cc:function cc(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dq:function dq(){},
dr:function dr(){},
dp:function dp(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
c6:function c6(a){this.a=a},
f6(a,b,c){var t,s,r,q,p=b.a.H(B.a.D(a,0,new A.dS(c),u.S))
for(t=a.length,s=0;s<t;++s){r=a[s]
q=r.b
if(p<q)return r.a
p-=q}throw A.d(A.bp("lista ponderada vac\xeda"))},
dS:function dS(a){this.a=a},
aQ:function aQ(a){this.a=a},
d9:function d9(){},
da:function da(){},
d8:function d8(){},
d7:function d7(a,b){this.a=a
this.b=b},
d6:function d6(a){this.a=a},
cb:function cb(a,b){this.a=a
this.b=b},
di:function di(){},
dl:function dl(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
dm:function dm(a){this.a=a},
dk:function dk(a){this.a=a},
dn:function dn(){},
dj:function dj(a){this.a=a},
hz(a){var t,s,r,q,p,o,n=A.f([],u.J)
for(t=a.f,s=t.length,r=u.N,q=u.K,p=0;p<t.length;t.length===s||(0,A.q)(t),++p){o=t[p]
n.push(A.A(["id",o.a,"name",o.b,"kind",o.c.b,"multiplier",o.d],r,q))}return B.c.Y(A.A(["id",a.a,"type",a.CW,"reels",a.d,"rows",a.e,"symbols",n,"base",a.r,"free",a.w],r,q),null)},
hR(a,b,c,d){var t,s,r,q,p=null,o=$.e8.h(0,a)
o.toString
if(o instanceof A.aQ){t=$.ck.h(0,a)
if(d!=null){if(t==null||!t.z)throw A.d(A.bp("RETENER no est\xe1 disponible"))
s=J.aa(u.j.a(B.c.a7(d,p)),u.y)}else s=p
r=$.eh()
q=o.aC(b,s,s==null?p:t.e.b,c,r)
$.ck.B(0,a,q)
return B.c.Y(q.q(),p)}return B.c.Y(o.aB(b,c,$.eh()).q(),p)},
ij(){var t,s,r="Attempting to rewrap a JS function.",q={},p=new A.dO()
if(typeof p=="function")A.Y(A.aH(r))
t=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.hp,p)
s=$.eg()
t[s]=p
q.load=t
p=new A.dP()
if(typeof p=="function")A.Y(A.aH(r))
t=function(a,b){return function(c,d,e,f){return a(b,c,d,e,f,arguments.length)}}(A.hr,p)
t[s]=p
q.play=t
p=new A.dQ()
if(typeof p=="function")A.Y(A.aH(r))
t=function(a,b){return function(c,d){return a(b,c,d,arguments.length)}}(A.hq,p)
t[s]=p
q.nudge=t
v.G.NJEngine=q},
dO:function dO(){},
dP:function dP(){},
dQ:function dQ(){},
f8(a){return v.mangledGlobalNames[a]},
io(a){throw A.z(new A.c_("Field '"+a+"' has been assigned during initialization."),new Error())},
hp(a,b,c){u.Z.a(a)
if(A.c(c)>=1)return a.$1(b)
return a.$0()},
hq(a,b,c,d){u.Z.a(a)
A.c(d)
if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()},
hr(a,b,c,d,e,f){u.Z.a(a)
A.c(f)
if(f>=4)return a.$4(b,c,d,e)
if(f===3)return a.$3(b,c,d)
if(f===2)return a.$2(b,c)
if(f===1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.dY.prototype={}
J.bT.prototype={
N(a,b){return a===b},
gv(a){return A.c2(a)},
k(a){return"Instance of '"+A.c3(a)+"'"},
gI(a){return A.aB(A.e9(this))}}
J.bV.prototype={
k(a){return String(a)},
gv(a){return a?519018:218159},
gI(a){return A.aB(u.y)},
$iG:1,
$it:1}
J.b6.prototype={
N(a,b){return null==b},
k(a){return"null"},
gv(a){return 0},
$iG:1}
J.b7.prototype={$iP:1}
J.ae.prototype={
gv(a){return 0},
k(a){return String(a)}}
J.c1.prototype={}
J.aS.prototype={}
J.a6.prototype={
k(a){var t=a[$.fb()]
if(t==null)t=a[$.eg()]
if(t==null)return this.aI(a)
return"JavaScript function for "+J.aZ(t)},
$iao:1}
J.aL.prototype={
gv(a){return 0},
k(a){return String(a)}}
J.aM.prototype={
gv(a){return 0},
k(a){return String(a)}}
J.i.prototype={
W(a,b){return new A.a4(a,A.I(a).i("@<1>").t(b).i("a4<1,2>"))},
n(a,b){A.I(a).c.a(b)
a.$flags&1&&A.cm(a,29)
a.push(b)},
ad(a,b){var t=A.I(a)
return new A.W(a,t.i("t(1)").a(b),t.i("W<1>"))},
S(a,b){var t
A.I(a).i("e<1>").a(b)
a.$flags&1&&A.cm(a,"addAll",2)
if(Array.isArray(b)){this.aM(a,b)
return}for(t=J.O(b);t.l();)a.push(t.gm())},
aM(a,b){var t,s
u.n.a(b)
t=b.length
if(t===0)return
if(a===b)throw A.d(A.E(a))
for(s=0;s<t;++s)a.push(b[s])},
ab(a,b,c){var t=A.I(a)
return new A.a7(a,t.t(c).i("1(2)").a(b),t.i("@<1>").t(c).i("a7<1,2>"))},
a_(a,b){return A.e3(a,b,null,A.I(a).c)},
D(a,b,c,d){var t,s,r
d.a(b)
A.I(a).t(d).i("1(1,2)").a(c)
t=a.length
for(s=b,r=0;r<t;++r){s=c.$2(s,a[r])
if(a.length!==t)throw A.d(A.E(a))}return s},
C(a,b){if(!(b>=0&&b<a.length))return A.h(a,b)
return a[b]},
gbc(a){if(a.length>0)return a[0]
throw A.d(A.aJ())},
gbf(a){var t=a.length
if(t>0)return a[t-1]
throw A.d(A.aJ())},
J(a,b){var t,s
A.I(a).i("t(1)").a(b)
t=a.length
for(s=0;s<t;++s){if(!b.$1(a[s]))return!1
if(a.length!==t)throw A.d(A.E(a))}return!0},
aH(a,b){var t,s,r,q,p,o=A.I(a)
o.i("a(1,1)?").a(b)
a.$flags&2&&A.cm(a,"sort")
t=a.length
if(t<2)return
if(b==null)b=J.hD()
if(t===2){s=a[0]
r=a[1]
o=b.$2(s,r)
if(typeof o!=="number")return o.aG()
if(o>0){a[0]=r
a[1]=s}return}q=0
if(o.c.b(null))for(p=0;p<a.length;++p)if(a[p]===void 0){a[p]=null;++q}a.sort(A.i_(b,2))
if(q>0)this.aX(a,q)},
aX(a,b){var t,s=a.length
for(;t=s-1,s>0;s=t)if(a[t]===null){a[t]=void 0;--b
if(b===0)break}},
A(a,b){var t
for(t=0;t<a.length;++t)if(J.K(a[t],b))return!0
return!1},
gu(a){return a.length===0},
gF(a){return a.length!==0},
k(a){return A.dX(a,"[","]")},
gp(a){return new J.aj(a,a.length,A.I(a).i("aj<1>"))},
gv(a){return A.c2(a)},
gj(a){return a.length},
h(a,b){A.c(b)
if(!(b>=0&&b<a.length))throw A.d(A.dF(a,b))
return a[b]},
B(a,b,c){A.I(a).c.a(c)
a.$flags&2&&A.cm(a)
if(!(b>=0&&b<a.length))throw A.d(A.dF(a,b))
a[b]=c},
$il:1,
$ie:1,
$ik:1}
J.bU.prototype={
bm(a){var t,s,r
if(!Array.isArray(a))return null
t=a.$flags|0
if((t&4)!==0)s="const, "
else if((t&2)!==0)s="unmodifiable, "
else s=(t&1)!==0?"fixed, ":""
r="Instance of '"+A.c3(a)+"'"
if(s==="")return r
return r+" ("+s+"length: "+a.length+")"}}
J.cI.prototype={}
J.aj.prototype={
gm(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t,s=this,r=s.a,q=r.length
if(s.b!==q){r=A.q(r)
throw A.d(r)}t=s.c
if(t>=q){s.d=null
return!1}s.d=r[t]
s.c=t+1
return!0},
$ix:1}
J.aK.prototype={
X(a,b){var t
A.eS(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){t=this.gaa(b)
if(this.gaa(a)===t)return 0
if(this.gaa(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gaa(a){return a===0?1/a<0:a<0},
k(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gv(a){var t,s,r,q,p=a|0
if(a===p)return p&536870911
t=Math.abs(a)
s=Math.log(t)/0.6931471805599453|0
r=Math.pow(2,s)
q=t<1?t/r:r/t
return((q*9007199254740992|0)+(q*3542243181176521|0))*599197+s*1259&536870911},
a0(a,b){return a-b},
R(a,b){var t=a%b
if(t===0)return 0
if(t>0)return t
if(b<0)return t-b
else return t+b},
aJ(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.b0(a,b)},
b0(a,b){var t=a/b
if(t>=-2147483648&&t<=2147483647)return t|0
if(t>0){if(t!==1/0)return Math.floor(t)}else if(t>-1/0)return Math.ceil(t)
throw A.d(A.eD("Result of truncating division is "+A.r(t)+": "+A.r(a)+" ~/ "+b))},
ao(a,b){var t
if(a>0)t=this.aY(a,b)
else{t=b>31?31:b
t=a>>t>>>0}return t},
aY(a,b){return b>31?0:a>>>b},
gI(a){return A.aB(u.H)},
$ia5:1,
$iD:1,
$iJ:1}
J.b5.prototype={
gI(a){return A.aB(u.S)},
$iG:1,
$ia:1}
J.bW.prototype={
gI(a){return A.aB(u.i)},
$iG:1}
J.ap.prototype={
T(a,b,c){return a.substring(b,A.fT(b,c,a.length))},
X(a,b){var t
A.p(b)
if(a===b)t=0
else t=a<b?-1:1
return t},
k(a){return a},
gv(a){var t,s,r
for(t=a.length,s=0,r=0;r<t;++r){s=s+a.charCodeAt(r)&536870911
s=s+((s&524287)<<10)&536870911
s^=s>>6}s=s+((s&67108863)<<3)&536870911
s^=s>>11
return s+((s&16383)<<15)&536870911},
gI(a){return A.aB(u.N)},
gj(a){return a.length},
$iG:1,
$ia5:1,
$ib:1}
A.ag.prototype={
gp(a){return new A.b_(J.O(this.gL()),A.j(this).i("b_<1,2>"))},
gj(a){return J.w(this.gL())},
gu(a){return J.dU(this.gL())},
gF(a){return J.ej(this.gL())},
C(a,b){return A.j(this).y[1].a(J.bH(this.gL(),b))},
A(a,b){return J.ei(this.gL(),b)},
k(a){return J.aZ(this.gL())}}
A.b_.prototype={
l(){return this.a.l()},
gm(){return this.$ti.y[1].a(this.a.gm())},
$ix:1}
A.al.prototype={
gL(){return this.a}}
A.bv.prototype={$il:1}
A.bu.prototype={
h(a,b){return this.$ti.y[1].a(J.aG(this.a,A.c(b)))},
$il:1,
$ik:1}
A.a4.prototype={
W(a,b){return new A.a4(this.a,this.$ti.i("@<1>").t(b).i("a4<1,2>"))},
gL(){return this.a}}
A.c_.prototype={
k(a){return"LateInitializationError: "+this.a}}
A.cR.prototype={}
A.l.prototype={}
A.B.prototype={
gp(a){var t=this
return new A.L(t,t.gj(t),A.j(t).i("L<B.E>"))},
gu(a){return this.gj(this)===0},
A(a,b){var t,s=this,r=s.gj(s)
for(t=0;t<r;++t){if(J.K(s.C(0,t),b))return!0
if(r!==s.gj(s))throw A.d(A.E(s))}return!1}}
A.bq.prototype={
gaP(){var t=J.w(this.a)
return t},
gb_(){var t=J.w(this.a),s=this.b
if(s.aG(0,t))return t
return s},
gj(a){var t=J.w(this.a),s=this.b
if(s.bs(0,t))return 0
s=B.b.a0(t,s)
return s},
C(a,b){var t=this,s=t.gb_()+b
if(b<0||s>=t.gaP())throw A.d(A.cH(b,t.gj(0),t,"index"))
return J.bH(t.a,s)},
a_(a,b){var t,s=this
A.cQ(b,"count")
t=s.b.bq(0,b)
return A.e3(s.a,t,s.c,s.$ti.c)}}
A.L.prototype={
gm(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t,s=this,r=s.a,q=J.ai(r),p=q.gj(r)
if(s.b!==p)throw A.d(A.E(r))
t=s.c
if(t>=p){s.d=null
return!1}s.d=q.C(r,t);++s.c
return!0},
$ix:1}
A.at.prototype={
gp(a){return new A.bd(J.O(this.a),this.b,A.j(this).i("bd<1,2>"))},
gj(a){return J.w(this.a)},
gu(a){return J.dU(this.a)},
C(a,b){return this.b.$1(J.bH(this.a,b))}}
A.b2.prototype={$il:1}
A.bd.prototype={
l(){var t=this,s=t.b
if(s.l()){t.a=t.c.$1(s.gm())
return!0}t.a=null
return!1},
gm(){var t=this.a
return t==null?this.$ti.y[1].a(t):t},
$ix:1}
A.a7.prototype={
gj(a){return J.w(this.a)},
C(a,b){return this.b.$1(J.bH(this.a,b))}}
A.W.prototype={
gp(a){return new A.bt(J.O(this.a),this.b,this.$ti.i("bt<1>"))}}
A.bt.prototype={
l(){var t,s
for(t=this.a,s=this.b;t.l();)if(s.$1(t.gm()))return!0
return!1},
gm(){return this.a.gm()},
$ix:1}
A.b4.prototype={
gj(a){return J.w(this.a)},
gu(a){return J.dU(this.a)},
gF(a){return J.ej(this.a)},
C(a,b){return new A.R(b+this.b,J.bH(this.a,b))},
A(a,b){var t,s,r=null,q=null,p=!1,o=b.a
if(A.dE(o)){A.c(o)
t=b.b
p=o>=this.b
q=t
r=o}if(p){if(typeof r!=="number")return r.a0()
p=J.fr(this.a,r-this.b)
s=p.gp(p)
return s.l()&&J.K(s.gm(),q)}return!1},
gp(a){return new A.T(J.O(this.a),this.b,A.j(this).i("T<1>"))}}
A.b1.prototype={
A(a,b){var t,s,r,q=null,p=null,o=!1,n=b.a
if(A.dE(n)){A.c(n)
t=b.b
o=n>=this.b
p=t
q=n}if(o){if(typeof q!=="number")return q.a0()
s=q-this.b
o=this.a
r=J.ai(o)
return s<r.gj(o)&&J.K(r.C(o,s),p)}return!1},
$il:1}
A.T.prototype={
l(){if(++this.c>=0&&this.a.l())return!0
this.c=-2
return!1},
gm(){var t=this.c
return t>=0?new A.R(this.b+t,this.a.gm()):A.Y(A.aJ())},
$ix:1}
A.b3.prototype={}
A.bF.prototype={}
A.R.prototype={$r:"+(1,2)",$s:1}
A.by.prototype={$r:"+(1,2,3)",$s:2}
A.az.prototype={$r:"+(1,2,3,4)",$s:3}
A.b0.prototype={
gu(a){return this.gj(this)===0},
gF(a){return this.gj(this)!==0},
k(a){return A.e_(this)},
K(a,b,c,d){var t=A.bc(c,d)
this.O(0,new A.cu(this,A.j(this).t(c).t(d).i("o<1,2>(3,4)").a(b),t))
return t},
$iF:1}
A.cu.prototype={
$2(a,b){var t=A.j(this.a),s=this.b.$2(t.c.a(a),t.y[1].a(b))
this.c.B(0,s.a,s.b)},
$S(){return A.j(this.a).i("~(1,2)")}}
A.an.prototype={
gj(a){return this.b.length},
gaS(){var t=this.$keys
if(t==null){t=Object.keys(this.a)
this.$keys=t}return t},
M(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.M(b))return null
return this.b[this.a[b]]},
O(a,b){var t,s,r,q
this.$ti.i("~(1,2)").a(b)
t=this.gaS()
s=this.b
for(r=t.length,q=0;q<r;++q)b.$2(t[q],s[q])}}
A.bk.prototype={}
A.df.prototype={
G(a){var t,s,r=this,q=new RegExp(r.a).exec(a)
if(q==null)return null
t=Object.create(null)
s=r.b
if(s!==-1)t.arguments=q[s+1]
s=r.c
if(s!==-1)t.argumentsExpr=q[s+1]
s=r.d
if(s!==-1)t.expr=q[s+1]
s=r.e
if(s!==-1)t.method=q[s+1]
s=r.f
if(s!==-1)t.receiver=q[s+1]
return t}}
A.bi.prototype={
k(a){return"Null check operator used on a null value"}}
A.bY.prototype={
k(a){var t,s=this,r="NoSuchMethodError: method not found: '",q=s.b
if(q==null)return"NoSuchMethodError: "+s.a
t=s.c
if(t==null)return r+q+"' ("+s.a+")"
return r+q+"' on '"+t+"' ("+s.a+")"}}
A.ca.prototype={
k(a){var t=this.a
return t.length===0?"Error":"Error: "+t}}
A.cP.prototype={
k(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.ab.prototype={
k(a){var t=this.constructor,s=t==null?null:t.name
return"Closure '"+A.f9(s==null?"unknown":s)+"'"},
$iao:1,
gbr(){return this},
$C:"$1",
$R:1,
$D:null}
A.bK.prototype={$C:"$0",$R:0}
A.bL.prototype={$C:"$2",$R:2}
A.c8.prototype={}
A.c7.prototype={
k(a){var t=this.$static_name
if(t==null)return"Closure of unknown static method"
return"Closure '"+A.f9(t)+"'"}}
A.aI.prototype={
N(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.aI))return!1
return this.$_target===b.$_target&&this.a===b.a},
gv(a){return(A.f4(this.a)^A.c2(this.$_target))>>>0},
k(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.c3(this.a)+"'")}}
A.c5.prototype={
k(a){return"RuntimeError: "+this.a}}
A.ad.prototype={
gj(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
gP(){return new A.U(this,A.j(this).i("U<1>"))},
M(a){var t,s
if(typeof a=="string"){t=this.b
if(t==null)return!1
return t[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){s=this.c
if(s==null)return!1
return s[a]!=null}else return this.bd(a)},
bd(a){var t=this.d
if(t==null)return!1
return this.a8(this.al(t,a),a)>=0},
h(a,b){var t,s,r,q,p=null
if(typeof b=="string"){t=this.b
if(t==null)return p
s=t[b]
r=s==null?p:s.b
return r}else if(typeof b=="number"&&(b&0x3fffffff)===b){q=this.c
if(q==null)return p
s=q[b]
r=s==null?p:s.b
return r}else return this.be(b)},
be(a){var t,s,r=this.d
if(r==null)return null
t=this.al(r,a)
s=this.a8(t,a)
if(s<0)return null
return t[s].b},
B(a,b,c){var t,s,r,q,p,o,n=this,m=A.j(n)
m.c.a(b)
m.y[1].a(c)
if(typeof b=="string"){t=n.b
n.af(t==null?n.b=n.a5():t,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){s=n.c
n.af(s==null?n.c=n.a5():s,b,c)}else{r=n.d
if(r==null)r=n.d=n.a5()
q=n.aw(b)
p=r[q]
if(p==null)r[q]=[n.a6(b,c)]
else{o=n.a8(p,b)
if(o>=0)p[o].b=c
else p.push(n.a6(b,c))}}},
bj(a,b){var t=this.aW(this.b,b)
return t},
O(a,b){var t,s,r=this
A.j(r).i("~(1,2)").a(b)
t=r.e
s=r.r
while(t!=null){b.$2(t.a,t.b)
if(s!==r.r)throw A.d(A.E(r))
t=t.c}},
af(a,b,c){var t,s=A.j(this)
s.c.a(b)
s.y[1].a(c)
t=a[b]
if(t==null)a[b]=this.a6(b,c)
else t.b=c},
aW(a,b){var t
if(a==null)return null
t=a[b]
if(t==null)return null
this.b1(t)
delete a[b]
return t.b},
am(){this.r=this.r+1&1073741823},
a6(a,b){var t=this,s=A.j(t),r=new A.cM(s.c.a(a),s.y[1].a(b))
if(t.e==null)t.e=t.f=r
else{s=t.f
s.toString
r.d=s
t.f=s.c=r}++t.a
t.am()
return r},
b1(a){var t=this,s=a.d,r=a.c
if(s==null)t.e=r
else s.c=r
if(r==null)t.f=s
else r.d=s;--t.a
t.am()},
aw(a){return J.Z(a)&1073741823},
al(a,b){return a[this.aw(b)]},
a8(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.K(a[s].a,b))return s
return-1},
k(a){return A.e_(this)},
a5(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t},
$iet:1}
A.cM.prototype={}
A.U.prototype={
gj(a){return this.a.a},
gu(a){return this.a.a===0},
gp(a){var t=this.a
return new A.as(t,t.r,t.e,this.$ti.i("as<1>"))},
A(a,b){return this.a.M(b)}}
A.as.prototype={
gm(){return this.d},
l(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.d(A.E(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=t.a
s.c=t.c
return!0}},
$ix:1}
A.bb.prototype={
gj(a){return this.a.a},
gu(a){return this.a.a===0},
gp(a){var t=this.a
return new A.ba(t,t.r,t.e,this.$ti.i("ba<1>"))}}
A.ba.prototype={
gm(){return this.d},
l(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.d(A.E(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=t.b
s.c=t.c
return!0}},
$ix:1}
A.ar.prototype={
gj(a){return this.a.a},
gu(a){return this.a.a===0},
gp(a){var t=this.a
return new A.b9(t,t.r,t.e,this.$ti.i("b9<1,2>"))}}
A.b9.prototype={
gm(){var t=this.d
t.toString
return t},
l(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.d(A.E(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=new A.o(t.a,t.b,s.$ti.i("o<1,2>"))
s.c=t.c
return!0}},
$ix:1}
A.dJ.prototype={
$1(a){return this.a(a)},
$S:3}
A.dK.prototype={
$2(a,b){return this.a(a,b)},
$S:9}
A.dL.prototype={
$1(a){return this.a(A.p(a))},
$S:15}
A.X.prototype={
k(a){return this.ap(!1)},
ap(a){var t,s,r,q,p,o=this.aR(),n=this.V(),m=(a?"Record ":"")+"("
for(t=o.length,s="",r=0;r<t;++r,s=", "){m+=s
q=o[r]
if(typeof q=="string")m=m+q+": "
if(!(r<n.length))return A.h(n,r)
p=n[r]
m=a?m+A.ex(p):m+A.r(p)}m+=")"
return m.charCodeAt(0)==0?m:m},
aR(){var t,s=this.$s
while($.dy.length<=s)B.a.n($.dy,null)
t=$.dy[s]
if(t==null){t=this.aN()
B.a.B($.dy,s,t)}return t},
aN(){var t,s,r,q=this.$r,p=q.indexOf("("),o=q.substring(1,p),n=q.substring(p),m=n==="()"?0:n.replace(/[^,]/g,"").length+1,l=A.f(new Array(m),u.G)
for(t=0;t<m;++t)l[t]=t
if(o!==""){s=o.split(",")
t=s.length
for(r=m;t>0;){--r;--t
B.a.B(l,r,s[t])}}return A.ev(l,u.K)}}
A.aT.prototype={
V(){return[this.a,this.b]},
N(a,b){if(b==null)return!1
return b instanceof A.aT&&this.$s===b.$s&&J.K(this.a,b.a)&&J.K(this.b,b.b)},
gv(a){return A.e0(this.$s,this.a,this.b,B.f)}}
A.aU.prototype={
V(){return[this.a,this.b,this.c]},
N(a,b){var t=this
if(b==null)return!1
return b instanceof A.aU&&t.$s===b.$s&&J.K(t.a,b.a)&&J.K(t.b,b.b)&&J.K(t.c,b.c)},
gv(a){var t=this
return A.e0(t.$s,t.a,t.b,t.c)}}
A.aV.prototype={
V(){return this.a},
N(a,b){if(b==null)return!1
return b instanceof A.aV&&this.$s===b.$s&&A.h9(this.a,b.a)},
gv(a){return A.e0(this.$s,A.fQ(this.a),B.f,B.f)}}
A.au.prototype={
gI(a){return B.L},
aq(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
$iG:1,
$iau:1}
A.bg.prototype={
gb6(a){if(((a.$flags|0)&2)!==0)return new A.dB(a.buffer)
else return a.buffer}}
A.dB.prototype={
aq(a,b,c){var t=A.fP(this.a,b,c)
t.$flags=3
return t}}
A.be.prototype={
gI(a){return B.M},
$iG:1,
$ieo:1}
A.aN.prototype={
gj(a){return a.length},
$ibX:1}
A.bf.prototype={$il:1,$ie:1,$ik:1}
A.c0.prototype={
gI(a){return B.O},
gj(a){return a.length},
h(a,b){A.c(b)
A.hs(b,a,a.length)
return a[b]},
$iG:1}
A.bw.prototype={}
A.bx.prototype={}
A.V.prototype={
i(a){return A.bE(v.typeUniverse,this,a)},
t(a){return A.eO(v.typeUniverse,this,a)}}
A.cf.prototype={}
A.dz.prototype={
k(a){return A.M(this.a,null)}}
A.ce.prototype={
k(a){return this.a}}
A.bA.prototype={}
A.aw.prototype={
gp(a){var t=this,s=new A.ax(t,t.r,A.j(t).i("ax<1>"))
s.c=t.e
return s},
gj(a){return this.a},
gu(a){return this.a===0},
gF(a){return this.a!==0},
A(a,b){var t,s
if(typeof b=="string"&&b!=="__proto__"){t=this.b
if(t==null)return!1
return u.g.a(t[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){s=this.c
if(s==null)return!1
return u.g.a(s[b])!=null}else return this.aO(b)},
aO(a){var t=this.d
if(t==null)return!1
return this.ak(t[this.ai(a)],a)>=0},
n(a,b){var t,s,r=this
A.j(r).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){t=r.b
return r.ah(t==null?r.b=A.e4():t,b)}else if(typeof b=="number"&&(b&1073741823)===b){s=r.c
return r.ah(s==null?r.c=A.e4():s,b)}else return r.aL(b)},
aL(a){var t,s,r,q=this
A.j(q).c.a(a)
t=q.d
if(t==null)t=q.d=A.e4()
s=q.ai(a)
r=t[s]
if(r==null)t[s]=[q.a2(a)]
else{if(q.ak(r,a)>=0)return!1
r.push(q.a2(a))}return!0},
ah(a,b){A.j(this).c.a(b)
if(u.g.a(a[b])!=null)return!1
a[b]=this.a2(b)
return!0},
a2(a){var t=this,s=new A.cj(A.j(t).c.a(a))
if(t.e==null)t.e=t.f=s
else t.f=t.f.b=s;++t.a
t.r=t.r+1&1073741823
return s},
ai(a){return J.Z(a)&1073741823},
ak(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.K(a[s].a,b))return s
return-1}}
A.cj.prototype={}
A.ax.prototype={
gm(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t=this,s=t.c,r=t.a
if(t.b!==r.r)throw A.d(A.E(r))
else if(s==null){t.d=null
return!1}else{t.d=t.$ti.i("1?").a(s.a)
t.c=s.b
return!0}},
$ix:1}
A.n.prototype={
gp(a){return new A.L(a,this.gj(a),A.H(a).i("L<n.E>"))},
C(a,b){return this.h(a,b)},
gu(a){return this.gj(a)===0},
gF(a){return!this.gu(a)},
A(a,b){var t,s=this.gj(a)
for(t=0;t<s;++t){if(J.K(this.h(a,t),b))return!0
if(s!==this.gj(a))throw A.d(A.E(a))}return!1},
J(a,b){var t,s
A.H(a).i("t(n.E)").a(b)
t=this.gj(a)
for(s=0;s<t;++s){if(!b.$1(this.h(a,s)))return!1
if(t!==this.gj(a))throw A.d(A.E(a))}return!0},
b4(a,b){var t,s
A.H(a).i("t(n.E)").a(b)
t=this.gj(a)
for(s=0;s<t;++s){if(b.$1(this.h(a,s)))return!0
if(t!==this.gj(a))throw A.d(A.E(a))}return!1},
ad(a,b){var t=A.H(a)
return new A.W(a,t.i("t(n.E)").a(b),t.i("W<n.E>"))},
ab(a,b,c){var t=A.H(a)
return new A.a7(a,t.t(c).i("1(n.E)").a(b),t.i("@<n.E>").t(c).i("a7<1,2>"))},
D(a,b,c,d){var t,s,r
d.a(b)
A.H(a).t(d).i("1(1,n.E)").a(c)
t=this.gj(a)
for(s=b,r=0;r<t;++r){s=c.$2(s,this.h(a,r))
if(t!==this.gj(a))throw A.d(A.E(a))}return s},
a_(a,b){return A.e3(a,b,null,A.H(a).i("n.E"))},
aD(a){var t,s,r,q,p=this
if(p.gu(a)){t=J.er(0,A.H(a).i("n.E"))
return t}s=p.h(a,0)
r=A.cN(p.gj(a),s,!0,A.H(a).i("n.E"))
for(q=1;q<p.gj(a);++q)B.a.B(r,q,p.h(a,q))
return r},
bl(a){var t,s=A.fM(A.H(a).i("n.E"))
for(t=0;t<this.gj(a);++t)s.n(0,this.h(a,t))
return s},
W(a,b){return new A.a4(a,A.H(a).i("@<n.E>").t(b).i("a4<1,2>"))},
k(a){return A.dX(a,"[","]")}}
A.C.prototype={
O(a,b){var t,s,r,q=A.j(this)
q.i("~(C.K,C.V)").a(b)
for(t=this.gP(),t=t.gp(t),q=q.i("C.V");t.l();){s=t.gm()
r=this.h(0,s)
b.$2(s,r==null?q.a(r):r)}},
K(a,b,c,d){var t,s,r,q,p,o=A.j(this)
o.t(c).t(d).i("o<1,2>(C.K,C.V)").a(b)
t=A.bc(c,d)
for(s=this.gP(),s=s.gp(s),o=o.i("C.V");s.l();){r=s.gm()
q=this.h(0,r)
p=b.$2(r,q==null?o.a(q):q)
t.B(0,p.a,p.b)}return t},
gj(a){var t=this.gP()
return t.gj(t)},
gu(a){var t=this.gP()
return t.gu(t)},
k(a){return A.e_(this)},
$iF:1}
A.cO.prototype={
$2(a,b){var t,s=this.a
if(!s.a)this.b.a+=", "
s.a=!1
s=this.b
t=A.r(a)
s.a=(s.a+=t)+": "
t=A.r(b)
s.a+=t},
$S:4}
A.aP.prototype={
gu(a){return this.a===0},
gF(a){return this.a!==0},
S(a,b){var t
for(t=J.O(A.j(this).i("e<1>").a(b));t.l();)this.n(0,t.gm())},
k(a){return A.dX(this,"{","}")},
J(a,b){var t,s,r=A.j(this)
r.i("t(1)").a(b)
for(r=A.eF(this,this.r,r.c),t=r.$ti.c;r.l();){s=r.d
if(!b.$1(s==null?t.a(s):s))return!1}return!0},
C(a,b){var t,s,r,q=this
A.cQ(b,"index")
t=A.eF(q,q.r,A.j(q).c)
for(s=b;t.l();){if(s===0){r=t.d
return r==null?t.$ti.c.a(r):r}--s}throw A.d(A.cH(b,b-s,q,"index"))},
$il:1,
$ie:1,
$ie2:1}
A.bz.prototype={}
A.ch.prototype={
h(a,b){var t,s=this.b
if(s==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{t=s[b]
return typeof t=="undefined"?this.aV(b):t}},
gj(a){return this.b==null?this.c.a:this.U().length},
gu(a){return this.gj(0)===0},
gP(){if(this.b==null){var t=this.c
return new A.U(t,A.j(t).i("U<1>"))}return new A.ci(this)},
M(a){if(this.b==null)return this.c.M(a)
return Object.prototype.hasOwnProperty.call(this.a,a)},
O(a,b){var t,s,r,q,p=this
u.cQ.a(b)
if(p.b==null)return p.c.O(0,b)
t=p.U()
for(s=0;s<t.length;++s){r=t[s]
q=p.b[r]
if(typeof q=="undefined"){q=A.dD(p.a[r])
p.b[r]=q}b.$2(r,q)
if(t!==p.c)throw A.d(A.E(p))}},
U(){var t=u._.a(this.c)
if(t==null)t=this.c=A.f(Object.keys(this.a),u.s)
return t},
aV(a){var t
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
t=A.dD(this.a[a])
return this.b[a]=t}}
A.ci.prototype={
gj(a){return this.a.gj(0)},
C(a,b){var t=this.a
if(t.b==null)t=t.gP().C(0,b)
else{t=t.U()
if(!(b>=0&&b<t.length))return A.h(t,b)
t=t[b]}return t},
gp(a){var t=this.a
if(t.b==null){t=t.gP()
t=t.gp(t)}else{t=t.U()
t=new J.aj(t,t.length,A.I(t).i("aj<1>"))}return t},
A(a,b){return this.a.M(b)}}
A.bM.prototype={}
A.bO.prototype={}
A.b8.prototype={
k(a){var t=A.bP(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+t}}
A.bZ.prototype={
k(a){return"Cyclic error in JSON stringify"}}
A.cJ.prototype={
a7(a,b){var t=A.hQ(a,this.gb9().a)
return t},
Y(a,b){var t=A.h0(a,this.gba().b,null)
return t},
gba(){return B.G},
gb9(){return B.F}}
A.cL.prototype={}
A.cK.prototype={}
A.dw.prototype={
aF(a){var t,s,r,q,p,o,n=a.length
for(t=this.c,s=0,r=0;r<n;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<n&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)t.a+=B.h.T(a,s,r)
s=r+1
p=A.y(92)
t.a+=p
p=A.y(117)
t.a+=p
p=A.y(100)
t.a+=p
p=q>>>8&15
p=A.y(p<10?48+p:87+p)
t.a+=p
p=q>>>4&15
p=A.y(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.y(p<10?48+p:87+p)
t.a+=p}}continue}if(q<32){if(r>s)t.a+=B.h.T(a,s,r)
s=r+1
p=A.y(92)
t.a+=p
switch(q){case 8:p=A.y(98)
t.a+=p
break
case 9:p=A.y(116)
t.a+=p
break
case 10:p=A.y(110)
t.a+=p
break
case 12:p=A.y(102)
t.a+=p
break
case 13:p=A.y(114)
t.a+=p
break
default:p=A.y(117)
t.a+=p
p=A.y(48)
t.a=(t.a+=p)+p
p=q>>>4&15
p=A.y(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.y(p<10?48+p:87+p)
t.a+=p
break}}else if(q===34||q===92){if(r>s)t.a+=B.h.T(a,s,r)
s=r+1
p=A.y(92)
t.a+=p
p=A.y(q)
t.a+=p}}if(s===0)t.a+=a
else if(s<n)t.a+=B.h.T(a,s,n)},
a1(a){var t,s,r,q
for(t=this.a,s=t.length,r=0;r<s;++r){q=t[r]
if(a==null?q==null:a===q)throw A.d(new A.bZ(a,null))}B.a.n(t,a)},
Z(a){var t,s,r,q,p=this
if(p.aE(a))return
p.a1(a)
try{t=p.b.$1(a)
if(!p.aE(t)){r=A.es(a,null,p.gan())
throw A.d(r)}r=p.a
if(0>=r.length)return A.h(r,-1)
r.pop()}catch(q){s=A.fa(q)
r=A.es(a,s,p.gan())
throw A.d(r)}},
aE(a){var t,s,r=this
if(typeof a=="number"){if(!isFinite(a))return!1
r.c.a+=B.j.k(a)
return!0}else if(a===!0){r.c.a+="true"
return!0}else if(a===!1){r.c.a+="false"
return!0}else if(a==null){r.c.a+="null"
return!0}else if(typeof a=="string"){t=r.c
t.a+='"'
r.aF(a)
t.a+='"'
return!0}else if(u.j.b(a)){r.a1(a)
r.bo(a)
t=r.a
if(0>=t.length)return A.h(t,-1)
t.pop()
return!0}else if(u.bC.b(a)){r.a1(a)
s=r.bp(a)
t=r.a
if(0>=t.length)return A.h(t,-1)
t.pop()
return s}else return!1},
bo(a){var t,s,r=this.c
r.a+="["
t=J.a2(a)
if(t.gF(a)){this.Z(t.h(a,0))
for(s=1;s<t.gj(a);++s){r.a+=","
this.Z(t.h(a,s))}}r.a+="]"},
bp(a){var t,s,r,q,p,o,n=this,m={}
if(a.gu(a)){n.c.a+="{}"
return!0}t=a.gj(a)*2
s=A.cN(t,null,!1,u.X)
r=m.a=0
m.b=!0
a.O(0,new A.dx(m,s))
if(!m.b)return!1
q=n.c
q.a+="{"
for(p='"';r<t;r+=2,p=',"'){q.a+=p
n.aF(A.p(s[r]))
q.a+='":'
o=r+1
if(!(o<t))return A.h(s,o)
n.Z(s[o])}q.a+="}"
return!0}}
A.dx.prototype={
$2(a,b){var t,s
if(typeof a!="string")this.a.b=!1
t=this.b
s=this.a
B.a.B(t,s.a++,a)
B.a.B(t,s.a++,b)},
$S:4}
A.dv.prototype={
gan(){var t=this.c.a
return t.charCodeAt(0)==0?t:t}}
A.cd.prototype={
k(a){return this.aj()},
$idV:1}
A.u.prototype={}
A.bI.prototype={
k(a){var t=this.a
if(t!=null)return"Assertion failed: "+A.bP(t)
return"Assertion failed"}}
A.br.prototype={}
A.a3.prototype={
ga4(){return"Invalid argument"+(!this.a?"(s)":"")},
ga3(){return""},
k(a){var t=this,s=t.c,r=s==null?"":" ("+s+")",q=t.d,p=q==null?"":": "+q,o=t.ga4()+r+p
if(!t.a)return o
return o+t.ga3()+": "+A.bP(t.ga9())},
ga9(){return this.b}}
A.aO.prototype={
ga9(){return A.eT(this.b)},
ga4(){return"RangeError"},
ga3(){var t,s=this.e,r=this.f
if(s==null)t=r!=null?": Not less than or equal to "+A.r(r):""
else if(r==null)t=": Not greater than or equal to "+A.r(s)
else if(r>s)t=": Not in inclusive range "+A.r(s)+".."+A.r(r)
else t=r<s?": Valid value range is empty":": Only valid value is "+A.r(s)
return t}}
A.bS.prototype={
ga9(){return A.c(this.b)},
ga4(){return"RangeError"},
ga3(){if(A.c(this.b)<0)return": index must not be negative"
var t=this.f
if(t===0)return": no indices are valid"
return": index should be less than "+t},
gj(a){return this.f}}
A.bs.prototype={
k(a){return"Unsupported operation: "+this.a}}
A.c9.prototype={
k(a){return"UnimplementedError: "+this.a}}
A.bo.prototype={
k(a){return"Bad state: "+this.a}}
A.bN.prototype={
k(a){var t=this.a
if(t==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.bP(t)+"."}}
A.bn.prototype={
k(a){return"Stack Overflow"},
$iu:1}
A.dt.prototype={
k(a){return"Exception: "+this.a}}
A.cx.prototype={
k(a){var t=this.a,s=""!==t?"FormatException: "+t:"FormatException"
return s}}
A.e.prototype={
W(a,b){return A.fw(this,A.j(this).i("e.E"),b)},
ab(a,b,c){var t=A.j(this)
return A.fO(this,t.t(c).i("1(e.E)").a(b),t.i("e.E"),c)},
ad(a,b){var t=A.j(this)
return new A.W(this,t.i("t(e.E)").a(b),t.i("W<e.E>"))},
A(a,b){var t
for(t=this.gp(this);t.l();)if(J.K(t.gm(),b))return!0
return!1},
bi(a,b){var t,s
A.j(this).i("e.E(e.E,e.E)").a(b)
t=this.gp(this)
if(!t.l())throw A.d(A.aJ())
s=t.gm()
while(t.l())s=b.$2(s,t.gm())
return s},
D(a,b,c,d){var t,s
d.a(b)
A.j(this).t(d).i("1(1,e.E)").a(c)
for(t=this.gp(this),s=b;t.l();)s=c.$2(s,t.gm())
return s},
J(a,b){var t
A.j(this).i("t(e.E)").a(b)
for(t=this.gp(this);t.l();)if(!b.$1(t.gm()))return!1
return!0},
gj(a){var t,s=this.gp(this)
for(t=0;s.l();)++t
return t},
gu(a){return!this.gp(this).l()},
gF(a){return!this.gu(this)},
C(a,b){var t,s
A.cQ(b,"index")
t=this.gp(this)
for(s=b;t.l();){if(s===0)return t.gm();--s}throw A.d(A.cH(b,b-s,this,"index"))},
k(a){return A.fI(this,"(",")")}}
A.o.prototype={
k(a){return"MapEntry("+A.r(this.a)+": "+A.r(this.b)+")"}}
A.bh.prototype={
gv(a){return A.m.prototype.gv.call(this,0)},
k(a){return"null"}}
A.m.prototype={$im:1,
N(a,b){return this===b},
gv(a){return A.c2(this)},
k(a){return"Instance of '"+A.c3(this)+"'"},
gI(a){return A.i7(this)},
toString(){return this.k(this)}}
A.aR.prototype={
gj(a){return this.a.length},
k(a){var t=this.a
return t.charCodeAt(0)==0?t:t},
$ifY:1}
A.cg.prototype={
aK(){var t=self.crypto
if(t!=null)if(t.getRandomValues!=null)return
throw A.d(A.eD("No source of cryptographically secure random numbers available."))},
H(a){var t,s,r,q,p,o,n,m,l=null
if(a<=0||a>4294967296)throw A.d(new A.aO(l,l,!1,l,l,"max must be in range 0 < max \u2264 2^32, was "+a))
if(a>255)if(a>65535)t=a>16777215?4:3
else t=2
else t=1
s=this.a
s.$flags&2&&A.cm(s,11)
s.setUint32(0,0,!1)
r=4-t
q=A.c(Math.pow(256,t))
for(p=a-1,o=(a&p)>>>0===0;;){crypto.getRandomValues(J.fo(B.K.gb6(s),r,t))
n=s.getUint32(0,!1)
if(o)return(n&p)>>>0
m=n%a
if(n-m+a<q)return m}},
$ifS:1}
A.dM.prototype={
$2(a,b){return new A.o(A.cl(A.p(a)),A.c(b),u.a)},
$S:1}
A.Q.prototype={}
A.cv.prototype={}
A.am.prototype={}
A.cE.prototype={
gac(){return B.a.D(this.e,0,new A.cF(),u.S)}}
A.cF.prototype={
$2(a,b){return A.c(a)+u.A.a(b).b},
$S:19}
A.cD.prototype={}
A.dh.prototype={}
A.cS.prototype={
gaA(){return this.CW==="ways"?this.db.d:this.x.length},
b2(){var t,s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=new A.d2(g),e=g.r,d=g.d
f.$2(e.length===d&&g.w.length===d,"debe haber una tira por rodillo")
e=A.a_(e,u.h)
B.a.S(e,g.w)
t=e.length
s=g.dx
r=s.gb7()
q=g.e
p=g.CW==="ways"
o=g.db
n=0
for(;n<e.length;e.length===t||(0,A.q)(e),++n){m=e[n]
l=J.ai(m)
k=l.gj(m)
f.$2(k>=(p?o.b:q),"tira m\xe1s corta que la ventana")
f.$2(l.J(m,r),"s\xedmbolo desconocido en tira")}for(e=g.x,t=e.length,n=0;n<e.length;e.length===t||(0,A.q)(e),++n){j=e[n]
q=J.ai(j)
q=q.gj(j)===d&&q.J(j,new A.d3(g))
f.$2(q,"l\xednea de pago inv\xe1lida: "+A.r(j))}e=g.y
f.$2(new A.U(e,A.j(e).i("U<1>")).J(0,r),"s\xedmbolo desconocido en pagos")
for(e=g.Q,d=e.length,n=0;n<e.length;e.length===d||(0,A.q)(e),++n){i=e[n]
f.$2(i.b.J(0,r),"s\xedmbolo desconocido en grupo "+i.a)}e=g.ch
f.$2(e>=1&&e<=g.gaA(),"defaultLines fuera de rango")
e=o!=null
f.$2(p===e,'type "ways" requiere la secci\xf3n ways')
if(e)f.$2(J.w(o.c.a)===o.b-o.a+1,"heightWeights no coincide con las alturas")
e=g.cx
if(e!=null){e=s.h(0,e.a)
e=e==null?null:e.c===B.v
f.$2(e===!0,'coinSymbol debe ser kind "coin"')}e=g.as
h=e==null?null:e.b
if(h!=null)f.$2(B.a.J(h.a,new A.d4(g)),"s\xedmbolo expansivo sin pagos")
f.$2(g.ax>0,"maxWinMultiplier inv\xe1lido")
e=g.ay
f.$2(e.length!==0&&B.a.J(e,new A.d5()),"niveles de apuesta inv\xe1lidos")}}
A.cU.prototype={
$1(a){var t,s,r,q
u.P.a(a)
t=A.p(a.h(0,"id"))
s=A.p(a.h(0,"name"))
r=A.bG(a.h(0,"kind"))
if(r==null)r="regular"
r=A.fC(B.H,r,u.b6)
q=A.eR(a.h(0,"multiplier"))
return new A.a0(t,s,r,q==null?1:q)},
$S:7}
A.cV.prototype={
$1(a){return u.f.a(a).a},
$S:8}
A.cW.prototype={
$2(a,b){return new A.o(A.p(a),A.c(b),u.O)},
$S:5}
A.d_.prototype={
$1(a){var t=J.co(u.j.a(this.a.h(0,a)),new A.d1(this.b,this.c),u.h)
t=A.a_(t,t.$ti.i("B.E"))
return t},
$S:10}
A.d1.prototype={
$1(a){return A.eA(u.P.a(a).K(0,new A.d0(),u.N,u.S),this.a,this.b)},
$S:11}
A.d0.prototype={
$2(a,b){return new A.o(A.p(a),A.c(b),u.O)},
$S:5}
A.cX.prototype={
$1(a){var t=J.aa(u.j.a(a),u.S)
return t.aD(t)},
$S:6}
A.cY.prototype={
$2(a,b){var t=u.S
return new A.o(A.p(a),u.P.a(b).K(0,new A.cT(),t,t),u.ac)},
$S:13}
A.cT.prototype={
$2(a,b){return new A.o(A.cl(A.p(a)),A.c(b),u.a)},
$S:1}
A.cZ.prototype={
$2(a,b){return new A.o(A.cl(A.p(a)),A.c(b),u.a)},
$S:1}
A.d2.prototype={
$2(a,b){if(!a)throw A.d(A.cy("["+this.a.a+"] "+b))},
$S:14}
A.d3.prototype={
$1(a){A.c(a)
return a>=0&&a<this.a.e},
$S:2}
A.d4.prototype={
$1(a){return this.a.y.M(u.U.a(a).a)},
$S:16}
A.d5.prototype={
$1(a){return A.c(a)>0},
$S:2}
A.bQ.prototype={}
A.cC.prototype={
$2(a,b){return new A.o(A.cl(A.p(a)),A.c(b),u.a)},
$S:1}
A.cz.prototype={}
A.cA.prototype={
$2(a,b){return new A.o(A.cl(A.p(a)),A.c(b),u.a)},
$S:1}
A.af.prototype={}
A.cq.prototype={
gac(){return B.a.D(this.b,0,new A.cs(),u.S)}}
A.cs.prototype={
$2(a,b){return A.c(a)+u.Y.a(b).b},
$S:17}
A.cr.prototype={
$1(a){u.P.a(a)
return new A.af(A.c(a.h(0,"multiplier")),A.c(a.h(0,"weight")))},
$S:18}
A.dc.prototype={
$2(a,b){return A.c(a)+A.c(b)},
$S:0}
A.dd.prototype={
$2(a,b){var t,s=u.cv
s.a(a)
s.a(b)
t=B.j.X(a.a,b.a)
return t!==0?t:B.b.X(a.b,b.b)},
$S:20}
A.a1.prototype={
aj(){return"SymbolKind."+this.b}}
A.a0.prototype={}
A.bl.prototype={
aj(){return"SpinMode."+this.b}}
A.aq.prototype={
q(){var t=this
return A.A(["line",t.a,"sym",t.b,"count",t.c,"positions",A.f_(t.d),"base",t.e,"mult",t.f,"amount",t.r],u.N,u.X)}}
A.cw.prototype={
q(){var t=this
return A.A(["sym",t.a,"reels",t.b,"perLine",t.c,"amount",t.d],u.N,u.X)}}
A.ac.prototype={
q(){var t=this
return A.A(["reel",t.a,"row",t.b,"mult",t.c,"label",t.d],u.N,u.X)}}
A.bm.prototype={
gaz(){return B.a.D(this.d,0,new A.db(),u.S)},
gE(){var t=this.gaz(),s=this.y
s=s==null?null:s.d
if(s==null)s=0
return t+this.f+s},
q(){var t,s,r,q,p,o,n,m,l,k=this,j=u.d,i=A.f([],j)
for(t=k.d,s=t.length,r=0;r<t.length;t.length===s||(0,A.q)(t),++r)i.push(t[r].q())
t=k.gaz()
s=k.gE()
q=k.y
q=q==null?null:q.q()
j=A.f([],j)
for(p=k.z,o=p.length,n=u.N,m=u.X,r=0;r<p.length;p.length===o||(0,A.q)(p),++r){l=p[r]
j.push(A.A(["reel",l.a,"row",l.b,"mult",l.c,"label",l.d],n,m))}return A.A(["mode",k.a.b,"stops",k.b,"grid",k.c,"wins",i,"sc",k.e,"bo",k.r,"scatterWin",k.f,"lineTotal",t,"total",s,"fsAwarded",k.w,"bonus",k.x,"expansion",q,"coins",j],n,m)}}
A.db.prototype={
$2(a,b){return A.c(a)+u.bg.a(b).r},
$S:21}
A.ds.prototype={
q(){return A.A(["index",this.a,"mult",this.b,"amount",this.c],u.N,u.X)}}
A.bR.prototype={
q(){var t,s,r,q,p,o,n=A.f([],u.d)
for(t=this.a,s=t.length,r=u.N,q=u.X,p=0;p<t.length;t.length===s||(0,A.q)(t),++p){o=t[p]
n.push(A.A(["reel",o.a,"row",o.b,"mult",o.c,"label",o.d],r,q))}return A.A(["newCoins",n,"left",this.b],r,q)}}
A.cG.prototype={
q(){var t,s,r,q,p,o,n=this,m=u.d,l=A.f([],m)
for(t=n.a,s=t.length,r=u.N,q=u.X,p=0;p<t.length;t.length===s||(0,A.q)(t),++p){o=t[p]
l.push(A.A(["reel",o.a,"row",o.b,"mult",o.c,"label",o.d],r,q))}m=A.f([],m)
for(t=n.b,s=t.length,p=0;p<t.length;t.length===s||(0,A.q)(t),++p)m.push(t[p].q())
return A.A(["initial",l,"steps",m,"grand",n.c,"amount",n.d],r,q)}}
A.bj.prototype={
ar(a,b,c){var t=this,s=a==null?t.e:a,r=c==null?t.as:c,q=b==null?t.at:b
return new A.bj(t.a,t.b,t.c,t.d,s,t.f,t.r,t.w,t.x,t.y,t.z,t.Q,r,q)},
b8(){return this.ar(null,null,null)},
q(){var t,s,r,q,p,o=this,n=o.c,m=o.d,l=o.e.q(),k=o.r
k=k==null?null:k.q()
t=o.w
t=t==null?null:t.q()
s=A.f([],u.d)
for(r=o.f,q=r.length,p=0;p<r.length;r.length===q||(0,A.q)(r),++p)s.push(r[p].q())
r=o.as
q=o.at
return A.A(["type","lines","bpl",n,"lines",m,"totalBet",n*m,"base",l,"wheel",k,"hold",t,"free",s,"expanding",o.x,"nudges",o.y,"holdOffered",o.z,"held",o.Q,"uncapped",r,"total",q,"capped",q<r],u.N,u.X)}}
A.av.prototype={
q(){var t=this
return A.A(["sym",t.a,"reels",t.b,"ways",t.c,"base",t.d,"mult",t.e,"amount",t.f,"positions",A.f_(t.r)],u.N,u.X)}}
A.ak.prototype={
gE(){return B.a.D(this.b,0,new A.ct(),u.S)},
q(){var t,s,r,q=this,p=A.f([],u.d)
for(t=q.b,s=t.length,r=0;r<t.length;t.length===s||(0,A.q)(t),++r)p.push(t[r].q())
return A.A(["grid",q.a,"wins",p,"mult",q.c,"total",q.gE()],u.N,u.X)}}
A.ct.prototype={
$2(a,b){return A.c(a)+u.d9.a(b).f},
$S:34}
A.cc.prototype={
gE(){return B.a.D(this.d,0,new A.dq(),u.S)},
gbn(){return B.a.D(this.b,1,new A.dr(),u.S)},
q(){var t,s,r,q=this,p=A.f([],u.d)
for(t=q.d,s=t.length,r=0;r<t.length;t.length===s||(0,A.q)(t),++r)p.push(t[r].q())
return A.A(["mode",q.a.b,"heights",q.b,"stops",q.c,"cascades",p,"sc",q.e,"fsAwarded",q.f,"ways",q.gbn(),"total",q.gE()],u.N,u.X)}}
A.dq.prototype={
$2(a,b){return A.c(a)+u.I.a(b).gE()},
$S:23}
A.dr.prototype={
$2(a,b){return A.c(a)*A.c(b)},
$S:0}
A.dp.prototype={
q(){var t,s,r,q=this,p=q.a,o=q.c.q(),n=A.f([],u.d)
for(t=q.d,s=t.length,r=0;r<t.length;t.length===s||(0,A.q)(t),++r)n.push(t[r].q())
t=q.e
s=q.f
return A.A(["type","ways","coin",p,"totalBet",p*q.b,"base",o,"free",n,"uncapped",t,"total",s,"capped",s<t],u.N,u.X)}}
A.c6.prototype={$ifX:1}
A.dS.prototype={
$2(a,b){return A.c(a)+this.a.i("Q<0>").a(b).b},
$S(){return this.a.i("a(a,Q<0>)")}}
A.aQ.prototype={
aB(a,b,c){return this.bh(a,b,c)},
aC(a7,a8,a9,b0,b1){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=null
u.cz.a(a8)
u.cl.a(a9)
t=a5.a
if(!B.a.A(t.ay,a7))A.Y(A.cp(a7,"betPerLine","nivel no permitido"))
if(b0<1||b0>t.gaA())A.Y(A.cp(b0,"lines",a6))
s=a8==null
if(!s)if(a9!=null){r=t.d
r=J.w(a8.a)!==r||a9.length!==r}else r=!0
else r=!1
if(r)throw A.d(A.aH("retenci\xf3n inv\xe1lida"))
q=a7*b0
p=q*t.ax
r=u.t
o=A.f([],r)
for(n=t.d,m=t.r,l=b1.a,k=0;k<n;++k){j=s?a6:a8.$ti.y[1].a(J.aG(a8.a,k))
if(j==null)j=!1
i=m.length
if(j){if(!(k<a9.length))return A.h(a9,k)
j=a9[k]
if(!(k<i))return A.h(m,k)
j=B.b.R(j,J.w(m[k]))}else{if(!(k<i))return A.h(m,k)
j=l.H(J.w(m[k]))}o.push(j)}h=a5.au(a7,b0,B.e,o)
o=t.cx
m=o!=null
if(m)h=a5.b3(h,b1)
g=h.gE()
if(h.x){f=a5.aZ(q,b1)
g+=f.c}else f=a6
if(m&&h.z.length>=o.b){e=a5.aU(h.z,q,b1)
g+=e.d}else e=a6
d=t.as
c=A.f([],u.ai)
if(d!=null&&h.w>0){o=d.b
b=o!=null?A.f6(o.a,b1,u.w):a6
a=h.w
o=t.w
m=d.e
for(;;){if(!(a>0&&c.length<m&&g<p))break
j=A.f([],r)
for(i=o.length,a0=0;a0<o.length;o.length===i||(0,A.q)(o),++a0)j.push(l.H(J.w(o[a0])))
a1=a5.av(a7,b,b0,B.i,j)
B.a.n(c,a1)
g+=a1.gE()
a=a-1+a1.w}}else b=a6
a2=t.cy
a3=0
a4=!1
if(a2!=null)if(g===0&&l.H(1000)<a2.b)a3=A.f6(a2.c,b1,u.S)
else a4=s&&l.H(1000)<a2.a
s=s?A.cN(n,!1,!1,u.y):a8
r=g>p?p:g
return new A.bj(t.a,t.c,a7,b0,h,c,f,e,b,a3,a4,s,g,r)},
bh(a,b,c){return this.aC(a,null,null,b,c)},
b5(a,b){var t,s,r,q,p,o,n,m,l,k,j,i,h,g
u.L.a(b)
t=b.a
s=J.ai(t)
r=this.a
q=r.d
if(s.gj(t)!==q||b.b4(b,new A.d9())||b.D(b,0,new A.da(),u.S)>a.y)throw A.d(A.aH("plan de avances inv\xe1lido"))
p=A.f([],u.t)
for(o=a.e.b,n=o.length,m=b.$ti.y[1],l=r.r,k=0;k<q;++k){if(!(k<n))return A.h(o,k)
j=o[k]
i=m.a(s.h(t,k))
if(typeof i!=="number")return A.i9(i)
if(!(k<l.length))return A.h(l,k)
p.push(B.j.R(j-i,J.w(l[k])))}t=a.c
s=a.d
h=this.au(t,s,B.e,p)
g=t*s*r.ax
r=h.gE()
return a.ar(h,h.gE()>g?g:h.gE(),r)},
b3(a,b){var t,s,r,q,p,o=this.a,n=o.cx
n.toString
t=A.f([],u.v)
for(s=o.d,o=o.e,r=a.c,n=n.a,q=0;q<s;++q)for(p=0;p<o;++p){if(!(q<r.length))return A.h(r,q)
if(J.aG(r[q],p)===n)B.a.n(t,this.ag(q,p,b))}return new A.bm(a.a,a.b,r,a.d,a.e,a.f,a.r,a.w,a.x,a.y,t)},
ag(a,b,c){var t,s,r,q,p,o=this.a.cx,n=c.a.H(o.gac())
for(t=o.e,s=t.length,r=0;r<s;++r){q=t[r]
p=q.b
if(n<p)return new A.ac(a,b,q.a,q.c)
n-=p}throw A.d(A.bp("tabla de monedas vac\xeda"))},
aU(a1,a2,a3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
u.a6.a(a1)
t=this.a
s=t.cx
s.toString
r=t.d
t=t.e
q=r*t
p=u.S
o=A.eu(p)
for(n=a1.length,m=0;m<a1.length;a1.length===n||(0,A.q)(a1),++m){l=a1[m]
o.n(0,l.a*t+l.b)}k=A.f([],u.bs)
j=s.c
n=a3.a
i=s.d
h=u.v
g=j
for(;;){if(!(g>0&&o.a<q))break;--g
f=A.f([],h)
for(e=0;e<r;++e)for(d=e*t,c=0;c<t;++c){b=d+c
if(o.A(0,b))continue
if(n.H(1e4)<i){B.a.n(f,this.ag(e,c,a3))
o.n(0,b)}}if(f.length!==0)g=j
B.a.n(k,new A.bR(f,o.a===q?0:g))}a=o.a===q
t=A.a_(a1,u.V)
for(r=k.length,m=0;m<k.length;k.length===r||(0,A.q)(k),++m)B.a.S(t,k[m].a)
a0=B.a.D(t,0,new A.d8(),p)
return new A.cG(a1,k,a,(a0+(a?s.f:0))*a2)},
aZ(a,b){var t,s,r,q,p,o,n=this.a.at,m=b.a.H(n.gac())
for(t=A.dW(n.b,0,u.Y),s=J.O(t.a),r=t.b,t=new A.T(s,r,A.j(t).i("T<1>"));t.l();){q=t.c
q=q>=0?new A.R(r+q,s.gm()):A.Y(A.aJ())
p=q.a
o=q.b
q=o.b
if(m<q){t=o.a
return new A.ds(p,t,t*a)}m-=q}throw A.d(A.bp("rueda sin segmentos"))},
av(a7,a8,a9,b0,b1){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=null
u.L.a(b1)
t=b0===B.e
s=this.a
r=t?s.r:s.w
q=A.f([],u.E)
for(p=s.d,o=s.e,n=u.s,m=0;m<p;++m){l=A.f([],n)
for(k=0;k<o;++k){if(!(m<r.length))return A.h(r,m)
j=r[m]
if(!(m<b1.length))return A.h(b1,m)
i=J.ai(j)
l.push(i.h(j,B.b.R(b1[m]+k,i.gj(j))))}q.push(l)}h=s.as
o=b0===B.i
if(o){n=h==null?a6:h.d
g=n==null?1:n}else g=1
f=A.f([],u.k)
for(e=0;e<a9;++e){d=this.aQ(e,q,a7,g)
if(d!=null)B.a.n(f,d)}for(n=q.length,l=s.dx,c=0,b=0,a=0;a<q.length;q.length===n||(0,A.q)(q),++a)for(j=J.O(q[a]);j.l();){a0=l.h(0,j.gm()).c
if(a0===B.m)++c
if(a0===B.u)++b}n=s.z.h(0,c)
if(n==null)n=0
if(o){o=h==null
l=o?a6:h.a
if(l==null){o=o?a6:h.c
a1=o}else a1=l}else a1=h==null?a6:h.c
a2=a1==null?a6:a1.h(0,c)
if(a2==null)a2=0
a3=a6
if(a8!=null){o=A.f([],u.t)
for(m=0;m<p;++m){if(!(m<q.length))return A.h(q,m)
if(J.ei(q[m],a8))o.push(m)}p=s.y.h(0,a8)
a4=p==null?a6:p.h(0,o.length)
if(a4==null)a4=0
if(a4>0){a5=a4*a7*g
a3=new A.cw(a8,o,a5,a5*a9)}}p=A.ev(b1,u.S)
if(t){t=s.at
t=t!=null&&b>=t.a}else t=!1
return new A.bm(b0,p,q,f,c,n*(a7*a9)*g,b,a2,t,a3,B.I)},
au(a,b,c,d){return this.av(a,null,b,c,d)},
aQ(a4,a5,a6,a7){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
u.c.a(a5)
t=this.a
s=t.x
if(!(a4<s.length))return A.h(s,a4)
r=s[a4]
s=A.f([],u.s)
for(q=t.d,p=J.a2(r),o=0;o<q;++o){if(!(o<a5.length))return A.h(a5,o)
s.push(J.aG(a5[o],p.h(r,o)))}n=new A.d7(this,s)
m=new A.d6(this)
l=A.f([],u.cm)
k=0
for(;;){if(!(k<s.length&&n.$1(k).c===B.d))break;++k}if(k>0){if(0>=s.length)return A.h(s,0)
q=s[0]
B.a.n(l,new A.az([q,k,m.$2(q,k),1]))}if(k<s.length&&n.$1(k).c===B.l){if(!(k<s.length))return A.h(s,k)
j=s[k]
i=0
h=1
for(;;){if(i<s.length)q=s[i]===j||n.$1(i).c===B.d
else q=!1
if(!q)break
if(n.$1(i).c===B.d)h*=n.$1(i).d;++i}B.a.n(l,new A.az([j,i,m.$2(j,i),h]))
for(t=t.Q,q=t.length,g=0;g<t.length;t.length===q||(0,A.q)(t),++g){f=t[g]
e=f.b
d=0
c=1
for(;;){if(d<s.length)b=e.A(0,s[d])||n.$1(d).c===B.d
else b=!1
if(!b)break
if(n.$1(d).c===B.d)c*=n.$1(d).d;++d}e=f.c.h(0,d)
if(e==null)e=0
B.a.n(l,new A.az([f.a,d,e,c]))}}for(t=l.length,a=null,g=0;g<t;++g){a0=l[g]
s=a0.a
q=s[2]
if(q>0)if(a!=null){s=s[3]
e=a.a
e=q*s>e[2]*e[3]
s=e}else s=!0
else s=!1
if(s)a=a0}if(a==null)return null
t=a.a
a1=t[0]
a2=t[1]
a3=t[2]
h=t[3]*a7
t=A.f([],u.u)
for(o=0;o<a2;++o)t.push(new A.R(o,p.h(r,o)))
return new A.aq(a4,a1,a2,t,a3,h,a3*h*a6)},
$icB:1}
A.d9.prototype={
$1(a){return A.c(a)<0},
$S:2}
A.da.prototype={
$2(a,b){return A.c(a)+A.c(b)},
$S:0}
A.d8.prototype={
$2(a,b){return A.c(a)+u.V.a(b).c},
$S:24}
A.d7.prototype={
$1(a){var t=this.b
if(!(a<t.length))return A.h(t,a)
t=this.a.a.dx.h(0,t[a])
t.toString
return t},
$S:25}
A.d6.prototype={
$2(a,b){var t=this.a.a.y.h(0,a)
t=t==null?null:t.h(0,b)
if(t==null)t=0
return t},
$S:26}
A.cb.prototype={
aB(a,b,c){return this.bg(a,c)},
bg(a,b){var t,s,r,q,p,o,n,m,l=this,k=l.a
if(!B.a.A(k.ay,a))throw A.d(A.cp(a,"coin","nivel no permitido"))
t=l.b.d
s=a*t*k.ax
r=l.ae(B.e,a,1,b,s)
q=r.gE()
p=A.f([],u.dc)
o=k.as
if(o!=null&&r.f>0){n=r.f
k=o.e
for(;;){if(!(n>0&&p.length<k&&q<s))break
m=l.ae(B.i,a,1,b,s-q)
B.a.n(p,m)
q+=m.gE()
n=n-1+m.f}}return new A.dp(a,t,r,p,q,q>s?s:q)},
ae(a,b,c,d,e){var t,s,r,q=this,p=q.a,o=a===B.e?p.r:p.w,n=u.t,m=A.f([],n)
for(p=p.d,t=q.b.a,s=0;s<p;++s)m.push(t+q.aT(d))
p=A.f([],n)
for(n=o.length,t=d.a,r=0;r<o.length;o.length===n||(0,A.q)(o),++r)p.push(t.H(J.w(o[r])))
return q.bk(e,b,m,a,c,p)},
aT(a){var t,s,r,q,p=this.b.c,o=u.S,n=a.a.H(p.D(p,0,new A.di(),o))
for(p=A.dW(p,0,o),o=J.O(p.a),t=p.b,p=new A.T(o,t,A.j(p).i("T<1>"));p.l();){s=p.c
s=s>=0?new A.R(t+s,o.gm()):A.Y(A.aJ())
r=s.a
q=s.b
if(n<q)return r
n-=q}throw A.d(A.bp("pesos de altura vac\xedos"))},
bk(a8,a9,b0,b1,b2,b3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6={},a7=u.L
a7.a(b0)
a7.a(b3)
a7=a5.a
t=b1===B.e?a7.r:a7.w
s=u.S
r=A.a_(b3,s)
q=u.E
p=A.f([],q)
for(o=a7.d,n=u.s,m=0;m<o;++m){l=A.f([],n)
k=0
for(;;){if(!(m<b0.length))return A.h(b0,m)
if(!(k<b0[m]))break
if(!(m<t.length))return A.h(t,m)
j=t[m]
if(!(m<b3.length))return A.h(b3,m)
i=J.ai(j)
l.push(i.h(j,B.b.R(b3[m]+k,i.gj(j))));++k}p.push(l)}a6.a=p
h=A.f([],u.r)
p=b1===B.i
g=p?a5.b.e:0
for(n=u.R,l=u.N,f=b2,e=0;;){d=a5.bb(a6.a,a9,f)
j=A.f([],q)
for(i=a6.a,c=i.length,b=0;b<i.length;i.length===c||(0,A.q)(i),++b){a=A.a_(i[b],l)
j.push(a)}B.a.n(h,new A.ak(j,d,f))
if(d.length===0)break
e+=B.a.gbf(h).gE()
if(e>=a8)break
j=A.eu(n)
for(i=d.length,b=0;b<d.length;d.length===i||(0,A.q)(d),++b)j.S(0,d[b].r)
i=A.f([],q)
for(m=0;m<o;++m)i.push(new A.dl(a6,m,j,t,r).$0())
a6.a=i
f+=g}a0=B.a.D(B.a.gbc(h).a,0,new A.dm(a5),s)
a1=a7.as
if(p){a7=a1==null
s=a7?null:a1.a
if(s==null){a7=a7?null:a1.c
a2=a7}else a2=s}else a2=a1==null?null:a1.c
if(a2!=null&&a2.a!==0){a3=new A.U(a2,A.j(a2).i("U<1>")).bi(0,new A.dn())
a4=a2.h(0,a0>a3?a3:a0)
if(a4==null)a4=0}else a4=0
return new A.cc(b1,b0,b3,h,a0,a4)},
bb(a,b,a0){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c
u.c.a(a)
t=A.f([],u.cd)
for(s=this.a,r=s.y,r=new A.ar(r,A.j(r).i("ar<1,2>")).gp(0),s=s.dx,q=u.u,p=u.az,o=u.z,n=o.i("e.E");r.l();){m=r.d
l={}
k=m.a
if(s.h(0,k).c!==B.l)continue
l.a=0
j=A.f([],q)
for(i=1,h=0;h<a.length;++h){g=0
f=0
for(;;){if(!(h<a.length))return A.h(a,h)
if(!(f<J.w(a[h])))break
if(!(h<a.length))return A.h(a,h)
e=J.aG(a[h],f)
if(e===k||s.h(0,e).c===B.d){++g
B.a.n(j,new A.R(h,f))}++f}if(g===0)break
i*=g;++l.a}d=m.b.h(0,l.a)
if(d==null)d=0
if(d>0){c=A.a_(new A.W(j,p.a(new A.dj(l)),o),n)
B.a.n(t,new A.av(k,l.a,i,d,a0,d*i*b*a0,c))}}return t},
$icB:1}
A.di.prototype={
$2(a,b){return A.c(a)+A.c(b)},
$S:0}
A.dl.prototype={
$0(){var t,s,r,q,p=this,o=u.s,n=A.f([],o),m=p.a,l=p.b,k=p.c,j=0
for(;;){t=m.a
if(!(l<t.length))return A.h(t,l)
if(!(j<J.w(t[l])))break
if(!k.A(0,new A.R(l,j))){t=m.a
if(!(l<t.length))return A.h(t,l)
n.push(J.aG(t[l],j))}++j}m=m.a
if(!(l<m.length))return A.h(m,l)
s=J.w(m[l])-n.length
m=p.d
if(!(l<m.length))return A.h(m,l)
r=J.w(m[l])
o=A.f([],o)
for(k=p.e,q=s;q>=1;--q){if(!(l<m.length))return A.h(m,l)
t=m[l]
if(!(l<k.length))return A.h(k,l)
o.push(J.aG(t,B.b.R(k[l]-q,r)))}if(!(l<k.length))return A.h(k,l)
B.a.B(k,l,B.b.R(k[l]-s,r))
o=A.a_(o,u.N)
B.a.S(o,n)
return o},
$S:27}
A.dm.prototype={
$2(a,b){return A.c(a)+J.fs(u.h.a(b),new A.dk(this.a)).gj(0)},
$S:28}
A.dk.prototype={
$1(a){return this.a.a.dx.h(0,A.p(a)).c===B.m},
$S:29}
A.dn.prototype={
$2(a,b){A.c(a)
A.c(b)
return a>b?a:b},
$S:0}
A.dj.prototype={
$1(a){return u.R.a(a).a<this.a.a},
$S:30}
A.dO.prototype={
$1(a){var t,s=A.fW(u.P.a(B.c.a7(A.p(a),null)))
if(s.CW==="ways"){t=s.db
t.toString
t=new A.cb(s,t)}else t=new A.aQ(s)
$.e8.B(0,s.a,t)
return A.hz(s)},
$S:31}
A.dP.prototype={
$4(a,b,c,d){A.p(a)
A.e7(b)
A.e7(c)
A.bG(d)
A.c(b)
A.c(c)
return A.hR(a,b,c,d==null?null:d)},
$S:32}
A.dQ.prototype={
$2(a,b){var t,s,r
A.p(a)
A.p(b)
t=$.e8.h(0,a)
t.toString
u.B.a(t)
s=$.ck.h(0,a)
if(s==null||s.y===0)A.Y(A.bp("no hay avances disponibles"))
r=t.b5(s,J.aa(u.j.a(B.c.a7(b,null)),u.S))
$.ck.B(0,a,r.b8())
$.ck.bj(0,a)
return B.c.Y(r.q(),null)},
$S:33};(function aliases(){var t=J.ae.prototype
t.aI=t.k})();(function installTearOffs(){var t=hunkHelpers._static_2,s=hunkHelpers._instance_1u,r=hunkHelpers._static_1
t(J,"hD","fL",22)
s(A.ad.prototype,"gb7","M",12)
r(A,"i1","ht",3)})();(function inheritance(){var t=hunkHelpers.mixin,s=hunkHelpers.inherit,r=hunkHelpers.inheritMany
s(A.m,null)
r(A.m,[A.dY,J.bT,A.bk,J.aj,A.e,A.b_,A.u,A.cR,A.L,A.bd,A.bt,A.T,A.b3,A.X,A.b0,A.ab,A.df,A.cP,A.C,A.cM,A.as,A.ba,A.b9,A.dB,A.V,A.cf,A.dz,A.aP,A.cj,A.ax,A.n,A.bM,A.bO,A.dw,A.cd,A.bn,A.dt,A.cx,A.o,A.bh,A.aR,A.cg,A.Q,A.cv,A.am,A.cE,A.cD,A.dh,A.cS,A.bQ,A.cz,A.af,A.cq,A.a0,A.aq,A.cw,A.ac,A.bm,A.ds,A.bR,A.cG,A.bj,A.av,A.ak,A.cc,A.dp,A.c6,A.aQ,A.cb])
r(J.bT,[J.bV,J.b6,J.b7,J.aL,J.aM,J.aK,J.ap])
r(J.b7,[J.ae,J.i,A.au,A.bg])
r(J.ae,[J.c1,J.aS,J.a6])
s(J.bU,A.bk)
s(J.cI,J.i)
r(J.aK,[J.b5,J.bW])
r(A.e,[A.ag,A.l,A.at,A.W,A.b4])
r(A.ag,[A.al,A.bF])
s(A.bv,A.al)
s(A.bu,A.bF)
s(A.a4,A.bu)
r(A.u,[A.c_,A.br,A.bY,A.ca,A.c5,A.ce,A.b8,A.bI,A.a3,A.bs,A.c9,A.bo,A.bN])
r(A.l,[A.B,A.U,A.bb,A.ar])
r(A.B,[A.bq,A.a7,A.ci])
s(A.b2,A.at)
s(A.b1,A.b4)
r(A.X,[A.aT,A.aU,A.aV])
s(A.R,A.aT)
s(A.by,A.aU)
s(A.az,A.aV)
r(A.ab,[A.bL,A.bK,A.c8,A.dJ,A.dL,A.cU,A.cV,A.d_,A.d1,A.cX,A.d3,A.d4,A.d5,A.cr,A.d9,A.d7,A.dk,A.dj,A.dO,A.dP])
r(A.bL,[A.cu,A.dK,A.cO,A.dx,A.dM,A.cF,A.cW,A.d0,A.cY,A.cT,A.cZ,A.d2,A.cC,A.cA,A.cs,A.dc,A.dd,A.db,A.ct,A.dq,A.dr,A.dS,A.da,A.d8,A.d6,A.di,A.dm,A.dn,A.dQ])
s(A.an,A.b0)
s(A.bi,A.br)
r(A.c8,[A.c7,A.aI])
r(A.C,[A.ad,A.ch])
r(A.bg,[A.be,A.aN])
s(A.bw,A.aN)
s(A.bx,A.bw)
s(A.bf,A.bx)
s(A.c0,A.bf)
s(A.bA,A.ce)
s(A.bz,A.aP)
s(A.aw,A.bz)
s(A.bZ,A.b8)
s(A.cJ,A.bM)
r(A.bO,[A.cL,A.cK])
s(A.dv,A.dw)
r(A.a3,[A.aO,A.bS])
r(A.cd,[A.a1,A.bl])
s(A.dl,A.bK)
t(A.bF,A.n)
t(A.bw,A.n)
t(A.bx,A.b3)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{a:"int",D:"double",J:"num",b:"String",t:"bool",bh:"Null",k:"List",m:"Object",F:"Map",P:"JSObject"},mangledNames:{},types:["a(a,a)","o<a,a>(b,@)","t(a)","@(@)","~(m?,m?)","o<b,a>(b,@)","k<a>(@)","a0(@)","b(a0)","@(@,b)","k<k<b>>(b)","k<b>(@)","t(m?)","o<b,F<a,a>>(b,@)","~(t,b)","@(b)","t(Q<b>)","a(a,af)","af(@)","a(a,am)","a(+(D,a,b),+(D,a,b))","a(a,aq)","a(@,@)","a(a,ak)","a(a,ac)","a0(a)","a(b?,a)","k<b>()","a(a,k<b>)","t(b)","t(+(a,a))","b(b)","b(b,D,D,b?)","b(b,b)","a(a,av)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.R&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.by&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;":a=>b=>b instanceof A.az&&A.il(a,b.a)}}
A.hg(v.typeUniverse,JSON.parse('{"c1":"ae","aS":"ae","a6":"ae","it":"au","bV":{"t":[],"G":[]},"b6":{"G":[]},"b7":{"P":[]},"ae":{"P":[]},"i":{"k":["1"],"l":["1"],"P":[],"e":["1"]},"bU":{"bk":[]},"cI":{"i":["1"],"k":["1"],"l":["1"],"P":[],"e":["1"]},"aj":{"x":["1"]},"aK":{"D":[],"J":[],"a5":["J"]},"b5":{"D":[],"a":[],"J":[],"a5":["J"],"G":[]},"bW":{"D":[],"J":[],"a5":["J"],"G":[]},"ap":{"b":[],"a5":["b"],"G":[]},"ag":{"e":["2"]},"b_":{"x":["2"]},"al":{"ag":["1","2"],"e":["2"],"e.E":"2"},"bv":{"al":["1","2"],"ag":["1","2"],"l":["2"],"e":["2"],"e.E":"2"},"bu":{"n":["2"],"k":["2"],"ag":["1","2"],"l":["2"],"e":["2"]},"a4":{"bu":["1","2"],"n":["2"],"k":["2"],"ag":["1","2"],"l":["2"],"e":["2"],"n.E":"2","e.E":"2"},"c_":{"u":[]},"l":{"e":["1"]},"B":{"l":["1"],"e":["1"]},"bq":{"B":["1"],"l":["1"],"e":["1"],"e.E":"1","B.E":"1"},"L":{"x":["1"]},"at":{"e":["2"],"e.E":"2"},"b2":{"at":["1","2"],"l":["2"],"e":["2"],"e.E":"2"},"bd":{"x":["2"]},"a7":{"B":["2"],"l":["2"],"e":["2"],"e.E":"2","B.E":"2"},"W":{"e":["1"],"e.E":"1"},"bt":{"x":["1"]},"b4":{"e":["+(a,1)"],"e.E":"+(a,1)"},"b1":{"b4":["1"],"l":["+(a,1)"],"e":["+(a,1)"],"e.E":"+(a,1)"},"T":{"x":["+(a,1)"]},"R":{"aT":[],"X":[]},"by":{"aU":[],"X":[]},"az":{"aV":[],"X":[]},"b0":{"F":["1","2"]},"an":{"b0":["1","2"],"F":["1","2"]},"bi":{"u":[]},"bY":{"u":[]},"ca":{"u":[]},"ab":{"ao":[]},"bK":{"ao":[]},"bL":{"ao":[]},"c8":{"ao":[]},"c7":{"ao":[]},"aI":{"ao":[]},"c5":{"u":[]},"ad":{"C":["1","2"],"et":["1","2"],"F":["1","2"],"C.K":"1","C.V":"2"},"U":{"l":["1"],"e":["1"],"e.E":"1"},"as":{"x":["1"]},"bb":{"l":["1"],"e":["1"],"e.E":"1"},"ba":{"x":["1"]},"ar":{"l":["o<1,2>"],"e":["o<1,2>"],"e.E":"o<1,2>"},"b9":{"x":["o<1,2>"]},"aT":{"X":[]},"aU":{"X":[]},"aV":{"X":[]},"au":{"P":[],"G":[]},"bg":{"P":[]},"be":{"eo":[],"P":[],"G":[]},"aN":{"bX":["1"],"P":[]},"bf":{"n":["a"],"k":["a"],"bX":["a"],"l":["a"],"P":[],"e":["a"],"b3":["a"]},"c0":{"n":["a"],"k":["a"],"bX":["a"],"l":["a"],"P":[],"e":["a"],"b3":["a"],"G":[],"n.E":"a"},"ce":{"u":[]},"bA":{"u":[]},"aw":{"aP":["1"],"e2":["1"],"l":["1"],"e":["1"]},"ax":{"x":["1"]},"C":{"F":["1","2"]},"aP":{"e2":["1"],"l":["1"],"e":["1"]},"bz":{"aP":["1"],"e2":["1"],"l":["1"],"e":["1"]},"ch":{"C":["b","@"],"F":["b","@"],"C.K":"b","C.V":"@"},"ci":{"B":["b"],"l":["b"],"e":["b"],"e.E":"b","B.E":"b"},"b8":{"u":[]},"bZ":{"u":[]},"D":{"J":[],"a5":["J"]},"a":{"J":[],"a5":["J"]},"k":{"l":["1"],"e":["1"]},"J":{"a5":["J"]},"b":{"a5":["b"]},"cd":{"dV":[]},"bI":{"u":[]},"br":{"u":[]},"a3":{"u":[]},"aO":{"u":[]},"bS":{"u":[]},"bs":{"u":[]},"c9":{"u":[]},"bo":{"u":[]},"bN":{"u":[]},"bn":{"u":[]},"aR":{"fY":[]},"cg":{"fS":[]},"a1":{"dV":[]},"bl":{"dV":[]},"c6":{"fX":[]},"aQ":{"cB":[]},"cb":{"cB":[]},"fZ":{"k":["a"],"l":["a"],"e":["a"]}}'))
A.hf(v.typeUniverse,JSON.parse('{"bF":2,"aN":1,"bz":1,"bM":2,"bO":2}'))
var u=(function rtii(){var t=A.aC
return{I:t("ak"),V:t("ac"),A:t("am"),l:t("a5<@>"),W:t("l<@>"),C:t("u"),Z:t("ao"),q:t("e<@>"),r:t("i<ak>"),v:t("i<ac>"),D:t("i<am>"),Q:t("i<bQ>"),bs:t("i<bR>"),k:t("i<aq>"),E:t("i<k<b>>"),a4:t("i<k<a>>"),J:t("i<F<b,m>>"),d:t("i<F<b,m?>>"),G:t("i<m>"),u:t("i<+(a,a)>"),an:t("i<+(D,a,b)>"),cm:t("i<+(b,a,a,a)>"),ai:t("i<bm>"),s:t("i<b>"),dc:t("i<cc>"),cd:t("i<av>"),x:t("i<Q<b>>"),aO:t("i<Q<a>>"),n:t("i<@>"),t:t("i<a>"),T:t("b6"),m:t("P"),M:t("a6"),p:t("bX<@>"),bg:t("aq"),a6:t("k<ac>"),c:t("k<k<b>>"),h:t("k<b>"),j:t("k<@>"),L:t("k<a>"),O:t("o<b,a>"),a:t("o<a,a>"),ac:t("o<b,F<a,a>>"),P:t("F<b,@>"),bC:t("F<@,@>"),cI:t("F<a,a>"),b:t("bh"),K:t("m"),cY:t("iv"),F:t("+()"),R:t("+(a,a)"),cv:t("+(D,a,b)"),f:t("a0"),B:t("aQ"),N:t("b"),b6:t("a1"),bW:t("G"),o:t("aS"),d9:t("av"),U:t("Q<b>"),cL:t("Q<a>"),Y:t("af"),z:t("W<+(a,a)>"),y:t("t"),az:t("t(+(a,a))"),i:t("D"),S:t("a"),bc:t("eq<bh>?"),aQ:t("P?"),cz:t("k<t>?"),_:t("k<@>?"),cl:t("k<a>?"),e:t("F<b,@>?"),X:t("m?"),w:t("b?"),g:t("cj?"),cG:t("t?"),dd:t("D?"),a3:t("a?"),ae:t("J?"),H:t("J"),cQ:t("~(b,@)")}})();(function constants(){var t=hunkHelpers.makeConstList
B.C=J.bT.prototype
B.a=J.i.prototype
B.b=J.b5.prototype
B.j=J.aK.prototype
B.h=J.ap.prototype
B.D=J.a6.prototype
B.E=J.b7.prototype
B.K=A.be.prototype
B.t=J.c1.prototype
B.n=J.aS.prototype
B.p=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.w=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.B=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.x=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.A=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.z=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.y=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.o=function(hooks) { return hooks; }

B.c=new A.cJ()
B.f=new A.cR()
B.F=new A.cK(null)
B.G=new A.cL(null)
B.l=new A.a1(0,"regular")
B.d=new A.a1(1,"wild")
B.m=new A.a1(2,"scatter")
B.u=new A.a1(3,"bonus")
B.v=new A.a1(4,"coin")
B.H=t([B.l,B.d,B.m,B.u,B.v],A.aC("i<a1>"))
B.I=t([],u.v)
B.P=t([],u.Q)
B.q=t([],u.n)
B.r={}
B.J=new A.an(B.r,[],A.aC("an<b,a>"))
B.k=new A.an(B.r,[],A.aC("an<b,@>"))
B.e=new A.bl(0,"base")
B.i=new A.bl(1,"free")
B.L=A.dT("iq")
B.M=A.dT("eo")
B.N=A.dT("m")
B.O=A.dT("fZ")})();(function staticFields(){$.du=null
$.N=A.f([],u.G)
$.ew=null
$.em=null
$.el=null
$.f3=null
$.f1=null
$.f7=null
$.dG=null
$.dN=null
$.ed=null
$.dy=A.f([],A.aC("i<k<m>?>"))
$.e8=A.bc(u.N,A.aC("cB"))
$.ck=A.bc(u.N,A.aC("bj"))})();(function lazyInitializers(){var t=hunkHelpers.lazyFinal
t($,"is","fb",()=>A.dH("_$dart_dartClosure"))
t($,"ir","eg",()=>A.dH("_$dart_dartClosure_dartJSInterop"))
t($,"iI","fn",()=>A.f([new J.bU()],A.aC("i<bk>")))
t($,"iw","fd",()=>A.a9(A.dg({
toString:function(){return"$receiver$"}})))
t($,"ix","fe",()=>A.a9(A.dg({$method$:null,
toString:function(){return"$receiver$"}})))
t($,"iy","ff",()=>A.a9(A.dg(null)))
t($,"iz","fg",()=>A.a9(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"iC","fj",()=>A.a9(A.dg(void 0)))
t($,"iD","fk",()=>A.a9(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"iB","fi",()=>A.a9(A.eB(null)))
t($,"iA","fh",()=>A.a9(function(){try{null.$method$}catch(s){return s.message}}()))
t($,"iF","fm",()=>A.a9(A.eB(void 0)))
t($,"iE","fl",()=>A.a9(function(){try{(void 0).$method$}catch(s){return s.message}}()))
t($,"iG","cn",()=>A.f4(B.N))
t($,"iu","fc",()=>{var s=new A.cg(new DataView(new ArrayBuffer(8)))
s.aK()
return s})
t($,"iH","eh",()=>new A.c6($.fc()))})();(function nativeSupport(){!function(){var t=function(a){var n={}
n[a]=1
return Object.keys(hunkHelpers.convertToFastObject(n))[0]}
v.getIsolateTag=function(a){return t("___dart_"+a+v.isolateTag)}
var s="___dart_isolate_tags_"
var r=Object[s]||(Object[s]=Object.create(null))
var q="_ZxYxX"
for(var p=0;;p++){var o=t(q+"_"+p+"_")
if(!(o in r)){r[o]=1
v.isolateTag=o
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.au,SharedArrayBuffer:A.au,ArrayBufferView:A.bg,DataView:A.be,Uint8Array:A.c0})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Uint8Array:false})
A.aN.$nativeSuperclassTag="ArrayBufferView"
A.bw.$nativeSuperclassTag="ArrayBufferView"
A.bx.$nativeSuperclassTag="ArrayBufferView"
A.bf.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$1$0=function(){return this()}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$2$1=function(a){return this(a)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var t=document.scripts
function onLoad(b){for(var r=0;r<t.length;++r){t[r].removeEventListener("load",onLoad,false)}a(b.target)}for(var s=0;s<t.length;++s){t[s].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var t=A.ij
if(typeof dartMainRunner==="function"){dartMainRunner(t,[])}else{t([])}})})()
//# sourceMappingURL=engine.js.map
