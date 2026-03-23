import os
from docx import Document
from docx.shared import Pt, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, ListFlowable, ListItem
from reportlab.lib import colors

def generate_markdown(doc_id, data):
    with open(f"{doc_id}.md", "w") as f:
        f.write(f"# {data['title']}\n\n")
        f.write(f"**{data['subtitle']}**\n\n---\n\n")
        
        for section in data['sections']:
            f.write(f"## {section['heading']}\n\n")
            if 'content' in section:
                f.write(f"{section['content']}\n\n")
            if 'items' in section:
                for item in section['items']:
                    f.write(f"- {item}\n")
                f.write("\n")
            if 'table' in section:
                headers = section['table']['headers']
                rows = section['table']['rows']
                f.write("| " + " | ".join(headers) + " |\n")
                f.write("|" + "|".join(["---"] * len(headers)) + "|\n")
                for row in rows:
                    f.write("| " + " | ".join(row) + " |\n")
                f.write("\n")

def generate_docx(doc_id, data):
    doc = Document()
    
    title = doc.add_heading(data['title'], 0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    subtitle = doc.add_paragraph(data['subtitle'])
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    doc.add_page_break()
    
    for section in data['sections']:
        heading = doc.add_heading(section['heading'], level=1)
        if 'content' in section:
            doc.add_paragraph(section['content'])
        if 'items' in section:
            for item in section['items']:
                doc.add_paragraph(item, style='List Bullet')
        if 'table' in section:
            headers = section['table']['headers']
            rows = section['table']['rows']
            table = doc.add_table(rows=1, cols=len(headers))
            table.style = 'Table Grid'
            hdr_cells = table.rows[0].cells
            for i, header in enumerate(headers):
                hdr_cells[i].text = header
            for row in rows:
                row_cells = table.add_row().cells
                for i, item in enumerate(row):
                    row_cells[i].text = item
        doc.add_paragraph()
        
    doc.save(f"{doc_id}.docx")

def generate_pdf(doc_id, data):
    doc = SimpleDocTemplate(f"{doc_id}.pdf", pagesize=letter)
    styles = getSampleStyleSheet()
    
    # Custom Styles
    title_style = ParagraphStyle(
        'CustomTitle', parent=styles['Title'],
        fontName='Helvetica-Bold', fontSize=24, spaceAfter=12, textColor=colors.HexColor('#2A3B4C')
    )
    subtitle_style = ParagraphStyle(
        'CustomSubtitle', parent=styles['Normal'],
        fontName='Helvetica-Oblique', fontSize=14, alignment=1, spaceAfter=24, textColor=colors.HexColor('#4A5B6C')
    )
    heading_style = ParagraphStyle(
        'CustomHeading', parent=styles['Heading2'],
        fontName='Helvetica-Bold', fontSize=16, spaceBefore=18, spaceAfter=8, textColor=colors.HexColor('#1B2A4A')
    )
    normal_style = ParagraphStyle(
        'CustomNormal', parent=styles['Normal'],
        fontName='Helvetica', fontSize=11, spaceAfter=6, leading=16
    )
    
    flowables = []
    
    flowables.append(Paragraph(data['title'], title_style))
    flowables.append(Paragraph(data['subtitle'], subtitle_style))
    flowables.append(Spacer(1, 12))
    
    for section in data['sections']:
        flowables.append(Paragraph(section['heading'], heading_style))
        if 'content' in section:
            flowables.append(Paragraph(section['content'], normal_style))
        if 'items' in section:
            list_items = []
            for item in section['items']:
                list_items.append(ListItem(Paragraph(item, normal_style)))
            flowables.append(ListFlowable(list_items, bulletType='bullet', spaceAfter=10))
        if 'table' in section:
            from reportlab.platypus import Table, TableStyle
            headers = section['table']['headers']
            rows = section['table']['rows']
            table_data = [headers] + rows
            
            # Auto-size logic for simple table
            t = Table(table_data)
            t.setStyle(TableStyle([
                ('BACKGROUND', (0,0), (-1,0), colors.HexColor('#2A3B4C')),
                ('TEXTCOLOR', (0,0), (-1,0), colors.whitesmoke),
                ('ALIGN', (0,0), (-1,-1), 'LEFT'),
                ('FONTNAME', (0,0), (-1,0), 'Helvetica-Bold'),
                ('BOTTOMPADDING', (0,0), (-1,0), 12),
                ('BACKGROUND', (0,1), (-1,-1), colors.HexColor('#F5F7FA')),
                ('GRID', (0,0), (-1,-1), 1, colors.HexColor('#E0E5EA'))
            ]))
            flowables.append(t)
            flowables.append(Spacer(1, 10))
            
    doc.build(flowables)

docs = {
    "PRD": {
        "title": "Product Requirements Document (PRD)",
        "subtitle": "AI Resume & CV Builder Pro",
        "sections": [
            {
                "heading": "1. Executive Summary",
                "content": "The AI Resume & CV Builder Pro is a comprehensive, cross-platform application designed to streamline the career building process. It leverages advanced Gemini AI capabilities to help users create, analyze, and optimize their Resumes and CVs, ensuring they stand out in the competitive job market."
            },
            {
                "heading": "2. Target Audience",
                "items": [
                    "Job Seekers: Individuals looking for a guided, AI-assisted method to build strong resumes.",
                    "Professionals: Experienced individuals needing targeted CV tailoring for niche industries.",
                    "Students & Academics: Users requiring detailed CV formats involving Research Publications and References."
                ]
            },
            {
                "heading": "3. Core Features",
                "items": [
                    "AI-Powered Document Generation: Resume and CV builder with 12 comprehensive steps.",
                    "Specialized Forms: Dedicated fields for Research Publications, References, and custom categories.",
                    "AI Tools Hub: Cover Letter Generator, Interview Question Generator, Skill Gap Analysis, and Grammar Check.",
                    "Live Preview & Export: PDF exports with 5 highly polished templates and optional ATS-friendly structure.",
                    "Detailed Analytics: Deep insights into average ATS score and variant performance.",
                    "Interactive AI Chatbot: Floating career assistant providing real-time feedback."
                ]
            },
            {
                "heading": "4. Non-Goals",
                "items": [
                    "Direct integration with external Job Boards (e.g., auto-apply to LinkedIn).",
                    "A social networking platform for job seekers."
                ]
            }
        ]
    },
    "DD": {
        "title": "System Design Document (DD)",
        "subtitle": "AI Resume & CV Builder Pro",
        "sections": [
            {
                "heading": "1. System Architecture",
                "content": "The system follows a standard client-side architecture using Flutter for cross-platform compatibility. State management is handled by Provider, ensuring reactive UI updates. Storage relies on SharedPreferences for an offline-first experience, with JSON serialization for complex object storage."
            },
            {
                "heading": "2. High-Level Components",
                "table": {
                    "headers": ["Component", "Responsibility", "Technique"],
                    "rows": [
                        ["Frontend UI", "Rendering responsive user interfaces", "Flutter widgets & Material Design"],
                        ["State Management", "Decoupling business logic from UI", "Provider (ChangeNotifier)"],
                        ["Local Storage", "Persisting user data offline", "SharedPreferences JSON strings"],
                        ["AI Service", "Handling Generative AI interactions", "Google Generative AI SDK (Gemini)"],
                        ["PDF Engine", "Generating high-fidelity resumes", "pdf & printing packages"]
                    ]
                }
            },
            {
                "heading": "3. Data Models",
                "items": [
                    "ResumeData: Central model tracking title, DocumentType (Resume/CV), PersonalInfo, Education, Skills, WorkExperience, ResearchPublications, and References.",
                    "VersionSnapshot: Tracks iterations of ResumeData over time.",
                    "ResumeCategory: Tracks industry groupings for UI analytics."
                ]
            },
            {
                "heading": "4. AI Integration Strategy",
                "content": "All AI prompts are engineered to return specific structured responses (e.g., Markdown or JSON). The AI service encapsulates the API keys and handles fallback mechanisms when keys are unavailable or API limits are hit."
            }
        ]
    },
    "Tech_Stack": {
        "title": "Technology Stack",
        "subtitle": "AI Resume & CV Builder Pro",
        "sections": [
            {
                "heading": "Overall Stack Choice",
                "content": "The tech stack was selected to maximize developer velocity, cross-platform capabilities, and robust offline-first behavior while relying on state-of-the-art AI for complex data generation."
            },
            {
                "heading": "1. Frameworks & Languages",
                "items": [
                    "Language: Dart (Null safety enabled, strong typing)",
                    "Framework: Flutter (Targeting iOS, Android, web, macOS, Windows, Linux)"
                ]
            },
            {
                "heading": "2. Core Packages",
                "table": {
                    "headers": ["Package", "Type", "Purpose"],
                    "rows": [
                        ["provider", "State", "Dependency Injection & State Management"],
                        ["shared_preferences", "Storage", "Local key-value and JSON storage"],
                        ["google_generative_ai", "SDK", "Gemini API integration"],
                        ["pdf & printing", "UI Engine", "Creation and native printing/exporting of PDFs"],
                        ["qr_flutter", "UI Extension", "Rendering shareable QR codes"],
                        ["flutter_animate", "UI UX", "Sleek, fluid micro-interactions and animations"]
                    ]
                }
            },
            {
                "heading": "3. Tooling & CI/CD",
                "items": [
                    "Static Analysis: flutter analyze (Strict lints)",
                    "IDE: VS Code / Android Studio with Dart extensions"
                ]
            }
        ]
    }
}

def main():
    print("Generating documents with high-quality presentation...")
    for doc_id, data in docs.items():
        print(f" -> Generating {doc_id} (.md, .docx, .pdf)")
        generate_markdown(doc_id, data)
        generate_docx(doc_id, data)
        generate_pdf(doc_id, data)
    print("Document generation complete! Files have been created in the current directory.")

if __name__ == "__main__":
    main()
