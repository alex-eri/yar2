function onscreenevent(event) {
    window.parent.postMessage( {type:event.type, time: new Date()}, "*")
}

let options = {
    capture:true,
    passive:true
}

document.addEventListener("mousedown",   onscreenevent, options)
document.addEventListener("click",   onscreenevent, options )
document.addEventListener("wheel", onscreenevent, options)
document.addEventListener("scroll", onscreenevent, options)