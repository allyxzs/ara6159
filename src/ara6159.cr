# Celebration Curator (ARA 6159) - Plan celebrations worth remembering, without the rush
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:61590.
# Educational only: does not replace a qualified professional or emergency services.
require "http/server"
require "json"

module Ara6159
  VERSION         = "0.1.0"
  PORT            = 61590
  NAME_EN         = "Celebration Curator"
  NAME_PT         = "Curador de Celebração"
  NAME_ES         = "Curador de Celebración"
  DEFAULTS        = [18.0, 5.0, 1.0, 9.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure core: a = planned total, b = already done, c = pace per period,
  # d = periods left, variant = pace factor index (0..4).
  # Returns [remaining, needed per period, projected total, progress %].
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    remaining = [a - b, 0.0].max
    projected = b + c * f * d
    projected = [projected, a].min if a > 0
    [remaining, d > 0 ? remaining / d : 0.0, projected, a > 0 ? b / a * 100.0 : 0.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara6159"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[2] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#fde68a"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 6159 - projected total by pace</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Celebration Curator · ARA 6159</title><style>
:root{--acc:#fde68a;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#fde68a33,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:grid;grid-template-columns:1fr;gap:18px}header{background:linear-gradient(180deg,rgba(255,180,84,.35),var(--card) 70%)}.stats{grid-template-columns:repeat(4,1fr)}.big{text-align:center}
@media(max-width:820px){.wrap{grid-template-columns:1fr!important}.stats{grid-template-columns:repeat(2,1fr)!important}header,.notes{grid-column:1/-1!important}}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap layout-sunrise">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="Celebration Curator motif"><rect x="26" y="26" width="14" height="6" rx="3" fill="#fde68a" transform="rotate(30 33 29)"/><rect x="76" y="20" width="14" height="6" rx="3" fill="#fde68a" transform="rotate(-24 83 23)"/><circle cx="60" cy="52" r="9" fill="#fde68a"/><path d="M34 84 q13-16 26 0 q13 16 26 0" stroke="#fde68a" stroke-width="6" fill="none" stroke-linecap="round"/><circle cx="30" cy="62" r="5" fill="#fde68a"/><circle cx="92" cy="64" r="5" fill="#fde68a"/></svg></div><span class="pill">ARA 6159 · CRYSTAL · FESTIVALS & CELEBRATIONS</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool" style="display:contents"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="18.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="5.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="1.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="9.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><strong data-i18n="limits"></strong></p><p><button type="button" id="expbtn" data-i18n="exp"></button> <label style="display:inline-block"><span data-i18n="imp"></span> <input type="file" id="impfile" accept="application/json" style="width:auto"></label></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 6159 · Celebration Curator · 127.0.0.1:61590</footer>
<script>
var I18N={"en": {"calc": "Calculate", "variant": "Pace / variant", "result": "Result", "notes": "Leisure notes", "exp": "Export my data (JSON)", "imp": "Import data (JSON)", "skip": "Skip to the tool", "api": "API on this port", "local": "Local-first · no account · your notes never leave this device", "a11y": "This page is an example: full keyboard navigation, visible focus, alt text, aria-live results and reduced-motion support.", "name": "Celebration Curator", "tag": "Plan celebrations worth remembering, without the rush", "limits": "Educational, local-first tool: no accounts, no tracking, nothing leaves this device. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. In an emergency, call the emergency services.", "in0": "Celebrations planned", "out0": "Celebrations left", "note0": "Small and often beats big and rare: cake does not need an excuse.", "in1": "Celebrations already held", "out1": "Needed per month", "note1": "Pick the date, then the menu; the guest list follows the table size.", "in2": "Celebrations per month", "out2": "Projected celebrations", "note2": "One photo and three lines per celebration build a year worth rereading.", "in3": "Months left", "out3": "Progress so far (%)", "note3": "Guest notes stay on this device; export only what you choose.", "var0": "Gentle pace", "var1": "Base pace", "var2": "Focused pace", "var3": "Intensive pace", "var4": "Light week pace"}, "pt": {"calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas de lazer", "exp": "Exportar meus dados (JSON)", "imp": "Importar dados (JSON)", "skip": "Pular para a ferramenta", "api": "API nesta porta", "local": "Local e privado · sem conta · suas notas nunca saem deste aparelho", "a11y": "Esta página é exemplo: navegação completa por teclado, foco visível, textos alternativos, resultados aria-live e suporte a movimento reduzido.", "name": "Curador de Celebração", "tag": "Planeje celebrações para lembrar, sem correria", "limits": "Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Em emergência, ligue para os serviços de emergência.", "in0": "Celebrações planejadas", "out0": "Celebrações restantes", "note0": "Pequeno e frequente vence grande e raro: bolo não precisa de desculpa.", "in1": "Celebrações já realizadas", "out1": "Necessário por mês", "note1": "Escolha a data, depois o cardápio; a lista segue o tamanho da mesa.", "in2": "Celebrações por mês", "out2": "Celebrações projetadas", "note2": "Uma foto e três linhas por celebração constroem um ano que vale reler.", "in3": "Meses restantes", "out3": "Progresso até aqui (%)", "note3": "Notas de convidados ficam neste aparelho; exporte só o que escolher.", "var0": "Ritmo gentil", "var1": "Ritmo base", "var2": "Ritmo focado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana leve"}, "es": {"calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas de ocio", "exp": "Exportar mis datos (JSON)", "imp": "Importar datos (JSON)", "skip": "Saltar a la herramienta", "api": "API en este puerto", "local": "Local y privado · sin cuenta · tus notas nunca salen de este dispositivo", "a11y": "Esta página es un ejemplo: navegación completa por teclado, foco visible, textos alternativos, resultados aria-live y soporte de movimiento reducido.", "name": "Curador de Celebración", "tag": "Planifica celebraciones para recordar, sin prisas", "limits": "Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. En una emergencia, llama a los servicios de emergencia.", "in0": "Celebraciones planificadas", "out0": "Celebraciones restantes", "note0": "Pequeño y frecuente vence a grande y raro: el pastel no necesita excusa.", "in1": "Celebraciones ya realizadas", "out1": "Necesario por mes", "note1": "Elige la fecha, luego el menú; la lista sigue el tamaño de la mesa.", "in2": "Celebraciones por mes", "out2": "Celebraciones proyectadas", "note2": "Una foto y tres líneas por celebración construyen un año que vale releer.", "in3": "Meses restantes", "out3": "Progreso hasta aquí (%)", "note3": "Las notas de invitados quedan en este dispositivo; exporta solo lo que elijas.", "var0": "Ritmo amable", "var1": "Ritmo base", "var2": "Ritmo enfocado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana ligera"}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var rem=Math.max(a-b,0);return [rem,d>0?rem/d:0,a>0?Math.min(a,b+c*f*d):b+c*f*d,a>0?b/a*100:0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara6159-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
document.getElementById('expbtn').addEventListener('click',function(){
var data={agent:'ara6159',lang:document.documentElement.lang,variant:document.getElementById('variant').value,
inputs:[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;})};
var a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));
a.download='ara6159-data.json';a.click();URL.revokeObjectURL(a.href);});
document.getElementById('impfile').addEventListener('change',function(ev){
var file=ev.target.files[0];if(!file)return;var rd=new FileReader();
rd.onload=function(){try{var data=JSON.parse(rd.result);
if(data.inputs)data.inputs.forEach(function(v,j){document.getElementById('in'+j).value=v;});
if(data.variant!==undefined)document.getElementById('variant').value=data.variant;
if(data.lang)setLang(data.lang.slice(0,2));run();}catch(e){}};
rd.readAsText(file);});
var saved='en';try{saved=localStorage.getItem('ara6159-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara6159","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        if ["/", "/api/health", "/api/demo", "/api/calculate"].includes?(ctx.request.path)
          ctx.response.status_code = 405
          ctx.response.content_type = "application/json"
          ctx.response.print %({"error":"method not allowed"})
        else
          ctx.response.status_code = 404
          ctx.response.print "not found"
        end
      end
    end
    puts "ARA 6159 #{NAME_EN} at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara6159 #{VERSION}"
    else
      puts "usage: ara6159 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
