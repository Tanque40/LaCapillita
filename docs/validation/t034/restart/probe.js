// Solo para la exportación de prueba. Se observan fuentes y nivel, sin grabar audio.
(() => {
  const log = {browser: navigator.userAgent, errors: [], events: [], sources: [], contexts: 0, outputs: 0, levels: []}
  const id = Date.now()
  const now = () => Math.round(performance.now())
  const save = () => fetch('/log/audio-' + id, {method:'POST', body:JSON.stringify(log)})
  const contexts = []
  const meters = []
  let trial = 0
  let phase = 'boot'
  let peak = 0
  let count = 0
  const mark = name => {
    log.events.push([trial, name, now()])
    phase = name
    peak = count = 0
  }
  addEventListener('error', e => log.errors.push([e.message, e.filename, e.lineno, now()]))
  addEventListener('unhandledrejection', e => log.errors.push([String(e.reason), now()]))
  window.AudioContext = class extends AudioContext {
    constructor(...args) {
      super(...args)
      contexts.push(this)
      log.contexts++
    }
  }
  const start = AudioBufferSourceNode.prototype.start
  AudioBufferSourceNode.prototype.start = function(...args) {
    const item = [trial, phase, Math.round(1000 * this.buffer.duration), now()]
    this.addEventListener('ended', () => item.push(now()), {once:true})
    start.apply(this, args)
    log.sources.push(item)
  }
  const connect = AudioNode.prototype.connect
  AudioNode.prototype.connect = function(dest, ...args) {
    const result = connect.call(this, dest, ...args)
    if (dest === this.context.destination) {
      const meter = this.context.createAnalyser()
      connect.call(this, meter)
      meters.push([meter, new Float32Array(meter.fftSize)])
      log.outputs++
    }
    return result
  }
  const timer = setInterval(() => {
    for (const [meter, data] of meters) {
      meter.getFloatTimeDomainData(data)
      for (const v of data) peak = Math.max(peak, Math.abs(v))
    }
    if (phase === 'ready' && trial === 1) return
    if (count++ % 4 === 3) {
      log.levels.push([trial, phase, now(), Math.round(peak * 100000)])
      peak = 0
    }
  }, 20)
  window.bench = {
    start: false,
    ready(n) {
      trial = n
      mark('ready')
      document.title = 'T034 · ' + (n === 1 ? 'Clic' : n)
      save()
    },
    mark,
    fail(reason) {log.failure = reason; this.complete()},
    complete() {
      clearInterval(timer)
      mark('end')
      log.states = contexts.map(c => c.state)
      save().then(() => {document.title = 'T034 · ' + (log.failure || 'Fin')})
    }
  }
  // Un gesto real desbloquea el audio sin capturar el puntero en la prueba.
  addEventListener('pointerdown', e => {
    if (trial !== 1 || window.bench.start) return
    e.stopImmediatePropagation()
    e.preventDefault()
    Promise.all(contexts.map(c => c.resume())).then(() => {
      window.bench.start = true
      mark('play')
      document.title = 'T034 · 1'
    })
  }, true)
})()
