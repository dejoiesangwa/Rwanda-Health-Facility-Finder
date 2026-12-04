const provinces = [
  { name: "City of Kigali", count: 247 },
  { name: "Southern Province", count: 94 },
  { name: "Western Province", count: 84 },
  { name: "Eastern Province", count: 79 },
  { name: "Northern Province", count: 50 },
  { name: "Unassigned", count: 46 }
];

const types = [
  { name: "Hospital", count: 330, color: "#0b5c9e" },
  { name: "Pharmacy", count: 220, color: "#1d866d" },
  { name: "Clinic", count: 42, color: "#c7831b" },
  { name: "Doctor", count: 5, color: "#8258a6" },
  { name: "Laboratory", count: 2, color: "#3a94a6" },
  { name: "Dentist", count: 1, color: "#bc4a4a" }
];

const facilities = [
  { name: "Mbuga Health Centre", type: "Hospital", province: "Southern Province", district: "Nyamagabe", coords: true },
  { name: "Ruhango Health Centre", type: "Hospital", province: "Southern Province", district: "Ruhango", coords: true },
  { name: "Mubuga Health Post", type: "Hospital", province: "Northern Province", district: "Burera", coords: true },
  { name: "Pharma Best Ltd", type: "Pharmacy", province: "City of Kigali", district: "Gasabo", coords: true },
  { name: "Musasa Health Centre", type: "Hospital", province: "Western Province", district: "Rutsiro", coords: true },
  { name: "Smile", type: "Dentist", province: "Western Province", district: "Rubavu", coords: true },
  { name: "Iramiro Pharmacy", type: "Pharmacy", province: "City of Kigali", district: "Nyarugenge", coords: true },
  { name: "Nyundo Health Centre", type: "Hospital", province: "Unassigned", district: "Unassigned", coords: false }
];

const reviews = [
  { facility: "Name missing", location: "Nyabihu · Western Province", reason: "Missing name" },
  { facility: "Name missing", location: "Nyarugenge · City of Kigali", reason: "Missing name" },
  { facility: "Nyundo Health Centre", location: "Unassigned", reason: "Missing coordinates" },
  { facility: "Muyongwe Health Centre", location: "Unassigned", reason: "Missing coordinates" },
  { facility: "Karongi Hospital", location: "Unassigned", reason: "Missing coordinates" }
];

const provinceChart = document.querySelector("#province-chart");
const provinceMax = Math.max(...provinces.map((item) => item.count));
provinceChart.innerHTML = provinces.map((item) => `
  <div class="bar-row"><span>${item.name}</span><div class="bar-track"><div class="bar-fill" style="width:${(item.count / provinceMax) * 100}%"></div></div><strong>${item.count}</strong></div>
`).join("");

document.querySelector("#type-chart").innerHTML = types.map((item) => `
  <div class="type-row"><i class="type-dot" style="background:${item.color}"></i><span>${item.name}</span><strong>${item.count}</strong></div>
`).join("");

const typeFilter = document.querySelector("#type-filter");
types.forEach((item) => typeFilter.add(new Option(item.name, item.name)));
const provinceFilter = document.querySelector("#province-filter");
provinces.forEach((item) => provinceFilter.add(new Option(item.name, item.name)));

function renderFacilities() {
  const query = document.querySelector("#name-filter").value.trim().toLowerCase();
  const type = typeFilter.value;
  const province = provinceFilter.value;
  const rows = facilities.filter((facility) =>
    facility.name.toLowerCase().includes(query) &&
    (!type || facility.type === type) &&
    (!province || facility.province === province)
  );
  document.querySelector("#result-count").textContent = `Showing ${rows.length} of 8 preview records · live APEX queries all 600`;
  document.querySelector("#facility-rows").innerHTML = rows.length ? rows.map((facility) => `
    <tr><td><strong>${facility.name}</strong></td><td>${facility.type}</td><td>${facility.province}</td><td>${facility.district}</td><td class="coord ${facility.coords ? "" : "missing"}">${facility.coords ? "Available" : "Missing"}</td><td><button class="row-link" type="button" data-detail="${facility.name}">View →</button></td></tr>
  `).join("") : '<tr><td class="empty" colspan="6">No preview records match these filters.</td></tr>';
}

["name-filter", "type-filter", "province-filter"].forEach((id) => document.querySelector(`#${id}`).addEventListener("input", renderFacilities));
document.querySelector("#clear-filters").addEventListener("click", () => {
  document.querySelector("#name-filter").value = "";
  typeFilter.value = "";
  provinceFilter.value = "";
  renderFacilities();
});
renderFacilities();

document.querySelector("#review-list").innerHTML = reviews.map((review, index) => `
  <button class="review-item" type="button" data-review="${index}"><span><strong>${review.facility}</strong><small>${review.location}</small></span><span class="reason-tag">${review.reason}</span></button>
`).join("");
document.querySelector("#review-list").addEventListener("click", (event) => {
  const button = event.target.closest("[data-review]");
  if (!button) return;
  document.querySelectorAll(".review-item").forEach((item) => item.classList.remove("selected"));
  button.classList.add("selected");
  const review = reviews[Number(button.dataset.review)];
  document.querySelector("#selected-review-title").textContent = review.facility;
  document.querySelector("#selected-review-copy").textContent = `${review.reason} · ${review.location}`;
});

function showPage(pageName) {
  const validPage = document.querySelector(`[data-page="${pageName}"]`) ? pageName : "overview";
  document.querySelectorAll("[data-page]").forEach((page) => page.classList.toggle("active", page.dataset.page === validPage));
  document.querySelectorAll("[data-page-link]").forEach((link) => link.classList.toggle("active", link.dataset.pageLink === validPage));
  document.querySelector("#main-nav").classList.remove("open");
  document.querySelector(".menu-button").setAttribute("aria-expanded", "false");
  window.scrollTo({ top: 0, behavior: "smooth" });
}

window.addEventListener("hashchange", () => showPage(location.hash.slice(1)));
document.querySelectorAll("[data-go]").forEach((button) => button.addEventListener("click", () => { location.hash = button.dataset.go; }));
document.querySelector("#facility-rows").addEventListener("click", (event) => {
  const link = event.target.closest("[data-detail]");
  if (link) window.alert(`${link.dataset.detail}\n\nThe live APEX application opens Page 3 with source identifiers, location, completeness and review history.`);
});
document.querySelector(".menu-button").addEventListener("click", (event) => {
  const open = document.querySelector("#main-nav").classList.toggle("open");
  event.currentTarget.setAttribute("aria-expanded", String(open));
});
showPage(location.hash.slice(1));
