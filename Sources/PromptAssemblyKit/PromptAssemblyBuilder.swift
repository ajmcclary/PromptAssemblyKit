//
//  PromptAssemblyBuilder.swift
//  RepoPrompt
//
//  Created by Eric Provencher on 2025-04-16.
//

import Foundation

/// All blocks that can appear in the final prompt.
/// The raw value is persisted in UserDefaults, so never rename casually.
///
/// Declaration order is not prompt order; for that, use
/// ``PromptAssemblyBuilder/defaultSectionOrder``.
public enum PromptSection: String, CaseIterable, Identifiable, Codable, Sendable {
	case fileMap, fileContents, metaPrompts, diffFormatting, userInstructions, gitDiff
	
	public var id: String { rawValue }
	/// An English label for UI. Not persisted and never written to the prompt.
	public var displayName: String {
		switch self {
		case .fileMap:          return "File Tree"
		case .fileContents:     return "File Contents"
		case .gitDiff:          return "Git Diff"
		case .metaPrompts:      return "Meta Prompts"
		case .diffFormatting:   return "Diff Formatting"
		case .userInstructions: return "User Instructions"
		}
	}
}

/// Combines independently‑produced snippets in a caller‑supplied order.
///
/// Snippets are copied as they are, with no headings, tags or trimming. Each one
/// is followed by a newline unless it already ends in one, so there is no blank
/// line between sections unless a snippet brings its own.
///
/// Outside this module, call
/// ``build(order:disabled:duplicateUserInstructionsAtTop:snippets:)``.
public struct PromptAssemblyBuilder: Sendable {
    /// The standard order: file map, file contents, git diff, diff formatting,
    /// meta prompts, user instructions.
    // Default order (2025-08): place Diff Formatting before Meta Prompts
    public static let defaultSectionOrder: [PromptSection] = [ .fileMap, .fileContents, .gitDiff, .diffFormatting, .metaPrompts, .userInstructions ]
	
	/// The sections to emit, first to last. A section not listed is left out.
	public let order: [PromptSection]
	/// Sections to skip while walking ``order``, even if they have a snippet.
	public let disabled: Set<PromptSection>
	/// Whether to also put the user instructions before every ordered section.
	public let duplicateUserInstructionsAtTop: Bool
	/// Rendered text by section. A missing or empty (`""`) snippet is skipped;
	/// one holding only whitespace is not.
	public let snippets: [PromptSection : String]
	
	/// Returns the assembled prompt, or an empty string if nothing is emitted.
	public func build() -> String {
		var out = ""
		// optional first User Instructions block
		if duplicateUserInstructionsAtTop,
		!disabled.contains(.userInstructions),
		let user = snippets[.userInstructions],
		user.isEmpty == false {
			out += endsInNewline(user) ? user : (user + "\n")
		}
		
		for section in order where !disabled.contains(section) {
			guard let snip = snippets[section], snip.isEmpty == false else { continue }
			out += snip
			if !endsInNewline(snip) { out += "\n" }
		}
		return out
	}
	
	/// Assembles a prompt from rendered snippets.
	///
	/// - Parameters:
	///   - order: The sections to emit, first to last. Pass
	///     ``defaultSectionOrder`` unless the user has chosen an order.
	///   - disabled: Sections to skip while walking `order`.
	///   - duplicateUserInstructionsAtTop: Whether to also put the user
	///     instructions first. To leave them out of the prompt altogether, omit
	///     their snippet.
	///   - snippets: Rendered text by section. Missing and empty snippets are
	///     skipped.
	/// - Returns: The prompt, ending in a newline, or an empty string if nothing
	///   is emitted.
	public static func build(order: [PromptSection],
					  disabled: Set<PromptSection>,
					duplicateUserInstructionsAtTop: Bool,
					  snippets: [PromptSection : String]) -> String
	{
		PromptAssemblyBuilder(order: order,
							  disabled: disabled,
							duplicateUserInstructionsAtTop: duplicateUserInstructionsAtTop,
							  snippets: snippets).build()
	}

	/// Compares bytes because "\r\n" is a single `Character`, so
	/// `hasSuffix("\n")` is false for text that ends in CRLF.
	private func endsInNewline(_ text: String) -> Bool {
		text.utf8.last == UInt8(ascii: "\n")
	}
}
