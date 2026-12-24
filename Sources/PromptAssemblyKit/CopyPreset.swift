import Foundation

// MARK: - Enums

/// Built-in option labels (stable IDs for migration & referencing)
public enum CopyPresetKind: String, Codable, CaseIterable, Sendable {
    case standard      // Standard default preset
    case plan          // Architect planning copy
    case manual        // Manual current behavior
    case editXML       // XML diff copy
    case proEdit       // Legacy raw value for delegated architect apply (parallel)
    case diffFollowUp  // Git-selected only; no files/prompts/tree
    case codeReview    // Review w/ git diff
    case mcpAgent      // MCP Claude Code + codemap compression
    case mcpPair       // MCP Pair Program
    case mcpPlan       // MCP Pair Plan
    case mcpBuilder    // MCP Builder: context_builder-driven implementation
}

/// How to include git diff in the copy
///
/// Raw values are persisted.
///
/// - Important: When assigning to an optional field such as
///   ``CopyPreset/gitInclusion``, spell the case `GitInclusion.none`. A bare
///   `.none` means `Optional.none`, so the field inherits instead of turning
///   the diff off. ``FileTreeOption`` and ``CodeMapUsage`` have the same
///   pitfall.
public enum GitInclusion: String, Codable, CaseIterable, Sendable {
    /// Leave the diff out. This is an explicit choice, unlike a `nil` field.
    case none
    /// Include the diff for the caller's selected files only.
    case selected
    /// Include the whole diff, whatever is selected.
    case complete
}

// MARK: - Copy Preset Model

/// Copy preset describes behavior at a high level.
/// Some fields are optional; `nil` means the preset has no opinion, and
/// ``PromptContextResolver/resolve(preset:custom:ui:)`` supplies the value. The
/// fallback depends on the field, and is noted on each one below.
///
/// When encoded, a `nil` field's key is omitted. A missing key and a JSON `null`
/// both decode as `nil`; an unrecognized enum raw value throws.
///
/// `Sendable`: every stored property is an immutable-by-value Foundation or
/// standard-library value (`UUID`, `String`, `Bool`, `[UUID]`, and this
/// module's raw-value enums). There is no reference storage and no
/// lazily-computed cache, so a copy shared across isolation domains cannot
/// observe another domain's mutation.
public struct CopyPreset: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let name: String
    public let builtInKind: CopyPresetKind?
    public let description: String?
    public let icon: String?               // e.g. "🏗️", "📝", "⚡", etc.
    public let isBuiltIn: Bool
    
    // Behavior flags
    /// Whether to include file contents. `nil` resolves to `true`.
    public var includeFiles: Bool?
    /// Whether to include the user's instructions. `nil` resolves to `true`.
    public var includeUserPrompt: Bool?
    /// Whether to include stored (meta) prompts. `nil` resolves to `true`.
    public var includeMetaPrompts: Bool?
    /// Whether to include a file tree. `nil` resolves to `true`, but
    /// ``fileTreeMode`` can still turn the tree off.
    public var includeFileTree: Bool?
    
    // Content shaping
    /// The XML edit format. `nil` resolves to no XML block, unless
    /// ``systemPromptFlavor`` is a code-edit flavor; then the UI's format is used.
    public var xmlFormat: ApplyPromptFormat?
    /// Which files the tree shows. `nil` uses the UI value.
    public var fileTreeMode: FileTreeOption?
    /// How code maps are used. `nil` uses the UI value.
    public var codeMapUsage: CodeMapUsage?
    /// Which git diff to include. `nil` uses the UI value for the Manual preset
    /// and resolves to ``GitInclusion/none`` for every other preset.
    public var gitInclusion: GitInclusion?
    
    // Special prompt/system behaviors
    /// The specialized system prompt to use, or `nil` for none.
    public var systemPromptFlavor: SystemPromptFlavor?
    /// IDs of stored prompts to include. The resolver passes this through
    /// unchanged, so `nil` (unspecified) and `[]` (explicitly none) stay distinct.
    public var storedPromptIds: [UUID]?
    /// Additional notes for user reference. Not part of the resolved context.
    public var notes: String?
    /// Whether to include the MCP metadata block (window/tab info). `nil` is
    /// inferred from the resolved system prompt flavor.
    public var includeMCPMetadata: Bool?
    
    // MARK: - Initializer
    public init(
        id: UUID = UUID(),
        name: String,
        builtInKind: CopyPresetKind? = nil,
        description: String? = nil,
        icon: String? = nil,
        isBuiltIn: Bool = false,
        includeFiles: Bool? = nil,
        includeUserPrompt: Bool? = nil,
        includeMetaPrompts: Bool? = nil,
        includeFileTree: Bool? = nil,
        xmlFormat: ApplyPromptFormat? = nil,
        fileTreeMode: FileTreeOption? = nil,
        codeMapUsage: CodeMapUsage? = nil,
        gitInclusion: GitInclusion? = nil,
        systemPromptFlavor: SystemPromptFlavor? = nil,
        storedPromptIds: [UUID]? = nil,
        notes: String? = nil,
        includeMCPMetadata: Bool? = nil
    ) {
        self.id = id
        self.name = name
        self.builtInKind = builtInKind
        self.description = description
        self.icon = icon
        self.isBuiltIn = isBuiltIn
        self.includeFiles = includeFiles
        self.includeUserPrompt = includeUserPrompt
        self.includeMetaPrompts = includeMetaPrompts
        self.includeFileTree = includeFileTree
        self.xmlFormat = xmlFormat
        self.fileTreeMode = fileTreeMode
        self.codeMapUsage = codeMapUsage
        self.gitInclusion = gitInclusion
        self.systemPromptFlavor = systemPromptFlavor
        self.storedPromptIds = storedPromptIds
        self.notes = notes
        self.includeMCPMetadata = includeMCPMetadata
    }
}

// MARK: - Codable Conformance

extension CopyPreset: Codable {
    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case builtInKind
        case description
        case icon
        case isBuiltIn
        case includeFiles
        case includeUserPrompt
        case includeMetaPrompts
        case includeFileTree
        case xmlFormat
        case fileTreeMode
        case codeMapUsage
        case gitInclusion
        case systemPromptFlavor
        case storedPromptIds
        case notes
        case includeMCPMetadata
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        builtInKind = try container.decodeIfPresent(CopyPresetKind.self, forKey: .builtInKind)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        icon = try container.decodeIfPresent(String.self, forKey: .icon)
        isBuiltIn = try container.decode(Bool.self, forKey: .isBuiltIn)
        includeFiles = try container.decodeIfPresent(Bool.self, forKey: .includeFiles)
        includeUserPrompt = try container.decodeIfPresent(Bool.self, forKey: .includeUserPrompt)
        includeMetaPrompts = try container.decodeIfPresent(Bool.self, forKey: .includeMetaPrompts)
        includeFileTree = try container.decodeIfPresent(Bool.self, forKey: .includeFileTree)
        
        xmlFormat = try container.decodeIfPresent(ApplyPromptFormat.self, forKey: .xmlFormat)
        fileTreeMode = try container.decodeIfPresent(FileTreeOption.self, forKey: .fileTreeMode)
        codeMapUsage = try container.decodeIfPresent(CodeMapUsage.self, forKey: .codeMapUsage)
        
        gitInclusion = try container.decodeIfPresent(GitInclusion.self, forKey: .gitInclusion)
        systemPromptFlavor = try container.decodeIfPresent(SystemPromptFlavor.self, forKey: .systemPromptFlavor)
        storedPromptIds = try container.decodeIfPresent([UUID].self, forKey: .storedPromptIds)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        includeMCPMetadata = try container.decodeIfPresent(Bool.self, forKey: .includeMCPMetadata)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(builtInKind, forKey: .builtInKind)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encodeIfPresent(icon, forKey: .icon)
        try container.encode(isBuiltIn, forKey: .isBuiltIn)
        try container.encodeIfPresent(includeFiles, forKey: .includeFiles)
        try container.encodeIfPresent(includeUserPrompt, forKey: .includeUserPrompt)
        try container.encodeIfPresent(includeMetaPrompts, forKey: .includeMetaPrompts)
        try container.encodeIfPresent(includeFileTree, forKey: .includeFileTree)
        try container.encodeIfPresent(xmlFormat, forKey: .xmlFormat)
        try container.encodeIfPresent(fileTreeMode, forKey: .fileTreeMode)
        try container.encodeIfPresent(codeMapUsage, forKey: .codeMapUsage)
        try container.encodeIfPresent(gitInclusion, forKey: .gitInclusion)
        try container.encodeIfPresent(systemPromptFlavor, forKey: .systemPromptFlavor)
        try container.encodeIfPresent(storedPromptIds, forKey: .storedPromptIds)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encodeIfPresent(includeMCPMetadata, forKey: .includeMCPMetadata)
    }
}

// MARK: - Resolved Configuration

/// A resolved, runtime config after merging preset + workspace overrides + capability checks.
/// Used by both copy and chat prompt builders.
///
/// This says what to render; it holds no text. The caller renders a snippet for
/// each included part and passes the snippets to
/// ``PromptAssemblyBuilder/build(order:disabled:duplicateUserInstructionsAtTop:snippets:)``.
/// The builder never sees this value, so leaving a part out means not supplying
/// its snippet, or disabling its section.
public struct PromptContextResolved: Sendable {
    public var includeFiles: Bool
    public var includeUserPrompt: Bool
    public var includeMetaPrompts: Bool
    /// The include flag alone. Check ``rendersFileTree`` before rendering a tree.
    public var includeFileTree: Bool
    
    /// The XML edit format, or `nil` for no XML block.
    public var xmlFormat: ApplyPromptFormat?
    /// The requested mode, even when ``includeFileTree`` is `false`. See
    /// ``effectiveFileTreeMode``.
    public var fileTreeMode: FileTreeOption
    public var codeMapUsage: CodeMapUsage
    public var gitInclusion: GitInclusion
    
    public var systemPromptFlavor: SystemPromptFlavor?
    /// The preset's stored prompt IDs, passed through unchanged; `nil` means the
    /// preset did not specify any. ``CopyCustomizations/selectedPromptIDs`` is not
    /// merged in.
    public var storedPromptIds: [UUID]?
    /// Whether to include the MCP metadata block (window/tab info).
    public var includeMCPMetadata: Bool

    public init(
        includeFiles: Bool,
        includeUserPrompt: Bool,
        includeMetaPrompts: Bool,
        includeFileTree: Bool,
        xmlFormat: ApplyPromptFormat?,
        fileTreeMode: FileTreeOption,
        codeMapUsage: CodeMapUsage,
        gitInclusion: GitInclusion,
        systemPromptFlavor: SystemPromptFlavor?,
        storedPromptIds: [UUID]?,
        includeMCPMetadata: Bool
    ) {
        self.includeFiles = includeFiles
        self.includeUserPrompt = includeUserPrompt
        self.includeMetaPrompts = includeMetaPrompts
        self.includeFileTree = includeFileTree
        self.xmlFormat = xmlFormat
        self.fileTreeMode = fileTreeMode
        self.codeMapUsage = codeMapUsage
        self.gitInclusion = gitInclusion
        self.systemPromptFlavor = systemPromptFlavor
        self.storedPromptIds = storedPromptIds
        self.includeMCPMetadata = includeMCPMetadata
    }
}

public extension PromptContextResolved {
    /// Whether the resolved copy context should render an ASCII file tree.
    /// Code maps can still produce a `<file_map>` section independently.
    var rendersFileTree: Bool {
        includeFileTree && fileTreeMode != .none
    }
    
    /// ``fileTreeMode``, or ``FileTreeOption/none`` when no tree should be rendered.
    var effectiveFileTreeMode: FileTreeOption {
        rendersFileTree ? fileTreeMode : .none
    }
}