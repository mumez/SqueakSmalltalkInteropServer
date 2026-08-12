Class {
	#name : 'BaselineOfSqueakSmalltalkInteropServer',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSqueakSmalltalkInteropServer',
	#package : 'BaselineOfSqueakSmalltalkInteropServer'
}

{ #category : 'baselines' }
BaselineOfSqueakSmalltalkInteropServer >> baseline: spec [

	<baseline>
	spec for: #squeak do: [
	        spec preLoadDoIt: #preload:package:.
			spec postLoadDoIt: #postload:package:.
			spec package: 'Sis-Core'.
			spec
				package: 'Sis-Tests'
				with: [ spec requires: #( 'Sis-Core' 'Sis-DummyTests' ) ].
			spec package: 'Sis-DummyTests'.
			spec
				group: 'default' with: #( 'Core' 'Tests' );
				group: 'Core' with: #( 'Sis-Core' );
				group: 'Tests' with: #( 'Sis-Tests' 'Sis-DummyTests' ) ]
]

{ #category : 'baselines' }
BaselineOfSqueakSmalltalkInteropServer >> postload: loader package: packageSpec [

	Smalltalk globals at: #SisServer ifPresent: [:cls | cls current start]
]

{ #category : 'baselines' }
BaselineOfSqueakSmalltalkInteropServer >> preload: loader package: packageSpec [
    SystemVersion current version = 'Squeak6.0' ifTrue: [
        self loadOSProcess
    ]
]

{ #category : 'private' }
BaselineOfSqueakSmalltalkInteropServer >> loadOSProcess [

	(Smalltalk globals includesKey: #OSProcess) ifTrue: [^ self].
	Installer ss
		project: 'OSProcess';
		install: 'OSProcess'
]
