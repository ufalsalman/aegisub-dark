#include "subtitle_theme.h"

#include "compat.h"
#include "options.h"

#include <cmath>
#include <utility>
#include <vector>
#include <wx/settings.h>
#include <wx/stc/stc.h>

namespace subtitle_theme {
void OnChange(wxWindow *window, std::function<void()> update) {
#ifdef __WXGTK__
	window->Bind(wxEVT_SYS_COLOUR_CHANGED, [update = std::move(update)](wxSysColourChangedEvent &event) {
		update();
		event.Skip();
	});
#endif
}

bool Dark() {
#ifdef __WXGTK__
	return wxSystemSettings::GetAppearance().IsDark();
#else
	return false;
#endif
}

wxColour Mix(wxColour base, wxColour accent, double amount) {
	return wxColour(wxColour::AlphaBlend(accent.Red(), base.Red(), amount),
	                wxColour::AlphaBlend(accent.Green(), base.Green(), amount),
	                wxColour::AlphaBlend(accent.Blue(), base.Blue(), amount));
}

// WCAG relative luminance uses linear channels, unlike wxColour::GetLuminance.
static double Luminance(wxColour colour) {
	auto linear = [](double value) {
		value /= 255;
		return value <= 0.04045 ? value / 12.92 : std::pow((value + 0.055) / 1.055, 2.4);
	};
	return 0.2126 * linear(colour.Red()) + 0.7152 * linear(colour.Green()) + 0.0722 * linear(colour.Blue());
}

wxColour Readable(wxColour text, wxColour background) {
	double bg = Luminance(background) + 0.05;
	int direction = bg * bg < 0.05 * 1.05 ? 1 : -1;
	for (int step = 0; step <= 100; step += 5) {
		auto candidate = text.ChangeLightness(100 + direction * step);
		double fg = Luminance(candidate) + 0.05;
		if (fg >= 4.5 * bg || bg >= 4.5 * fg) return candidate;
	}
	return text;
}

// Resolve defaults at display time so switching themes never writes config.json.
wxColour Colour(const char *option, wxColour dark_default) {
	auto value = OPT_GET(option);
	return value->IsDefault() && Dark() ? dark_default : to_wx(value->GetColor());
}

wxColour Selection() {
	return Colour("Colour/Subtitle Grid/Background/Selection", wxSystemSettings::GetColour(wxSYS_COLOUR_HIGHLIGHT));
}

wxColour SelectionText(wxColour background) {
	return Colour("Colour/Subtitle Grid/Selection", Readable(wxSystemSettings::GetColour(wxSYS_COLOUR_HIGHLIGHTTEXT), background));
}

wxColour ErrorBackground() {
	return Colour("Colour/Subtitle/Syntax/Background/Error", Mix(wxSystemSettings::GetColour(wxSYS_COLOUR_WINDOW), *wxRED, 0.22));
}

void StyleReadOnly(wxStyledTextCtrl *ctrl, std::initializer_list<wxColour> colours) {
	auto apply = [ctrl, styles = std::vector<wxColour>(colours)] {
#ifdef __WXGTK__
		auto bg = wxSystemSettings::GetColour(wxSYS_COLOUR_WINDOW);
		auto fg = wxSystemSettings::GetColour(wxSYS_COLOUR_WINDOWTEXT);
		ctrl->StyleSetBackground(wxSTC_STYLE_DEFAULT, bg);
		ctrl->StyleSetForeground(wxSTC_STYLE_DEFAULT, fg);
		ctrl->StyleClearAll();
		ctrl->SetCaretForeground(fg);
#endif
		int id = 1;
		for (auto colour : styles)
			ctrl->StyleSetForeground(id++, Dark() ? Readable(colour, ctrl->StyleGetBackground(0)) : colour);
	};
	apply();
	OnChange(ctrl, apply);
}
}
