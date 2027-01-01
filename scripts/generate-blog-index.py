#!/usr/bin/env python3
"""
Generate blog post listing for index.md
Scans src/blog/ for directories matching YYYY-MM-DD-* pattern
Generates markdown list in reverse chronological order
"""

import os
import re
import sys
from datetime import datetime

MONTHS = (
    "января", "февраля", "марта", "апреля", "мая", "июня",
    "июля", "августа", "сентября", "октября", "ноября", "декабря",
)


def extract_date_title(dirname, published=None):
    """Keep the original URL when a post's publication date changes."""
    pattern = r'^(\d{4})-(\d{2})-(\d{2})-(.+)$'
    match = re.match(pattern, dirname)
    if match:
        year, month, day, title = match.groups()
        if isinstance(published, str) and re.fullmatch(r'\d{4}-\d{2}-\d{2}', published):
            year, month, day = published.split('-')
        # Convert to readable date
        try:
            date_obj = datetime(int(year), int(month), int(day))
            readable_date = f"{day} {MONTHS[date_obj.month - 1]} {year}"
        except ValueError:
            # Fallback if date is invalid
            readable_date = f"{day}-{month}-{year}"
        # Convert underscores to spaces in title
        readable_title = title.replace('_', ' ')
        return {
            'dirname': dirname,
            'date': readable_date,
            'title': readable_title,
            'raw_date': f'{year}{month}{day}',  # For sorting (YYYYMMDD)
            'year': year,
            'month': month,
            'day': day
        }
    return None

def extract_frontmatter_simple(filepath):
    """
    Extract YAML frontmatter from markdown file using simple parsing.
    Returns dict with frontmatter values.
    """
    frontmatter = {}
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            lines = f.readlines()
    except (IOError, UnicodeDecodeError):
        return frontmatter
    
    if not lines or not lines[0].startswith('---'):
        return frontmatter
    
    # Collect lines between --- delimiters
    fm_lines = []
    in_frontmatter = False
    for line in lines[1:]:  # Skip first ---
        if line.startswith('---'):
            break
        fm_lines.append(line)
    
    # Simple key: value parsing
    for line in fm_lines:
        line = line.strip()
        if ':' in line:
            key, value = line.split(':', 1)
            key = key.strip()
            value = value.strip()
            # Remove quotes
            if value.startswith('"') and value.endswith('"'):
                value = value[1:-1]
            elif value.startswith("'") and value.endswith("'"):
                value = value[1:-1]
            # Handle list values
            if value.startswith('[') and value.endswith(']'):
                # Simple list parsing
                items = value[1:-1].split(',')
                value = [item.strip().strip('"\'') for item in items]
            frontmatter[key] = value
    
    return frontmatter

def generate_blog_listing(blog_dir='src/blog'):
    """Generate markdown list of blog posts"""
    if not os.path.exists(blog_dir):
        return "# Blog\n\nNo blog posts yet.\n"
    
    posts = []
    for item in os.listdir(blog_dir):
        item_path = os.path.join(blog_dir, item)
        if os.path.isdir(item_path):
            index_md = os.path.join(item_path, 'index.md')
            frontmatter = extract_frontmatter_simple(index_md)
            post_info = extract_date_title(item, frontmatter.get('date'))
            if post_info:
                for key in ('title', 'tags', 'author', 'summary'):
                    if key in frontmatter:
                        post_info[key] = frontmatter[key]
                posts.append(post_info)
    
    if not posts:
        return "# Blog\n\nNo blog posts yet.\n"
    
    # Keep same-day posts in a consistent order across filesystems.
    posts.sort(key=lambda x: (x['raw_date'], x['dirname']), reverse=True)
    
    # Generate markdown
    lines = ["## Блог {#blog-posts}\n"]
    for post in posts:
        link = f"blog/{post['dirname']}/index.html"
        entry = f"- [{post['date']}]{{.post-date}} [{post['title']}]({link}){{.post-title}}"
        if post.get('summary'):
            entry += f" {post['summary']}"
        tags = post.get('tags')
        if tags:
            names = tags if isinstance(tags, list) else [tags]
            labels = ' '.join(f'[{name}]{{.tag}}' for name in names if name)
            if labels:
                entry += f" [{labels}]{{.post-tags}}"
        lines.append(entry)

    return '\n'.join(lines)

if __name__ == '__main__':
    listing = generate_blog_listing()
    print(listing)
