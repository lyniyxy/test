import { DashboardPage } from './DashboardPage';
import { StudentsPage } from './StudentsPage';
import { AssetsPage } from './AssetsPage';
import { StudentSchedulePage } from './StudentSchedulePage';
import { StudentAssetsPage } from './StudentAssetsPage';
import { AppConstants } from '../common/constants/AppConstants';

interface NavItem {
  key: string;
  label: string;
  icon: string;
  roles: string[];
}

@Entry
@Component
struct Index {
  @State private currentRole: string = AppConstants.ROLE_TEACHER;
  @State private currentPage: string = 'dashboard';
  
  private readonly navItems: NavItem[] = [
    { key: 'dashboard', label: '首页', icon: '🏠', roles: [AppConstants.ROLE_TEACHER, AppConstants.ROLE_STUDENT] },
    { key: 'students', label: '学生', icon: '👥', roles: [AppConstants.ROLE_TEACHER] },
    { key: 'assets', label: '资产', icon: '📦', roles: [AppConstants.ROLE_TEACHER, AppConstants.ROLE_STUDENT] },
    { key: 'schedule', label: '空闲时间', icon: '📅', roles: [AppConstants.ROLE_STUDENT] }
  ];
  
  private getAvailableNavs(): NavItem[] {
    return this.navItems.filter(item => item.roles.includes(this.currentRole));
  }
  
  @Builder
  private buildTopBar() {
    Row() {
      Text('实验室管理系统')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E293B')
        .layoutWeight(1)
      
      // 角色切换按钮
      Button(this.currentRole === AppConstants.ROLE_TEACHER ? '教师端' : '学生端')
        .fontSize(14)
        .backgroundColor('#EFF6FF')
        .fontColor('#2563EB')
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .onClick(() => {
          this.currentRole = this.currentRole === AppConstants.ROLE_TEACHER ? 
            AppConstants.ROLE_STUDENT : AppConstants.ROLE_TEACHER;
          // 切换角色后重置到首页
          this.currentPage = 'dashboard';
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
    .border({ width: { bottom: 1 }, color: '#E2E8F0' })
  }
  
  @Builder
  private buildContent() {
    if (this.currentPage === 'dashboard') {
      DashboardPage({ currentRole: this.currentRole })
    } else if (this.currentPage === 'students') {
      StudentsPage()
    } else if (this.currentPage === 'assets') {
      if (this.currentRole === AppConstants.ROLE_TEACHER) {
        AssetsPage()
      } else {
        StudentAssetsPage()
      }
    } else if (this.currentPage === 'schedule') {
      StudentSchedulePage()
    }
  }
  
  @Builder
  private buildBottomNav() {
    Row() {
      ForEach(this.getAvailableNavs(), (item: NavItem) => {
        Column({ space: 4 }) {
          Text(item.icon)
            .fontSize(24)
          Text(item.label)
            .fontSize(12)
            .fontColor(this.currentPage === item.key ? '#2563EB' : '#64748B')
        }
        .layoutWeight(1)
        .padding({ top: 8, bottom: 8 })
        .backgroundColor(this.currentPage === item.key ? '#EFF6FF' : Color.Transparent)
        .borderRadius(8)
        .onClick(() => {
          this.currentPage = item.key;
        })
      }, (item: NavItem) => item.key)
    }
    .width('100%')
    .height(64)
    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: '#E2E8F0' })
  }
  
  build() {
    Column() {
      this.buildTopBar()
      
      Column() {
        this.buildContent()
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F8FAFC')
      
      this.buildBottomNav()
    }
    .width('100%')
    .height('100%')
  }
}
