package dtos

import (
	"html/template"
	"os"
)

type NortechBranding struct {
	Name                string       `json:"name"`
	LogoUrl             template.URL `json:"logoUrl"`
	LogoUrlDark         template.URL `json:"logoUrlDark"`
	IconUrl             template.URL `json:"iconUrl"`
	IconUrlDark         template.URL `json:"iconUrlDark"`
	PrimaryColor        string       `json:"primaryColor"`
	PrimaryColorDark    string       `json:"primaryColorDark"`
	WarnColor           string       `json:"warnColor"`
	WarnColorDark       string       `json:"warnColorDark"`
	BackgroundColor     string       `json:"backgroundColor"`
	BackgroundColorDark string       `json:"backgroundColorDark"`
	FontUrl             template.URL `json:"fontUrl"`
	FontColor           string       `json:"fontColor"`
	FontColorDark       string       `json:"fontColorDark"`
}

// NortechBrandingFromEnv supplies the same operator-configured branding to both index handlers.
func NortechBrandingFromEnv() *NortechBranding {
	return &NortechBranding{
		Name:                os.Getenv("NORTECH_NAME"),
		LogoUrl:             template.URL(os.Getenv("NORTECH_LOGO_URL")),
		LogoUrlDark:         template.URL(os.Getenv("NORTECH_LOGO_URL_DARK")),
		IconUrl:             template.URL(os.Getenv("NORTECH_ICON_URL")),
		IconUrlDark:         template.URL(os.Getenv("NORTECH_ICON_URL_DARK")),
		PrimaryColor:        os.Getenv("NORTECH_PRIMARY_COLOR"),
		PrimaryColorDark:    os.Getenv("NORTECH_PRIMARY_COLOR_DARK"),
		WarnColor:           os.Getenv("NORTECH_WARN_COLOR"),
		WarnColorDark:       os.Getenv("NORTECH_WARN_COLOR_DARK"),
		BackgroundColor:     os.Getenv("NORTECH_BACKGROUND_COLOR"),
		BackgroundColorDark: os.Getenv("NORTECH_BACKGROUND_COLOR_DARK"),
		FontUrl:             template.URL(os.Getenv("NORTECH_FONT_URL")),
		FontColor:           os.Getenv("NORTECH_FONT_COLOR"),
		FontColorDark:       os.Getenv("NORTECH_FONT_COLOR_DARK"),
	}
}
