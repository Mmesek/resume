#import "spidergraph.typ"
#import "@preview/cloudy:0.1.1"
#import "@preview/fontawesome:0.6.0": fa-icon
#import "@preview/cmarker:0.1.6"

#let primary_colour = rgb("#0281f8")
#let secondary_colour = rgb("#4b4b4b")

#let max_rating = 10

#let add_meter(rating) = {
  for i in range(1, max_rating + 1) {
    box(
      rect(
        height: 0.65em,
        width: 2pt,
        stroke: (
          y: if i <= rating { primary_colour } else { secondary_colour },
          x: if i <= rating { primary_colour } else { secondary_colour },
        ),
        fill: if i <= rating { primary_colour } else { secondary_colour },
        radius: (
          left: if i == 1 { 2em } else { 0em },
          right: if i == max_rating { 2em } else { 0em },
        ),
      ),
    )
  }
}

#let familiarity(id, name, rating) = {
  if calc.odd(id) {
    show grid: set align(right)
    grid(
      columns: 2,
      name + " ", add_meter(rating),
    )
  }
  if calc.even(id) {
    show grid: set align(left)
    grid(
      columns: 2,
      add_meter(rating) + " ", name,
    )
  }
}

#let add_list(array, columns: 2) = {
  grid(
    columns: columns,
    row-gutter: 2.5pt,
    column-gutter: 3em,
    align: end,

    ..array
      .sorted(key: v => v.proficiency, by: (l, r) => l >= r)
      .enumerate()
      .map(value => {
        if "description" in value.at(1) {
          list.item(cmarker.render(value.at(1).name) + " - " + cmarker.render(value.at(1).description))
        } else {
          familiarity(value.at(0), value.at(1).name, value.at(1).proficiency)
        }
      })
  )
}

#let inline_tag(name) = {
  box(name, stroke: gray.lighten(70%), inset: (x: 0.1pt, y: 0.01pt), outset: (x: 0.5pt, y: 2pt), radius: 40%)
}

#let add_section(name, section) = {
  if name == "Spidergraph" {
    show: set align(center)
    spidergraph.spidergraph(
      section.list.sorted(key: v => v.proficiency, by: (l, r) => l >= r).map(s => (s.name, s.proficiency / max_rating)),
      fill: blue.transparentize(50%),
      stroke: orange.transparentize(70%),
      radius: 1.3,
    )
  } else {
    [== #name #fa-icon(section.icon)]

    if section.keys().contains("list") {
      show: set list(marker: "")
      show list.item: x => box(x) + " •" + [\ ]
      add_list(section.list, columns: section.at("columns", default: 2))
    } else if section.keys().contains("cloud") {
      show text: set text(size: 8pt)
      for item in section.cloud { [#inline_tag(item) ] }
      show: set align(center)
      //cloudy.cloud(
      //  section
      //    .cloud
      //    .enumerate()
      //    .map(((x, item)) => {
      //      inline_tag(text(item, size: 0.7em + x * 0.1pt))
      //    }),
      //  height: 5em,
      //  width: 10em,
      //)
    }
  }
}

#let links(urls) = {
  show: set text(8pt)
  [Links: ]
  for service in urls {
    if service.display != none {
      link(service.url, service.display) + " "
    } else {
      link(service.url, fa-icon(service.fa_icon)) + " "
    }
  }
}

#let sidebar(sections) = {
  show: set align(right)
  show: set text(10pt)
  for (section) in sections {
    add_section(section.name, section)
  }
}
