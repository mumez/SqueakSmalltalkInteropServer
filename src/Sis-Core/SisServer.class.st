Class {
	#name : 'SisServer',
	#superclass : 'WebServer',
	#instVars : [
		'webServerConfig',
		'settings'
	],
	#classInstVars : [
		'current'
	],
	#category : 'Sis-Core',
	#package : 'Sis-Core'
}

{ #category : 'instance creation' }
SisServer class >> configure:  webServerConfigDict [
	| inst |
	inst := self new.
	inst webServerConfig: webServerConfigDict.
	^ inst
]

{ #category : 'instance creation' }
SisServer class >> createStarted [
	| inst |
	inst := self configure: self defaultSettingsCopied webServerConfig.
	inst start.
	^ inst
]

{ #category : 'accessing' }
SisServer class >> current [

	^ current ifNil: [ current :=  self createStarted]
]

{ #category : 'accessing' }
SisServer class >> current: anObject [

	current := anObject
]

{ #category : 'defaults' }
SisServer class >> defaultSettingsCopied [

	^ SisSettings defaultCopied
]

{ #category : 'class initialization' }
SisServer class >> initialize [
    Smalltalk addToStartUpList: self.
]

{ #category : 'resetting' }
SisServer class >> restart [
	self current stop.
	self current: nil.
	self current
]

{ #category : 'system startup' }
SisServer class >> startUp: isImageStarting [

	isImageStarting ifFalse: [ ^ self ].

	"Settings set explicitly in the previous session must not survive an image save."
	SisSettings resetDefault.
	current ifNotNil: [ current stop ].
	current := nil.

	self current
]

{ #category : 'services' }
SisServer >> POST: association [
	^ self addService: association key action: association value methods: #('POST')
]

{ #category : 'services' }
SisServer >> GET: association [
    ^ self addService: association key action: association value methods: #('GET')
]

{ #category : 'initialization' }
SisServer >> setupHandlers [
    self
		  POST: '/eval' -> [ :req | self handleEval: req ];
		  POST: '/apply-settings' -> [ :req | self handleApplySettings: req ];
		  GET: '/get-settings' -> [ :req | self handleGetSettings: req ];
		  GET: '/list-packages' -> [ :req | self handleListPackages: req ];
		  GET: '/list-classes' -> [ :req | self handleListClasses: req ];
		  GET: '/list-extended-classes'
			  -> [ :req | self handleListExtendedClasses: req ];
		  GET: '/list-methods' -> [ :req | self handleListMethods: req ];
		  GET:
			  '/get-class-source' -> [ :req | self handleGetClassSource: req ];
		  GET:
			  '/get-method-source'
			  -> [ :req | self handleGetMethodSource: req ];
		  GET:
			  '/get-class-comment'
			  -> [ :req | self handleGetClassComment: req ];
		  GET:
			  '/search-classes-like'
			  -> [ :req | self handleSearchClassesLike: req ];
		  GET:
			  '/search-traits-like'
			  -> [ :req | self handleSearchTraitsLike: req ];
		  GET:
			  '/search-methods-like'
			  -> [ :req | self handleSearchMethodsLike: req ];
		  GET:
			  '/search-references'
			  -> [ :req | self handleSearchReferences: req ];
		  GET: '/search-implementors'
			  -> [ :req | self handleSearchImplementors: req ];
		  GET: '/search-references-to-class'
			  -> [ :req | self handleSearchReferencesToClass: req ];
		  GET: '/export-package' -> [ :req | self handleExportPackage: req ];
		  GET: '/import-package' -> [ :req | self handleImportPackage: req ];
		  GET:
			  '/run-package-test' -> [ :req | self handleRunPackageTest: req ];
		  GET: '/run-class-test' -> [ :req | self handleRunClassTest: req ];
		  GET:
			  '/install-project' -> [ :req | self handleInstallProject: req ];
		  GET: '/read-screen' -> [ :req | self handleReadScreen: req ].
]

{ #category : 'private - ui extraction' }
SisServer >> buildSummaryFor: targetType structure: structure [
	"Generate human-readable summary"
	targetType = 'spec' ifTrue: [
		| presenters |
		presenters := structure at: #presenters ifAbsent: [ #() ].
		^ presenters size asString, ' Spec presenter(s)' ].

	targetType = 'roassal' ifTrue: [
		| canvases |
		canvases := structure at: #canvases ifAbsent: [ #() ].
		^ canvases size asString, ' Roassal canvas(es)' ].

	^ 'World with ', self currentWorld submorphs size asString, ' top-level morphs'
]

{ #category : 'private - ui extraction' }
SisServer >> extractMorphData: morph [
	"Extract properties of a single morph"
	| info bounds color |
	info := Dictionary new.
	info at: #class put: morph class name.

	"Geometry"
	bounds := morph bounds.
	info at: #bounds put: (Dictionary new
		at: #x put: bounds left;
		at: #y put: bounds top;
		at: #width put: bounds width;
		at: #height put: bounds height;
		yourself).

	"Visual properties"
	info at: #visible put: morph visible.
	(morph respondsTo: #color) ifTrue: [
		color := morph color.
		info at: #backgroundColor put: color asString ].

	"Structure"
	info at: #submorphCount put: morph submorphs size.
	(morph respondsTo: #owner) ifTrue: [
		info at: #owner put: (morph owner ifNotNil: [ morph owner class name ]) ].

	"Content if it has text"
	(morph respondsTo: #text) ifTrue: [
		info at: #text put: morph text asString ].

	^ info
]

{ #category : 'private - ui extraction' }
SisServer >> extractRoassalStructure [
	^ Dictionary new
		at: #canvases put: #();
		at: #canvasCount put: 0;
		at: #suggestion put: 'Roassal is not supported in Squeak';
		yourself
]

{ #category : 'private - ui extraction' }
SisServer >> extractSpecStructure [
	^ Dictionary new
		at: #presenters put: #();
		at: #windowCount put: 0;
		at: #suggestion put: 'Spec UI is not supported in Squeak';
		yourself
]

{ #category : 'private - ui extraction' }
SisServer >> extractWindowInfo: aWindow [
	"Extract properties of a Spec window presenter"
	| info hasMenu hasToolbar hasStatusBar |
	info := Dictionary new.

	"Window properties"
	info at: #title put: (aWindow title ifNil: [ 'Untitled' ]).
	info at: #class put: aWindow class name.

	"Geometry"
	(aWindow respondsTo: #initialExtent) ifTrue: [
		info at: #extent put: (aWindow initialExtent ifNotNil: [ aWindow initialExtent asString ]) ].
	(aWindow respondsTo: #initialPosition) ifTrue: [
		info at: #position put: (aWindow initialPosition ifNotNil: [ aWindow initialPosition asString ]) ].

	"Window state"
	(aWindow respondsTo: #isMaximized) ifTrue: [ info at: #isMaximized put: aWindow isMaximized ].
	(aWindow respondsTo: #isMinimized) ifTrue: [ info at: #isMinimized put: aWindow isMinimized ].
	(aWindow respondsTo: #isResizable) ifTrue: [ info at: #isResizable put: aWindow isResizable ].

	"Decorations"
	hasMenu := (aWindow respondsTo: #hasMenu) and: [ aWindow hasMenu ].
	hasToolbar := (aWindow respondsTo: #hasToolbar) and: [ aWindow hasToolbar ].
	hasStatusBar := (aWindow respondsTo: #hasStatusBar) and: [ aWindow hasStatusBar ].

	info at: #hasMenu put: hasMenu.
	info at: #hasToolbar put: hasToolbar.
	info at: #hasStatusBar put: hasStatusBar.

	"Presenter hierarchy"
	(aWindow respondsTo: #presenter) ifTrue: [
		info at: #presenter put: (self extractPresenterInfo: aWindow presenter depth: 3)
	].

	^ info
]

{ #category : 'private - ui extraction' }
SisServer >> extractWorldStructure [
	"Extract morphs from World with comprehensive properties"
	| morphs morphList |
	morphs := self currentWorld submorphs first: (self currentWorld submorphs size min: 10).
	morphList := morphs collect: [ :morph | self extractMorphData: morph ].
	^ Dictionary new
		at: #totalMorphs put: self currentWorld submorphs size;
		at: #displayedMorphCount put: morphs size;
		at: #morphs put: morphList;
		yourself
]

{ #category : 'handling' }
SisServer >> handleApplySettings: request [
	^ self returnResultDo: [
			  | requestJson newSettings |
			  requestJson := Json readFrom: request content readStream.
			  newSettings := requestJson at: #settings.
			  newSettings keysAndValuesDo: [ :key :value | | settingsKey |
			  	settingsKey := self asCamelCaseUncapitalized: key.
				self settings at: settingsKey asSymbol put: value ].
			  'Settings applied successfully' ] for: request
]

{ #category : 'handling' }
SisServer >> handleEval: request [

	^ self returnResultDo: [
	        | code requestJson result |
			requestJson := Json readFrom: request content readStream.
			code := requestJson at: #code.
			Compiler evaluate: code ] for: request
]

{ #category : 'handling' }
SisServer >> handleExportPackage: request [

    ^ self returnResultDo: [
			  | packageName outputPath snapshot outputPathRef writer |
			  packageName := request getFields at: #package_name.
			  outputPath := request getFields at: #path.
			  snapshot := (MCPackage named: packageName) snapshot.
			  outputPathRef := outputPath asFileReference.
			  writer := TonelWriter on: outputPathRef ensureCreateDirectory.
			  writer writeSnapshot: snapshot.
			  packageName , ' exported to: ' , outputPathRef fullName ] for: request
]

{ #category : 'handling' }
SisServer >> handleGetClassComment: request [
	^ self returnResultDo: [
		  | className class |
		  className := request getFields at: #class_name.
		  class := Smalltalk globals at: className asSymbol.
		  class comment ] for: request
]

{ #category : 'handling' }
SisServer >> handleGetClassSource: request [
	^ self returnResultDo: [
			  | className targetClass |
			  className := request getFields at: #class_name.
			  targetClass := Smalltalk globals at: className asSymbol.
			  TonelWriter sourceCodeOf: targetClass ] for: request
]

{ #category : 'handling' }
SisServer >> handleGetMethodSource: request [

	^ self returnResultDo: [
			  | tokens isClassMethod isClassSide className methodName targetClass |
			  tokens := (request getFields at: #class_name) findTokens: ' '.
			  isClassMethod := request getFields at: #is_class_method ifAbsent: ['false'].
			  isClassSide := tokens size = 2 or: [isClassMethod withBlanksTrimmed asLowercase = 'true'].
			  className := tokens first.
			  methodName := request getFields at: #method_name.
			  targetClass := Smalltalk globals at: className asSymbol.
			  isClassSide ifTrue: [ targetClass := targetClass class ].
			  targetClass sourceCodeAt: methodName asSymbol ] for: request
]

{ #category : 'handling' }
SisServer >> handleGetSettings: request [
	^ self returnResultDo: [ self settings asDictionary ] for: request
]

{ #category : 'handling' }
SisServer >> handleImportPackage: request [

	^ self returnResultDo: [
			  | packageName sourcePath reader sourcePathRef |
			  packageName := request getFields at: #package_name.
			  sourcePath := request getFields at: #path.
			  sourcePathRef := sourcePath asFileReference.
			  reader := TonelReader on: sourcePathRef fileName: packageName.
			  reader loadPackage.
			  reader snapshot updatePackage: reader package.
			  packageName , ' imported from: '
			  , sourcePathRef fullName ] for: request
]

{ #category : 'handling' }
SisServer >> handleInstallProject: request [

	^ self returnResultDo: [
			  | projectName repositoryUrl loadGroups loadOptions forceParam force metacello registration |
			  projectName := request getFields at: #project_name.
			  repositoryUrl := request getFields at: #repository_url.
			  loadGroups := request getFields at: #load_groups ifAbsent: [ '' ].
			  loadOptions := (loadGroups findTokens: ',') collect: #withBlanksTrimmed.
			  forceParam := request getFields at: #force ifAbsent: [ 'false' ].
			  force := forceParam asString asLowercase = 'true'.
			  [
				  metacello := Metacello new
					  baseline: projectName;
					  repository: repositoryUrl.
				  force ifTrue: [
					  metacello
						  onConflict: [ :e | e useIncoming ];
						  onUpgrade: [ :e | e useIncoming ];
						  ignoreImage ].
				  registration := metacello load: loadOptions.
				  'Installed: ' , registration printString
			  ] on: Warning do: [ :ex |
				  "e.g. loading over a package with unsaved changes (MCVersionLoader >> checkForModifications).
				  Squeak has no narrower class (like Pharo's MCMergeOrLoadWarning), so force=true resumes every Warning raised during the load."
				  force
					  ifTrue: [ ex resume ]
					  ifFalse: [ Error signal: ex description ] ] ] for: request
]

{ #category : 'handling' }
SisServer >> handleListClasses: request [
    ^ self
		returnResultDo: [| packageName |
			packageName := request getFields at: #'package_name'.
			((SystemNavigation default packageInfoFor: packageName) classes collect: #name) sorted]
		for: request
]

{ #category : 'handling' }
SisServer >> handleListExtendedClasses: request [
        ^ self returnResultDo: [
			  | packageName |
			  packageName := request getFields at: #package_name.
			  ((SystemNavigation default allExtensionClassesOfPackage: packageName) collect: #name) sorted] for: request
]

{ #category : 'handling' }
SisServer >> handleListMethods: request [
    ^ self
		returnResultDo: [| packageName pkgInfo methodNames methodRefStrings |
			packageName := request getFields at: #'package_name'.
			pkgInfo := SystemNavigation default packageInfoFor: packageName.
			methodNames := pkgInfo methods collect: #asString.
			methodRefStrings := methodNames collect: [:each | (each findString: ' class ') > 0
								ifTrue: [each copyReplaceAll: ' class ' with: ' class>>#']
								ifFalse: [each copyReplaceAll: ' ' with: '>>#']].
			methodRefStrings sorted]
		for: request
]

{ #category : 'handling' }
SisServer >> handleListPackages: request [
	^ self returnResultDo: [
		  Smalltalk organization categories sorted ] for: request
]

{ #category : 'handling' }
SisServer >> handleReadScreen: request [
	^ self returnResultDo: [
		| targetType captureScreenshotParam captureScreenshot form filename timestamp structure response tempDir |
		targetType := request getFields at: #target_type ifAbsent: [ 'world' ].
		captureScreenshotParam := request getFields at: #capture_screenshot ifAbsent: [ 'true' ].
		captureScreenshot := captureScreenshotParam asLowercase = 'true'.

		"Capture screenshot if requested"
		filename := nil.
		captureScreenshot ifTrue: [
			timestamp := DateAndTime now asString copyReplaceAll: ':' with: '-'.
			tempDir := self settings screenshotDirectory.
			filename := (tempDir / ('squeak-ui-', timestamp, '.png')) fullName.
			form := self currentWorld imageForm.
			PNGReadWriter putForm: form onFileNamed: filename
		].

		"Extract structure based on target type"
		structure := targetType = 'spec'
			ifTrue: [ self extractSpecStructure ]
			ifFalse: [ targetType = 'roassal'
				ifTrue: [ self extractRoassalStructure ]
				ifFalse: [ self extractWorldStructure ] ].

		response := Dictionary new.
		filename ifNotNil: [ response at: #screenshot put: filename ].
		response at: #target_type put: targetType.
		response at: #structure put: structure.
		response at: #summary put: (self buildSummaryFor: targetType structure: structure).
		response
	] for: request
]

{ #category : 'handling' }
SisServer >> handleRunClassTest: request [

	^ self returnResultDo: [
			  | className testClass suite |
			  className := request getFields at: #class_name.
			  testClass := Smalltalk globals at: className asSymbol.
			  suite := testClass suite.
			  self testResultStringFrom: suite run ] for: request
]

{ #category : 'handling' }
SisServer >> handleRunPackageTest: request [
    ^ self
		returnResultDo: [| packageName runner index |
			packageName := request getFields at: #'package_name'.
			runner := TestRunner new.
			index := runner categoryList indexOf: packageName.
			runner categoryAt: index put: true.
			runner selectAllClasses.
			self testResultStringFrom: runner suiteAll run]
		for: request
]

{ #category : 'handling' }
SisServer >> handleSearchClassesLike: request [
    ^ self
		returnResultDo: [| query results |
			query := request getFields at: #'class_name_query'.
			results := OrderedCollection new.
			Smalltalk
				allClassesDo: [:class | (class name includesSubstring: query caseSensitive: false)
						ifTrue: [results add: class name]].
			results]
		for: request
]

{ #category : 'handling' }
SisServer >> handleSearchImplementors: request [

    ^ self returnResultDo: [
			  | selector nav results |
			  selector := request getFields at: #method_name.
			  nav := SystemNavigation default.
			  results := OrderedCollection new.

			  (nav allImplementorsOf: selector asSymbol) do: [ :method |
					  results add: ({
						  ('class' -> method actualClass name).
						  ('method' -> method selector).
						  ('package' -> method packageInfo name) } as: Dictionary) ].

			  results asArray ] for: request
]

{ #category : 'handling' }
SisServer >> handleSearchMethodsLike: request [

    ^ self
		returnResultDo: [| query results |
			query := request getFields at: #'method_name_query'.
			results := Set new.
			SystemNavigation default
				allSelectorsAndMethodsDo: [:behavior :selector :method | (selector includesSubstring: query caseSensitive: false)
						ifTrue: [results add: selector]].
			results asArray sorted]
		for: request
]

{ #category : 'handling' }
SisServer >> handleSearchReferences: request [

    ^ self returnResultDo: [
			  | symbol nav |
			  symbol := request getFields at: #program_symbol.
			  nav := SystemNavigation default.
			  (nav allCallsOn: symbol asSymbol) collect: [ :method |
					  {
						  ('class' -> method actualClass name).
						  ('method' -> method selector).
						  ('package' -> method packageInfo name) } as: Dictionary ] ] for: request
]

{ #category : 'handling' }
SisServer >> handleSearchReferencesToClass: request [

    ^ self returnResultDo: [
			  | className nav targetClass |
			  className := request getFields at: #class_name.
			  nav := SystemNavigation default.
			  targetClass := Smalltalk globals at: className asSymbol.
			  (nav allCallsOnClass: targetClass) collect: [ :method |
					  {
						  ('class' -> method actualClass name).
						  ('method' -> method selector).
						  ('package' -> method packageInfo name) } as: Dictionary ] ] for: request
]

{ #category : 'handling' }
SisServer >> handleSearchTraitsLike: request [

    ^ self
		returnResultDo: [| query results |
			query := request getFields at: #'trait_name_query'.
			results := OrderedCollection new.
			Smalltalk globals
				allTraitsDo: [:each | (each name includesSubstring: query caseSensitive: false)
						ifTrue: [results add: each]].
			results asArray sorted]
		for: request
]

{ #category : 'handling-error' }
SisServer >> onJsonMappingNotFound: webRequest for: serializingObject [
	| errorInfo unmappedClass resultDict isEval |
	unmappedClass := serializingObject class.
	errorInfo := {'description' -> ('JSON mapping not found for: {1}' format: {unmappedClass})} as: Dictionary.
	resultDict := {'error' -> errorInfo. 'success' -> false} as: Dictionary.
	isEval := webRequest url = '/eval'.
	isEval ifTrue: [
        resultDict at: 'success' put: true.
        errorInfo at: 'description' put: ('Result is a {1} instance which cannot be serialized as JSON' format: {unmappedClass}).
        errorInfo at: 'suggestion' put: ('Modify the expression to return a serializable value. For a human-readable result, append `printString` (e.g., `(<your expression>) printString`)')
	].
	^ Json render: resultDict
]

{ #category : 'printing' }
SisServer >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self statusString;
		nextPut: $)
]

{ #category : 'private' }
SisServer >> receiverErrorInfoFrom: receiverObject [
	| receiverErrorInfo values |
	receiverErrorInfo := Dictionary new.
	receiverErrorInfo at: 'self' put: receiverObject asString.
	receiverErrorInfo at: 'class' put: receiverObject className.
	values := Dictionary new.
	receiverObject class allInstVarNames do: [ :nm | values at: nm put: (receiverObject instVarNamed: nm ) asString].
	receiverErrorInfo at: 'variables' put: values.
	^ receiverErrorInfo
]

{ #category : 'private' }
SisServer >> returnError: anError into: resultDict for: webRequest [
	| errorInfo signalerContext |
	errorInfo := Dictionary new.
	errorInfo at: 'description' put: anError description.
	signalerContext := anError signalerContext.
	errorInfo
		at: 'stack_trace'
		put: (String
				streamContents: [:strm | (signalerContext stackOfSize: self stackSize)
						do: [:item | strm print: item;cr]]).
	errorInfo
		at: 'receiver'
		put: (self receiverErrorInfoFrom: signalerContext receiver).
	resultDict at: 'error' put: errorInfo.
	self returnJson: (Json render: resultDict) for: webRequest
]

{ #category : 'private' }
SisServer >> returnResultDo: aBlock for: webRequest[
    | resultDict blockValue jsonString |
	resultDict := { ('success' -> false) } as: Dictionary.
	blockValue := nil.
	[ resultDict at: 'result' put: (blockValue := aBlock value) ]
		on: Error
		do: [ :ex | ^ self returnError: ex into: resultDict for: webRequest ].
	resultDict at: 'success' put: true.
	jsonString := [Json render: resultDict] on: MessageNotUnderstood do: [:ex |
		self onJsonMappingNotFound: webRequest for: blockValue
	].
	self returnJson: jsonString for: webRequest
]

{ #category : 'private' }
SisServer >> returnJson: jsonString for: webRequest [
	webRequest send200Response: jsonString contentType: 'application/json'
]

{ #category : 'accessing' }
SisServer >> settings [

	^ settings ifNil: [ settings := self class defaultSettingsCopied ]
]

{ #category : 'accessing' }
SisServer >> settings: anObject [

	settings := anObject
]

{ #category : 'accessing - settings' }
SisServer >> settingsAt: key [
	^ self settings at: key
]

{ #category : 'accessing - settings' }
SisServer >> stackSize [
	^ self settings stackSize
]

{ #category : 'actions' }
SisServer >> start [
    self isRunning ifTrue: [ ^ self ].
    self setupHandlers.
    self webServerConfig at: #port ifPresent: [:p | self listenOn: p asInteger ].
]

{ #category : 'printing' }
SisServer >> statusString [
	"isRunning is deliberately inherited from WebServer (^ self isStopped not): it has no side effects, unlike the Pharo version, which must override it to avoid creating teapot lazily."
	^ 'isRunning={1}, settings={2}' format: {
			  self isRunning printString.
			  self settings asDictionary associations printString }
]

{ #category : 'actions' }
SisServer >> stop [
	self destroy
]

{ #category : 'accessing' }
SisServer >> webServerConfig [
	^ webServerConfig
]

{ #category : 'accessing' }
SisServer >> webServerConfig: anObject [
	webServerConfig := anObject
]

{ #category : 'private' }
SisServer >> testResultStringFrom: aTestResult [
	^ String streamContents: [ :str |
	    str
			nextPutAll: aTestResult runCount printString; nextPutAll: ' ran, ';
			nextPutAll: aTestResult passedCount printString; nextPutAll: ' passed, '.
		str cr; nextPutAll: '--details--'.
		str cr; nextPutAll: ('failures: ', aTestResult failures asArray asString).
		str cr; nextPutAll: ('errors: ', aTestResult errors asArray asString).
    ].
]

{ #category : 'private' }
SisServer >> asCamelCase: aString [
	^ (aString copyReplaceAll: '_' with: ' ') asCamelCase
]

{ #category : 'private' }
SisServer >> asCamelCaseUncapitalized: aString [
    | str |
    str := self asCamelCase: aString.
    str at: 1 put: (str at: 1) asLowercase.
    ^ str
]
