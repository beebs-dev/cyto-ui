:- module(omt, [indication/2, contraindication/2]).

% If they have osteoporosis, they definitely have osteopenia.
osteopenia:- osteoporosis.

% We can use HVLA for posterior tibial head.
indication(hvla,posteriorTibialHead).

% We can't use HVLA if the patient has osteopenia.
contraindication(hvla,osteopenia).
