// Registro de la prueba. El ZIP de distribución no contiene este archivo.
(() => {
  const canvas = document.querySelector('canvas')
  const mode = location.pathname.startsWith('/test/') ? 'test' : 'play'
  const clock = () => Math.round(performance.now() * 1000) / 1000
  const language = location.hash === '#en' || location.search.includes('en') ? 'en' : 'es'
  const browser = /Firefox\//.test(navigator.userAgent) ? 'firefox' : navigator.userAgent.includes('Chrome/') ? 'chrome' : 'safari'
  const id = [browser, mode, language, Date.now()].join('-')
  const report = {browser, language, mode, ua:navigator.userAgent,
    navigation:performance.getEntriesByType('navigation')[0]?.type,
    hidden:[], errors:[], warnings:[], links:[], frames:[], marks:[], events:[], audio:[]}
  const contexts = []
  const event = name => report.events.push([name, clock()])
  const post = () => fetch('/results/'+id, {method:'POST', body:JSON.stringify(report)})
  post()
  window.addEventListener('load',()=>{event('load');post()})
  setTimeout(()=>{if (!report.marks.length) post()},3800)
  setTimeout(()=>{if (!report.marks.length) post()},11000)
  for (const name of ['error','warn']) {
    const original = console[name]
    console[name] = (...args) => {
      const list = name === 'error' ? report.errors : report.warnings
      if (list.length < 12) list.push(String(args[0]).slice(0,200))
      original.apply(console,args)
      if(name==='error') post()
    }
  }
  addEventListener('error', e => {
    report.errors.push(e.message)
    event(['error', (e.filename || '').split('/').pop().split('?')[0], e.lineno, e.colno])
    post()
  })
  addEventListener('unhandledrejection', e => {report.errors.push(String(e.reason));post()})
  document.addEventListener('visibilitychange',()=>{
    report.hidden.push([clock(), document.hidden])
    if (mode === 'play') post()
  })
  const proto = WebGL2RenderingContext.prototype
  const link = proto.linkProgram
  proto.linkProgram = function(...args) {
    report.links.push(clock())
    return link.apply(this,args)
  }
  window.AudioContext = class extends AudioContext {
    constructor(...args) {
      super(...args)
      contexts.push(this)
      this.addEventListener('statechange',()=>report.audio.push([this.state,clock()]))
    }
  }
  if (mode === 'play') {
    // Comprobar la salida de audio sin grabarla ni alterar la señal.
    const connect = AudioNode.prototype.connect
    AudioNode.prototype.connect = function(dest,...args) {
      if (dest === this.context.destination) {
        const meter = this.context.createAnalyser()
        connect.call(this,meter)
        const samples = new Float32Array(meter.fftSize)
        const check = setInterval(()=>{
          meter.getFloatTimeDomainData(samples)
          if(samples.some(v=>Math.abs(v)>0.001)){
            event('sound')
            clearInterval(check)
            post()
          }
        },25)
      }
      return connect.call(this,dest,...args)
    }
    for (const type of ['pointerlockchange','fullscreenchange','pointerlockerror','fullscreenerror']) {
      document.addEventListener(type,()=>{
        event([type,!!document.pointerLockElement,!!document.fullscreenElement])
        post()
      })
    }
    canvas.addEventListener('pointerdown',()=>{event('click');post()})
    window.addEventListener('keydown',e=>{
      if(['KeyF','KeyR','Escape'].includes(e.code) && !e.repeat){event(e.code);post()}
    })
    new MutationObserver((_,observer)=>{
      if(!document.querySelector('#status')){
        observer.disconnect()
        event('engine')
        setTimeout(()=>{report.size=[canvas.width,canvas.height];post()},2300)
      }
    }).observe(document.body,{childList:true,subtree:true})
    return
  }
  canvas.width = 1280
  canvas.height = 720
  Object.assign(canvas.style,{width:'min(100vw,177.7778vh)',height:'auto',margin:'auto'})
  let round = 0, finished = false
  function frame(){
    if (finished) return
    report.frames.push(clock())
    requestAnimationFrame(frame)
  }
  requestAnimationFrame(frame)
  function finish(reason) {
    finished = true
    report.audioState = contexts.map(c=>c.state)
    if (reason) report.errors.push(reason)
    post().then(r=>{
      document.title='T034 · '+(reason || (r.ok ? 'OK' : 'HTTP error'))
      if (!reason && r.ok && language === 'es' && location.search.includes('pair')) {
        location.hash='en'
        location.reload()
      }
    })
  }
  window.bench = {
    start:false, language,
    ready(locale){
      round++
      this.mark('ready')
      report.locale=locale
      report.size=[canvas.width,canvas.height]
      if(round===1){
        document.title='T034 · Preparando'
        post()
        const startVisible = () => {
          if (this.start) return
          if (document.hidden) setTimeout(startVisible,500)
          else this.start=true
        }
        setTimeout(startVisible,1900)
      }
    },
    mark(name){
      report.marks.push([round,name,clock()])
      if(name==='start')document.title='T034 · '+(round===4 ? '10 zombis' : round+'/3')
      if(name==='won')post()
    },
    sample(data,damage){report.drawUs=JSON.parse(data);report.damage=damage},
    fail(reason){finish(reason)},
    complete(){this.mark('reset');finish()}
  }
})()
