// El mismo observador pasivo se ejecuta también en la página de control.
(() => {
  const cases = ['blank', 'audio', 'engine', 'play', 'meter', 'play', 'blank']
  const step = Number(location.search.slice(1))
  const name = cases[step]
  const log = {step, name, errors: [], events: []}
  const mark = value => log.events.push([value, Math.round(performance.now())])
  addEventListener('error', e => {
    log.errors.push([e.message, e.filename?.split('/').pop(), e.lineno, e.colno])
    mark('error')
  })
  addEventListener('unhandledrejection', e => {
    log.errors.push([String(e.reason)])
    mark('rejection')
  })
  addEventListener('load', () => {
    mark('load')
    document.title = 'T034 · ' + name
    if (name === 'audio') {
      const ctx = new AudioContext()
      ctx.onstatechange = () => mark(ctx.state)
      ctx.audioWorklet.addModule('index.audio.position.worklet.js').then(() => mark('worklet'))
    }
    const check = () => {
      if (document.getElementById('status') && performance.now() < 30000) {
        setTimeout(check, 100)
        return
      }
      mark('ready')
      setTimeout(async () => {
        await fetch('/log/start-' + step, {method:'POST', body:JSON.stringify(log)})
        if (step + 1 < cases.length) location.replace('?' + (step + 1))
        else document.title = 'T034 · OK'
      }, 3800)
    }
    check()
  })
})()
