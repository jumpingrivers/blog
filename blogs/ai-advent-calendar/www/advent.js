// Inside an iframe, such as the one in our blog post, hide the
// footer: the page around the calendar already says it all
if (window.self !== window.top) {
  document.documentElement.classList.add("embedded");
}

// Mark a door as opened without redrawing it,
// so keyboard focus stays where it is
Shiny.addCustomMessageHandler("door-opened", function(day) {
  var door = document.getElementById("door_" + day);
  door.dataset.label = door.getAttribute("aria-label");
  door.classList.add("opened");
  var label = day + " December (opened)";
  door.setAttribute("aria-label", label);
});

// A second click swings the door shut again
Shiny.addCustomMessageHandler("door-closed", function(day) {
  var door = document.getElementById("door_" + day);
  door.classList.remove("opened");
  door.setAttribute("aria-label", door.dataset.label);
});

// On a phone the tip sits below the calendar,
// so bring it into view after a door is pressed
$(document).on("shiny:value", function(event) {
  if (event.name === "tip" && window.innerWidth <= 960) {
    var card = document.querySelector(".tip-card");
    card.scrollIntoView({ block: "start" });
  }
});
