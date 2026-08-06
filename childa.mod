COMMENT
iterator for traversing all the daughters of the currently accessed section

section subtree_traverse("statement")

executes statement for every daughter of section.
Just before the statement is executed the currently accessed section is set.

ENDCOMMENT

NEURON {
        SUFFIX nothing
}

VERBATIM
/* NEURON >= 9: Section is incomplete in MOD translation units; use accessors.
   NEURON < 9: full Section definition is available (section.h). */
#if NRN_VERSION_GTEQ(9, 0, 0)
#define SEC_CHILD(s)   _nrn_mechanism_get_child(s)
#define SEC_SIBLING(s) _nrn_mechanism_get_sibling(s)
#else
#define SEC_CHILD(s)   ((s)->child)
#define SEC_SIBLING(s) ((s)->sibling)
#endif

static void subtree(Section* sec, Symbol* sym) {
        Section* child;

        for (child = SEC_CHILD(sec); child; child = SEC_SIBLING(child)) {
       nrn_pushsec(child);       /* move these three (sec becomes child) */
        hoc_run_stmt(sym);      /* into the loop to do only the first level */
        nrn_popsec(); 

        }
}
ENDVERBATIM

PROCEDURE subtree_traverse() {
  VERBATIM
  {
        /* Do not redeclare chk_access / hoc_parse_stmt here: in C++ (NEURON 9+)
           a local Symbol* hoc_parse_stmt(); is a zero-arg overload that hides the real API. */
        Symlist* symlist = (Symlist*)0;
        subtree(chk_access(), hoc_parse_stmt(gargstr(1), &symlist));
        /* if following not executed (ie hoc error in statement),
           some memory will leak */
        hoc_free_list(&symlist);
  }
  ENDVERBATIM
}
