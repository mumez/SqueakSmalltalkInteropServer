Class {
	#name : 'SisTestUrl',
	#superclass : 'Object',
	#instVars : [
		'path',
		'queryPairs'
	],
	#category : 'Sis-Tests',
	#package : 'Sis-Tests'
}

{ #category : 'instance creation' }
SisTestUrl class >> path: aString [
	^ self new setPath: aString
]

{ #category : 'initialization' }
SisTestUrl >> setPath: aString [
	path := aString.
	queryPairs := OrderedCollection new
]

{ #category : 'building' }
SisTestUrl >> / aSegment [
	^ SisTestUrl path: path , '/' , aSegment asString
]

{ #category : 'building' }
SisTestUrl >> queryAt: aKey put: aValue [
	queryPairs add: aKey asString , '=' , aValue asString encodeForHTTP.
	^ aValue
]

{ #category : 'converting' }
SisTestUrl >> asString [
	queryPairs isEmpty ifTrue: [ ^ path ].
	^ path , '?' , (String streamContents: [ :s |
		queryPairs do: [ :pair | s nextPutAll: pair ] separatedBy: [ s nextPut: $& ] ])
]
