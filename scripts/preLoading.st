"Install squeak-tonel so the Tonel-format baseline can be loaded and parsed."
Installer ensureRecentMetacello.
(Smalltalk classNamed: #Metacello) new
    baseline: 'Tonel';
    repository: 'github://squeak-smalltalk/squeak-tonel:squeak';
    load.
