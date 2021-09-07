// _blank and other synonyms I've found.
var badTargets = ["_blank", "__blank", "blank", "_new", "new", "_newtab", "newtab", "_hplink"];

// Some websites use javascript to direct rel=external to new sites. These are the synonyms I've
// found.
var badRels = ["external", "ext", "e"];

var filterForms = true;
var newTarget = "main-frame";

function rewriteTarget(node) {
        if (!filterForms && (node.tagName == "FORM")) {
            return;
        }
        if (badTargets.indexOf(node.getAttribute("target")) != -1) {
            node.setAttribute("target", newTarget);
        }
        if (badRels.indexOf(node.getAttribute("rel")) != -1) {
            node.setAttribute("rel", "");
            node.setAttribute("target", newTarget);
        }
}

const config = { childList: true, subtree: true };
const callback = function(mutationsList, observer) {
    // Use traditional 'for loops' for IE 11
    for(const mutation of mutationsList) {
        if (mutation.type === 'childList') {
            if (mutation.target.tagName == "A") rewriteTarget(mutation.target);
            if (mutation.target.tagName == "FORM") rewriteTarget(mutation.target);
        }
    }
};

const observer = new MutationObserver(callback);

observer.observe(document, config);