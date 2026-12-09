# frozen_string_literal: true

# Creates the five jurusan sub-accounts and one template course for each, plus
# a general template on the root account for courses teachers start
# themselves. Safe to run repeatedly: anything that already exists is kept as
# it is, so edits made to a template in the Canvas UI survive a re-run.

require "/seed/smk_templates_data"

root = Account.default
admin = root.account_users.first&.user or raise "no administrator found; run setup.sh first"

def ensure_module(course, name, position)
  mod = course.context_modules.not_deleted.find_by(name:) ||
        course.context_modules.create!(name:, position:, workflow_state: "active")
  mod
end

def ensure_rubric(course, admin, spec)
  rubric = course.rubrics.find_by(title: spec[:rubric_title])
  unless rubric
    data = spec[:criteria].each_with_index.map do |description, i|
      crit_id = "crit#{i + 1}"
      { id: crit_id,
        description:,
        points: SmkTemplates::RATING_LEVELS.first.first,
        ratings: SmkTemplates::RATING_LEVELS.each_with_index.map do |(points, label), j|
          { id: "#{crit_id}_r#{j + 1}", criterion_id: crit_id, description: label, points: }
        end }
    end
    rubric = Rubric.create!(context: course, user: admin, title: spec[:rubric_title], data:)
  end
  # Rubric.create! does not total the criteria itself; left at nil/0, a
  # rubric used for grading would set the assignment's maximum to 0 points.
  total = rubric.data.sum { |c| c.with_indifferent_access[:points].to_f }
  unless rubric.points_possible.to_f == total
    rubric.update!(points_possible: total)
    # New courses copy a cached export of the template that is reused until
    # the template course itself changes; touch it so the fix is copied.
    course.touch
  end
  unless rubric.rubric_associations.where(context: course, purpose: "bookmark").exists?
    RubricAssociation.generate(admin, rubric, course,
                               purpose: "bookmark", association_object: course, title: rubric.title)
  end
end

def ensure_grading_scheme(course, admin)
  standard = course.grading_standards.find_by(title: SmkTemplates::GRADING_SCHEME_TITLE) ||
             GradingStandard.create!(context: course, user: admin, title: SmkTemplates::GRADING_SCHEME_TITLE,
                                     data: SmkTemplates::GRADING_SCHEME, workflow_state: "active")
  course.update!(grading_standard_id: standard.id) unless course.grading_standard_id == standard.id
end

def ensure_front_page(course, admin)
  page = course.wiki_pages.not_deleted.find_by(title: SmkTemplates::FRONT_PAGE_TITLE) ||
         course.wiki_pages.create!(title: SmkTemplates::FRONT_PAGE_TITLE, body: SmkTemplates::FRONT_PAGE_BODY,
                                   user: admin, workflow_state: "active")
  page.set_as_front_page! unless course.wiki.reload.front_page == page
  course.wiki.reload # the course must see the front page before it may use it as home page
  course.update!(default_view: "wiki") unless course.default_view == "wiki"
end

def build_template(account, spec, admin)
  course = account.courses.where(template: true, name: spec[:course_name]).not_deleted.first
  course ||= Course.suspend_callbacks(:copy_from_course_template) do
    Course.create!(account:, name: spec[:course_name], course_code: spec[:course_code],
                   template: true, workflow_state: "claimed")
  end

  module_names = SmkTemplates::MODULES + [spec[:practice_module], spec[:final_module]]
  module_names.each_with_index { |name, i| ensure_module(course, name, i + 1) }

  course.update!(group_weighting_scheme: "percent") unless course.group_weighting_scheme == "percent"
  spec[:groups].each_with_index do |(name, weight), i|
    next if course.assignment_groups.active.exists?(name:)

    course.assignment_groups.create!(name:, group_weight: weight, position: i + 1)
  end

  ensure_rubric(course, admin, spec)
  ensure_grading_scheme(course, admin)
  ensure_front_page(course, admin)
  course
end

# Jurusan first: with no template on the root account yet, nothing can be
# copied into the template courses while they are being created.
SmkTemplates::JURUSAN.each do |spec|
  account = root.sub_accounts.find_by(name: spec[:account]) ||
            root.sub_accounts.create!(name: spec[:account])
  course = build_template(account, spec, admin)
  account.update!(course_template_id: course.id) unless account.course_template_id == course.id
  puts "#{spec[:account]}: template ##{course.id}"
end

general = build_template(root, SmkTemplates::GENERAL, admin)
root.update!(course_template_id: general.id) unless root.course_template_id == general.id
puts "akun induk: template ##{general.id}"
