// Saves options to localStorage.
function save_options() {
    var exceptions = document.getElementById("exceptions").value.split("\n");
    localStorage["exceptions"] = JSON.stringify(exceptions);
    localStorage["exceptionType"] = document.getElementById("exceptionType").value;
    localStorage["filterForms"] = JSON.stringify(document.getElementById("filterForms").checked);
    localStorage["rewrittenTarget"] = document.getElementById("rewrittenTarget").value;
    localStorage["enabled"] = JSON.stringify(document.getElementById("enabled").checked);

    chrome.extension.sendMessage({method: "updateOptions"});

    // Update status to let user know options were saved.
    $("#status").text("Options saved").fadeIn();
    setTimeout(function() {
	      $("#status").fadeOut();
	      $("status").text("");
    }, 2000);
}

// Restores select box state to saved value from localStorage.
function restore_options() {
    var exceptionsRaw = localStorage["exceptions"];
    var exceptionType = localStorage["exceptionType"];
    var filterForms = localStorage["filterForms"];
    var rewrittenTarget = localStorage["rewrittenTarget"];
    var enabled = localStorage["enabled"];
    
    console.log("exceptionType: " + localStorage["exceptionType"]);
    if (exceptionsRaw != null) {
	      var exceptions = JSON.parse(exceptionsRaw).join("\n");
	      document.getElementById("exceptions").value = exceptions;
    }
    if (exceptionType != null) {
	      $('#exceptionType option[value="' + exceptionType + '"]').prop('selected', true);
    }
    if (filterForms != null) {
	      document.getElementById("filterForms").checked = JSON.parse(filterForms);
    }
    if (rewrittenTarget != null) {
	      $('#rewrittenTarget option[value="' + rewrittenTarget + '"]').prop('selected', true);
    }
    if (enabled != null) {
        document.getElementById("enabled").checked = JSON.parse(enabled);
    }
}

document.addEventListener('DOMContentLoaded', restore_options);
document.querySelector('#save').addEventListener('click', save_options);
