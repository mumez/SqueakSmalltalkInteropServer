"
I am a SisServer that is never started, so tests can exercise the class-side startup logic without opening a port.

Responsibility:
- Create my current instance without starting it.
- Keep my own current instance (class-side instance variable), separate from SisServer current.

Collaborators:
- SisSettingsTest uses me to check that image startup resets SisSettings default.
"
Class {
	#name : 'SisServerForTest',
	#superclass : 'SisServer',
	#category : 'Sis-Tests',
	#package : 'Sis-Tests'
}

{ #category : 'instance creation' }
SisServerForTest class >> createStarted [
	"Do not start: the test only checks which settings the new current server gets."
	^ self configure: self defaultSettingsCopied webServerConfig
]
