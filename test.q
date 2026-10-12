t:use`kx.test;

t.feature `testFunctions;
t.before[{myModule:: use`kx.myModule}]
t.assertTrue[{myModule.myFunction[::]};::]
t.assertTrue[{myModule.myCFunction[::]};::]

report: t.getReport[];
params:.Q.opt .z.x;
if[`junitPath in key params;
    r: t.junitReport report;
    h:hsym first `$params`junitPath;
    h 0: r;
  ]

failed: select from report where status <> `pass;
if[0<count failed;
  -1"\n\nTest failed!\n";
  0N!failed;
  exit 1;
  ];

exit 0;
