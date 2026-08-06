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
			spec postLoadDoIt: #postload:package:.
			spec package: 'Sis-Core'.
			spec
				package: 'Sis-Tests'
				with: [ spec requires: #( 'Sis-Core' 'Sis-Tests-Dummy' ) ].
			spec package: 'Sis-Tests-Dummy'.
			spec
				group: 'default' with: #( 'Core' 'Tests' );
				group: 'Core' with: #( 'Sis-Core' );
				group: 'Tests' with: #( 'Sis-Tests' 'Sis-Tests-Dummy' ) ]
]

{ #category : 'baselines' }
BaselineOfSqueakSmalltalkInteropServer >> postload: loader package: packageSpec [

	Smalltalk globals at: #SisServer ifPresent: [:cls | cls current start]
]
