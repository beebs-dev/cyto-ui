:- begin_tests(contraindications).
:- use_module(omt).

test(hvla_osteopenia):- contraindication(hvla,osteopenia).
test(hvla_osteoporosis):- contraindication(hvla,osteoporosis).

:- end_tests(contraindications).
