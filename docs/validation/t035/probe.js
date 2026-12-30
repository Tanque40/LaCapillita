// Medir los intervalos entre callbacks reales, incluyendo las esperas de WebGL.
const clock = () => performance.now()
const canvas = document.querySelector('canvas')
canvas.width = 1280
canvas.height = 720
Object.assign(canvas.style, {width:'min(100vw,177.7778vh)', height:'auto', margin:'auto'})
const report = {ua:navigator.userAgent, frames:[], marks:[], links:[], errors:[], hidden:[]}
const post = (path, data) => fetch(path, {method:'POST',body:data})
const log = console.error
console.error = (...args) => {report.errors.push(String(args[0]).slice(0,180));log(...args)}
document.addEventListener('visibilitychange',()=>report.hidden.push([clock(),document.hidden]))
const proto = WebGL2RenderingContext.prototype
const link = proto.linkProgram
proto.linkProgram = function(...args){
  report.links.push(clock())
  return link.apply(this,args)
}
let round = 0
const media = location.search.includes('video')
let rec
function frame(){
  report.frames.push(clock())
  requestAnimationFrame(frame)
}
requestAnimationFrame(frame)
window.bench = {
  start:false,
  ready(){
    round++
    this.mark('ready')
    report.size=[canvas.width,canvas.height]
    if(round===1){
      document.title='T035 · Enter'
      window.addEventListener('keydown',()=>{
        if(media){
          const parts=[]
          rec=new MediaRecorder(canvas.captureStream(30),{mimeType:'video/mp4',videoBitsPerSecond:7200000})
          rec.ondataavailable=e=>parts.push(e.data)
          rec.onstop=()=>post('video',new Blob(parts)).then(()=>document.title='T035 · MP4')
          rec.start()
        }
        this.start=true
      },{once:true})
    }
  },
  mark(name){
    report.marks.push([round,name,clock()])
    if(name==='start')document.title='T035 · '+round+'/3'
  },
  fail(name){document.title='Error · '+name; report.errors.push(name);post('error',JSON.stringify(report))},
  done(){
    if(media){rec.stop();return false}
    post('run'+round,JSON.stringify(report)).then(()=>{if(round===3) document.title='T035 · OK'})
    return round<3
  }
}
