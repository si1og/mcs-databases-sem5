#import "@local/poly-report:0.1.1": *

#show: report

#set page(numbering: none)
#include "pages/title.typ"
#set page(numbering: "1")
#counter(page).update(1)
#include "pages/abstract.typ"
#include "pages/toc.typ"
#include "pages/introduction.typ"
#include "pages/task.typ"
#include "sections/implementation/implementation.typ"
#set page(numbering: "1")
#include "pages/conclusion.typ"
#include "pages/references.typ"
#include "pages/appendix.typ"
