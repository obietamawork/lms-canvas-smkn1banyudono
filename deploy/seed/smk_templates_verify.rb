# frozen_string_literal: true

require "/seed/check"
require "/seed/smk_templates_data"

root = Account.default
test_prefix = "ZZ-UJI "

# --- leftovers from an interrupted earlier run
Course.where("name LIKE ?", "#{test_prefix}%").not_deleted.find_each(&:destroy)

# --- the templates themselves
SmkTemplates::ALL.each do |spec|
  label = spec[:account] || "akun induk"
  account = spec[:account] ? root.sub_accounts.find_by(name: spec[:account]) : root
  Check.that("[#{label}] sub-akun ada", !account.nil?)
  next unless account

  template = account.course_template
  Check.that("[#{label}] akun menunjuk template course", !template.nil?)
  next unless template

  Check.that("[#{label}] course ditandai template dan tanpa pendaftar",
             template.template? && !template.enrollments.exists?)
  Check.that("[#{label}] nama template", template.name == spec[:course_name], template.name)

  weights = template.assignment_groups.active.pluck(:name, :group_weight).to_h
  Check.that("[#{label}] kelompok nilai sesuai rancangan",
             weights.transform_values(&:to_i) == spec[:groups].to_h, weights)
  Check.that("[#{label}] bobot berjumlah 100", weights.values.sum.round == 100, weights.values.sum)
  Check.that("[#{label}] pembobotan persen aktif", template.group_weighting_scheme == "percent")

  module_names = template.context_modules.active.order(:position).pluck(:name)
  expected_modules = SmkTemplates::MODULES + [spec[:practice_module], spec[:final_module]]
  Check.that("[#{label}] modul sesuai rancangan", module_names == expected_modules, module_names)

  rubric = template.rubrics.find_by(title: spec[:rubric_title])
  Check.that("[#{label}] rubrik ada dan terhubung ke course",
             !rubric.nil? && rubric.rubric_associations.where(context: template, purpose: "bookmark").exists?)
  criteria = rubric&.data&.map(&:with_indifferent_access)
  Check.that("[#{label}] rubrik punya 5 kriteria x 4 level",
             criteria && criteria.size == 5 && criteria.all? { |c| c[:ratings].size == 4 },
             criteria&.size)
  Check.that("[#{label}] kriteria rubrik sesuai rancangan",
             criteria && criteria.map { |c| c[:description] } == spec[:criteria])
  Check.that("[#{label}] total poin rubrik terisi (5 kriteria x 4)",
             rubric&.points_possible.to_f == 20.0, rubric&.points_possible)

  Check.that("[#{label}] tidak ada duplikat (kelompok nilai, rubrik, template)",
             template.assignment_groups.active.count == spec[:groups].size &&
             template.rubrics.where(title: spec[:rubric_title]).count == 1 &&
             account.courses.where(template: true, name: spec[:course_name]).not_deleted.count == 1)

  gs = template.grading_standard
  Check.that("[#{label}] skala predikat terpasang",
             gs && gs.data.map { |n, v| [n, v.to_f] } == SmkTemplates::GRADING_SCHEME, gs&.data)
  Check.that("[#{label}] halaman depan ada", template.wiki_pages.where(title: SmkTemplates::FRONT_PAGE_TITLE).exists?)
end

# --- end to end: a new course in each jurusan receives the skeleton, and a
# --- teacher's edits to it never reach the template
SmkTemplates::JURUSAN.each do |spec|
  account = root.sub_accounts.find_by(name: spec[:account])
  template = account&.course_template
  next unless template

  course = Course.create!(account:, name: "#{test_prefix}#{spec[:course_code]}", workflow_state: "claimed")
  begin
    migration = course.content_migrations.order(:id).last
    Check.that("[#{spec[:account]}] mapel baru memicu penyalinan template", !migration.nil?)
    if migration
      deadline = Time.zone.now + 150
      sleep 3 until migration.reload.workflow_state.in?(%w[imported failed]) || Time.zone.now > deadline
      Check.that("[#{spec[:account]}] penyalinan selesai", migration.workflow_state == "imported", migration.workflow_state)
    end

    course.reload
    Check.that("[#{spec[:account]}] salinan memuat modul", course.context_modules.active.pluck(:name).sort == template.context_modules.active.pluck(:name).sort,
               course.context_modules.active.pluck(:name))
    Check.that("[#{spec[:account]}] salinan memuat kelompok nilai berbobot",
               course.assignment_groups.active.pluck(:name, :group_weight).to_h.transform_values(&:to_i) == spec[:groups].to_h)
    Check.that("[#{spec[:account]}] salinan memuat rubrik", course.rubrics.where(title: spec[:rubric_title]).exists?)
    copied_points = course.rubrics.find_by(title: spec[:rubric_title])&.points_possible
    Check.that("[#{spec[:account]}] rubrik salinan bernilai 20 poin", copied_points.to_f == 20.0, copied_points)
    Check.that("[#{spec[:account]}] salinan bukan template", !course.template?)

    # teacher edits
    course.context_modules.active.first.update!(name: "Diubah guru")
    course.assignment_groups.active.first.destroy
    Check.that("[#{spec[:account]}] template tidak berubah oleh suntingan guru",
               template.reload.context_modules.active.pluck(:name).include?(SmkTemplates::MODULES.first) &&
               template.assignment_groups.active.count == spec[:groups].size)
  ensure
    course.destroy # Canvas soft-deletes; hard deletion trips foreign keys
  end
end

# --- a course a teacher starts herself lands in "Manually-Created Courses",
# --- which has no template of its own and so inherits the general one
general = SmkTemplates::GENERAL
manual = root.manually_created_courses_account
course = Course.create!(account: manual, name: "#{test_prefix}mapel guru", workflow_state: "claimed")
begin
  migration = course.content_migrations.order(:id).last
  Check.that("[mapel buatan guru] memicu penyalinan template umum", !migration.nil?)
  if migration
    deadline = Time.zone.now + 150
    sleep 3 until migration.reload.workflow_state.in?(%w[imported failed]) || Time.zone.now > deadline
    Check.that("[mapel buatan guru] penyalinan selesai", migration.workflow_state == "imported", migration.workflow_state)
  end
  Check.that("[mapel buatan guru] memuat kelompok nilai umum",
             course.reload.assignment_groups.active.pluck(:name, :group_weight).to_h.transform_values(&:to_i) == general[:groups].to_h)
ensure
  course.destroy
end

Check.finish
