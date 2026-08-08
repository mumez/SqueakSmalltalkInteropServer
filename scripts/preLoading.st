"Install squeak-tonel so the Tonel-format baseline can be loaded and parsed.
OSProcess is installed separately by the baseline's preload:package: hook."
Installer ensureRecentMetacello.
(Smalltalk classNamed: #Metacello) new
    baseline: 'Tonel';
    repository: 'github://squeak-smalltalk/squeak-tonel:squeak';
    load.
