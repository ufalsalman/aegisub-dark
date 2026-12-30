#pragma once

#include <functional>
#include <initializer_list>
#include <wx/colour.h>

class wxStyledTextCtrl;
class wxWindow;

namespace subtitle_theme {
bool Dark();
void OnChange(wxWindow *window, std::function<void()> update);
wxColour Mix(wxColour base, wxColour accent, double amount);
wxColour Readable(wxColour text, wxColour background);
wxColour Colour(const char *option, wxColour dark_default);
wxColour Selection();
wxColour SelectionText(wxColour background);
wxColour ErrorBackground();
void StyleReadOnly(wxStyledTextCtrl *ctrl, std::initializer_list<wxColour> colours);
}
