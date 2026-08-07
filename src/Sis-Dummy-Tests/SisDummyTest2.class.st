Class {
	#name : 'SisDummyTest2',
	#superclass : 'TestCase',
	#category : 'Sis-Dummy-Tests',
	#package : 'Sis-Dummy-Tests'
}

{ #category : 'tests' }
SisDummyTest2 >> testReversed [
	self assert: 'Smalltalk' reversed equals: 'klatllamS'
]
