export const state = () => ({
    devices:[],
    hascash: false,
    hasbank: false,
    hasqr: false,
    haschange: false,
    hasorderprinter: false,
    hasfiscal: false,
})

export const mutations = {

    set(store, devices) {
        store.devices = devices
        store.hasbank = devices.find( e => e.type == "acquiring")
        store.printer = devices.find( e => e.type == "printer")
        store.hasfiscal = devices.find( e => e.type == "fiscal") 
        store.hascash = devices.find( e => e.type == "cash") 
    }

}