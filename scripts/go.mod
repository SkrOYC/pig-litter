module github.com/SkrOYC/pig-litter/scripts

go 1.27.0

toolchain go1.27.4

replace github.com/SkrOYC/pig-litter/extensions/pig-litter => ../extensions/pig-litter

require (
	github.com/MichaelKinsy/PiG/extensions/sdk v0.8.0
	github.com/SkrOYC/pig-litter/extensions/pig-litter v0.0.0-00010101000000-000000000000
)

require (
	github.com/MichaelKinsy/PiG v0.8.0 // indirect
	github.com/google/uuid v1.6.0 // indirect
	go.yaml.in/yaml/v3 v3.0.6 // indirect
	golang.org/x/sys v0.49.0 // indirect
	golang.org/x/text v0.44.0 // indirect
)
