import Foundation

/// Stores user overrides for built-in copy presets
/// Only non-nil fields represent changes from the base preset
///
/// Start from ``empty(for:)`` and set the fields the user changed. This package
/// stores overrides but does not apply them: before resolving, copy each non-nil
/// field onto the base ``CopyPreset`` yourself. For per-workspace changes to the
/// Manual preset, use ``CopyCustomizations``, which the resolver does apply.
///
/// `nil` means "keep the preset's value", so an override cannot reset a field to
/// `nil`. To turn something off, store an explicit value: `false`, `[]` or
/// `GitInclusion.none` (a bare `.none` would be `nil`).
///
/// When encoded, a `nil` field's key is omitted; a missing key decodes as `nil`.
public struct CopyPresetOverrides: Codable, Equatable, Sendable {
    /// The ID of the preset these overrides belong to.
    public let presetID: UUID
    public var includeFiles: Bool?
    public var includeUserPrompt: Bool?
    public var includeMetaPrompts: Bool?
    public var includeFileTree: Bool?
    public var xmlFormat: ApplyPromptFormat?
    public var fileTreeMode: FileTreeOption?
    public var codeMapUsage: CodeMapUsage?
    public var gitInclusion: GitInclusion?
    public var systemPromptFlavor: SystemPromptFlavor?
    public var storedPromptIds: [UUID]?
    public var includeMCPMetadata: Bool?
    /// When the user last changed the overrides. The caller sets this; nothing
    /// here updates it, and ``isEmpty`` ignores it.
    public var updatedAt: Date?
    
    private enum CodingKeys: String, CodingKey {
        case presetID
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
        case includeMCPMetadata
        case updatedAt
    }
    
    /// Returns true if no overrides are set
    ///
    /// Explicit `false`, `[]` and `GitInclusion.none` values count as set.
    public var isEmpty: Bool {
        includeFiles == nil &&
        includeUserPrompt == nil &&
        includeMetaPrompts == nil &&
        includeFileTree == nil &&
        xmlFormat == nil &&
        fileTreeMode == nil &&
        codeMapUsage == nil &&
        gitInclusion == nil &&
        systemPromptFlavor == nil &&
        storedPromptIds == nil &&
        includeMCPMetadata == nil
    }
    
    /// Returns a copy with only fields that differ from the base preset
    ///
    /// Use this before saving. A trimmed field goes back to inheriting, so it
    /// follows the preset if a later release changes the preset's value.
    /// ``updatedAt`` is kept.
    ///
    /// - Parameter base: The unmodified preset identified by ``presetID``. The
    ///   IDs are not compared, so passing the right preset is up to the caller.
    public func trimmed(against base: CopyPreset) -> CopyPresetOverrides {
        var trimmed = self
        
        // Set fields to nil if they match the base
        if trimmed.includeFiles == base.includeFiles {
            trimmed.includeFiles = nil
        }
        if trimmed.includeUserPrompt == base.includeUserPrompt {
            trimmed.includeUserPrompt = nil
        }
        if trimmed.includeMetaPrompts == base.includeMetaPrompts {
            trimmed.includeMetaPrompts = nil
        }
        if trimmed.includeFileTree == base.includeFileTree {
            trimmed.includeFileTree = nil
        }
        if trimmed.xmlFormat == base.xmlFormat {
            trimmed.xmlFormat = nil
        }
        if trimmed.fileTreeMode == base.fileTreeMode {
            trimmed.fileTreeMode = nil
        }
        if trimmed.codeMapUsage == base.codeMapUsage {
            trimmed.codeMapUsage = nil
        }
        if trimmed.gitInclusion == base.gitInclusion {
            trimmed.gitInclusion = nil
        }
        if trimmed.systemPromptFlavor == base.systemPromptFlavor {
            trimmed.systemPromptFlavor = nil
        }
        if trimmed.storedPromptIds == base.storedPromptIds {
            trimmed.storedPromptIds = nil
        }
        if trimmed.includeMCPMetadata == base.includeMCPMetadata {
            trimmed.includeMCPMetadata = nil
        }
        
        return trimmed
    }
    
    /// Creates an empty override for a preset
    public static func empty(for presetID: UUID) -> CopyPresetOverrides {
        CopyPresetOverrides(
            presetID: presetID,
            includeFiles: nil,
            includeUserPrompt: nil,
            includeMetaPrompts: nil,
            includeFileTree: nil,
            xmlFormat: nil,
            fileTreeMode: nil,
            codeMapUsage: nil,
            gitInclusion: nil,
            systemPromptFlavor: nil,
            storedPromptIds: nil,
            includeMCPMetadata: nil,
            updatedAt: nil
        )
    }
}