#!/bin/bash

. "utils.sh"

# Get the latest tag (by version order, not date)
latest_tag=$(git tag --sort=-creatordate | head -n 1)

if [[ -z "$latest_tag" ]]; then
	print_warning "You did not yet create a tag for this project"
fi

# Count commits HEAD is ahead of the tag
ahead=$(git rev-list --count "${latest_tag}..HEAD")

if [[ "$ahead" > 0 ]]; then
	print_info "Be aware that your project is $ahead commits ahead of your most recent tag '$latest_tag'"
fi
